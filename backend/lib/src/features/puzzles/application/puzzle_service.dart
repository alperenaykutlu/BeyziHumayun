import '../domain/puzzle.dart';
import '../domain/repositories/puzzle_repository.dart';

final class PuzzleService {
  const PuzzleService(this._repository);

  final PuzzleRepository _repository;

  Future<PuzzleQuestion> getNextQuestion({
    required String userId,
    required String ageGroup,
    PuzzleType? preferredType,
  }) {
    return _repository.getNextQuestion(
      userId: userId,
      ageGroup: ageGroup,
      preferredType: preferredType,
    );
  }

  Future<PuzzleSession> startSession({
    required String userId,
    required String questionId,
  }) async {
    final question = await _repository.getQuestionById(questionId);
    if (question == null) {
      throw StateError('Question $questionId not found.');
    }
    return _repository.createSession(userId: userId, question: question);
  }

  Future<PuzzleSession> submitAnswer({
    required String sessionId,
    required String userId,
    required String answer,
  }) {
    return _repository.submitAnswer(
      sessionId: sessionId,
      userId: userId,
      answer: answer,
    );
  }

  Future<PuzzleSession> completeSession({
    required String sessionId,
    required String userId,
  }) {
    return _repository.completeSession(
      sessionId: sessionId,
      userId: userId,
    );
  }
}
