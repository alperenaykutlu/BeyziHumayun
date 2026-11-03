import 'dart:convert';

import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import '../../core/errors/app_exception.dart';
import '../../core/http/json_response.dart';
import '../../core/security/authenticated_user.dart';
import '../../features/players/application/player_profile_service.dart';
import '../../features/puzzles/application/puzzle_service.dart';
import '../../features/puzzles/domain/puzzle.dart';

Handler createPuzzleRoutes({
  required PuzzleService puzzleService,
  required PlayerProfileService playerProfileService,
}) {
  final router = Router();

  router.get('/next', (Request request) async {
    final user = request.context[authenticatedUserContextKey] as AuthenticatedUser;
    var ageGroup = 'all';
    try {
      final profile = await playerProfileService.getMyProfile(user.uid);
      ageGroup = profile.ageGroup.value;
    } catch (_) {}

    final typeParam = request.url.queryParameters['type'];
    final preferredType = typeParam != null ? PuzzleType.parse(typeParam) : null;

    final question = await puzzleService.getNextQuestion(
      userId: user.uid,
      ageGroup: ageGroup,
      preferredType: preferredType,
    );
    return jsonResponse(question.toClientJson());
  });

  router.post('/sessions', (Request request) async {
    final user = request.context[authenticatedUserContextKey] as AuthenticatedUser;
    final body = await request.readAsString();
    if (body.isEmpty) throw const ValidationException('Request body zorunludur.');
    final json = jsonDecode(body) as Map<String, Object?>;
    final questionId = json['questionId'] as String?;
    if (questionId == null || questionId.isEmpty) {
      throw const ValidationException('questionId zorunludur.');
    }

    final session = await puzzleService.startSession(
      userId: user.uid,
      questionId: questionId,
    );
    return jsonResponse(session.toJson(), statusCode: 201);
  });

  router.post('/sessions/<sessionId>/answer', (Request request, String sessionId) async {
    final user = request.context[authenticatedUserContextKey] as AuthenticatedUser;
    final body = await request.readAsString();
    if (body.isEmpty) throw const ValidationException('Cevap alanı zorunludur.');
    final json = jsonDecode(body) as Map<String, Object?>;
    final answer = json['answer'] as String?;
    if (answer == null || answer.trim().isEmpty) {
      throw const ValidationException('answer alanı boş olamaz.');
    }

    final session = await puzzleService.submitAnswer(
      sessionId: sessionId,
      userId: user.uid,
      answer: answer,
    );
    return jsonResponse(session.toJson());
  });

  router.post('/sessions/<sessionId>/complete', (Request request, String sessionId) async {
    final user = request.context[authenticatedUserContextKey] as AuthenticatedUser;
    final session = await puzzleService.completeSession(
      sessionId: sessionId,
      userId: user.uid,
    );
    return jsonResponse(session.toJson());
  });

  return router.call;
}
