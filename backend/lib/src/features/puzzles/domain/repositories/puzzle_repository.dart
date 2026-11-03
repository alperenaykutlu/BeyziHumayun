import '../puzzle.dart';

abstract interface class PuzzleRepository {
  Future<PuzzleQuestion?> getQuestionById(String questionId);
  Future<PuzzleQuestion> getNextQuestion({
    required String userId,
    required String ageGroup,
    PuzzleType? preferredType,
  });
  Future<PuzzleSession> createSession({
    required String userId,
    required PuzzleQuestion question,
  });
  Future<PuzzleSession?> getSessionById(String sessionId);
  Future<PuzzleSession> submitAnswer({
    required String sessionId,
    required String userId,
    required String answer,
  });
  Future<PuzzleSession> completeSession({
    required String sessionId,
    required String userId,
  });
}
