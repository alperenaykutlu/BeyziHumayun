import 'package:google_cloud_firestore/google_cloud_firestore.dart';
import 'package:uuid/uuid.dart';

import '../../../core/errors/app_exception.dart';
import '../domain/puzzle.dart';
import '../domain/repositories/puzzle_repository.dart';

final class FirestorePuzzleRepository implements PuzzleRepository {
  const FirestorePuzzleRepository(this._firestore);

  final Firestore _firestore;

  CollectionReference<Map<String, Object?>> get _questionsCol =>
      _firestore.collection('puzzleQuestions');

  CollectionReference<Map<String, Object?>> get _sessionsCol =>
      _firestore.collection('puzzleSessions');

  @override
  Future<PuzzleQuestion?> getQuestionById(String questionId) async {
    final doc = await _questionsCol.doc(questionId).get();
    final data = doc.data();
    if (data != null) {
      return _parseQuestion(doc.id, data);
    }
    // Seed fallback
    return _seedQuestions.cast<PuzzleQuestion?>().firstWhere(
          (q) => q?.id == questionId,
          orElse: () => null,
        );
  }

  @override
  Future<PuzzleQuestion> getNextQuestion({
    required String userId,
    required String ageGroup,
    PuzzleType? preferredType,
  }) async {
    try {
      final snapshot = await _questionsCol
          .where('ageGroup', isEqualTo: ageGroup)
          .limit(10)
          .get();

      if (snapshot.docs.isNotEmpty) {
        final docs = snapshot.docs;
        docs.shuffle();
        return _parseQuestion(docs.first.id, docs.first.data());
      }
    } catch (_) {}

    // Fallback seed sorular
    final matching = _seedQuestions.where((q) {
      if (preferredType != null && q.type != preferredType) return false;
      return true;
    }).toList();

    if (matching.isNotEmpty) {
      matching.shuffle();
      return matching.first;
    }
    return _seedQuestions.first;
  }

  @override
  Future<PuzzleSession> createSession({
    required String userId,
    required PuzzleQuestion question,
  }) async {
    final sessionId = const Uuid().v4();
    final now = DateTime.now().toUtc();
    final session = PuzzleSession(
      id: sessionId,
      userId: userId,
      questionId: question.id,
      status: PuzzleSessionStatus.active,
      attempts: 0,
      maxAttempts: 3,
      startedAt: now,
      completedAt: null,
      isCorrect: false,
      rewardDiamonds: question.rewardDiamonds,
    );

    await _sessionsCol.doc(sessionId).set({
      'id': session.id,
      'userId': session.userId,
      'questionId': session.questionId,
      'status': session.status.value,
      'attempts': session.attempts,
      'maxAttempts': session.maxAttempts,
      'startedAt': FieldValue.serverTimestamp,
      'completedAt': null,
      'isCorrect': session.isCorrect,
      'rewardDiamonds': session.rewardDiamonds,
    });

    return session;
  }

  @override
  Future<PuzzleSession?> getSessionById(String sessionId) async {
    final doc = await _sessionsCol.doc(sessionId).get();
    final data = doc.data();
    if (data == null) return null;
    return _parseSession(doc.id, data);
  }

  @override
  Future<PuzzleSession> submitAnswer({
    required String sessionId,
    required String userId,
    required String answer,
  }) async {
    final sessionRef = _sessionsCol.doc(sessionId);

    return await _firestore.runTransaction<PuzzleSession>((transaction) async {
      final snapshot = await transaction.get(sessionRef);
      if (!snapshot.exists || snapshot.data() == null) {
        throw const NotFoundException('Bulmaca oturumu bulunamadı.');
      }
      final data = snapshot.data()!;
      if (data['userId'] != userId) {
        throw const UnauthorizedException();
      }

      final status = PuzzleSessionStatus.parse(data['status']);
      if (status != PuzzleSessionStatus.active) {
        throw const ConflictException('Bu oturum zaten tamamlandı veya sonlandırıldı.');
      }

      final questionId = data['questionId'] as String;
      final question = await getQuestionById(questionId);
      if (question == null) {
        throw const NotFoundException('Soru bulunamadı.');
      }

      final attempts = (data['attempts'] as num).toInt() + 1;
      final maxAttempts = (data['maxAttempts'] as num).toInt();
      final isCorrect = question.checkAnswer(answer);

      var newStatus = PuzzleSessionStatus.active;
      DateTime? completedAt;

      if (isCorrect) {
        newStatus = PuzzleSessionStatus.completed;
        completedAt = DateTime.now().toUtc();
      } else if (attempts >= maxAttempts) {
        newStatus = PuzzleSessionStatus.failed;
        completedAt = DateTime.now().toUtc();
      }

      transaction.update(sessionRef, {
        'attempts': attempts,
        'isCorrect': isCorrect,
        'status': newStatus.value,
        if (completedAt != null) 'completedAt': FieldValue.serverTimestamp,
      });

      return PuzzleSession(
        id: sessionId,
        userId: userId,
        questionId: questionId,
        status: newStatus,
        attempts: attempts,
        maxAttempts: maxAttempts,
        startedAt: _toDateTime(data['startedAt']),
        completedAt: completedAt,
        isCorrect: isCorrect,
        rewardDiamonds: (data['rewardDiamonds'] as num).toInt(),
      );
    });
  }

  @override
  Future<PuzzleSession> completeSession({
    required String sessionId,
    required String userId,
  }) async {
    final session = await getSessionById(sessionId);
    if (session == null) throw const NotFoundException('Oturum bulunamadı.');
    if (session.userId != userId) throw const UnauthorizedException();
    return session;
  }

  PuzzleQuestion _parseQuestion(String id, Map<String, Object?> data) {
    return PuzzleQuestion(
      id: id,
      type: PuzzleType.parse(data['type']),
      difficulty: PuzzleDifficulty.parse(data['difficulty']),
      ageGroup: (data['ageGroup'] as String?) ?? 'all',
      prompt: data['prompt'] as String,
      options: (data['options'] as List<Object?>? ?? const []).cast<String>(),
      letterBank: (data['letterBank'] as List<Object?>? ?? const []).cast<String>(),
      normalizedAnswer: (data['normalizedAnswer'] as String?) ?? '',
      rewardDiamonds: (data['rewardDiamonds'] as num?)?.toInt() ?? 1,
    );
  }

  PuzzleSession _parseSession(String id, Map<String, Object?> data) {
    return PuzzleSession(
      id: id,
      userId: data['userId'] as String,
      questionId: data['questionId'] as String,
      status: PuzzleSessionStatus.parse(data['status']),
      attempts: (data['attempts'] as num).toInt(),
      maxAttempts: (data['maxAttempts'] as num).toInt(),
      startedAt: _toDateTime(data['startedAt']),
      completedAt: data['completedAt'] != null ? _toDateTime(data['completedAt']) : null,
      isCorrect: data['isCorrect'] == true,
      rewardDiamonds: (data['rewardDiamonds'] as num?)?.toInt() ?? 1,
    );
  }

  DateTime _toDateTime(Object? value) {
    if (value is Timestamp) return value.toDate().toUtc();
    if (value is DateTime) return value.toUtc();
    return DateTime.now().toUtc();
  }

  static const List<PuzzleQuestion> _seedQuestions = [
    PuzzleQuestion(
      id: 'puzzle_math_1',
      type: PuzzleType.math,
      difficulty: PuzzleDifficulty.easy,
      ageGroup: '7-9',
      prompt: '3 x 4 kaçtır?',
      options: ['10', '12', '14', '16'],
      letterBank: [],
      normalizedAnswer: '12',
      rewardDiamonds: 2,
    ),
    PuzzleQuestion(
      id: 'puzzle_wordle_1',
      type: PuzzleType.wordle,
      difficulty: PuzzleDifficulty.easy,
      ageGroup: 'all',
      prompt: '5 harfli meyve: E _ L M A',
      options: [],
      letterBank: ['E', 'L', 'M', 'A', 'K', 'S', 'T'],
      normalizedAnswer: 'elma',
      rewardDiamonds: 3,
    ),
    PuzzleQuestion(
      id: 'puzzle_scramble_1',
      type: PuzzleType.letterScramble,
      difficulty: PuzzleDifficulty.easy,
      ageGroup: 'all',
      prompt: 'Karışık harflerden canlı ismi bul: K D E İ',
      options: [],
      letterBank: ['K', 'E', 'D', 'İ'],
      normalizedAnswer: 'kedi',
      rewardDiamonds: 2,
    ),
    PuzzleQuestion(
      id: 'puzzle_choice_1',
      type: PuzzleType.multipleChoice,
      difficulty: PuzzleDifficulty.easy,
      ageGroup: 'all',
      prompt: 'Türkiye nin başkenti neresidir?',
      options: ['İstanbul', 'Ankara', 'İzmir', 'Bursa'],
      letterBank: [],
      normalizedAnswer: 'ankara',
      rewardDiamonds: 2,
    ),
  ];
}
