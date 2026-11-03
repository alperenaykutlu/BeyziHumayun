import '../../../player/domain/entities/player_profile.dart';
import '../entities/game_progress.dart';
import '../entities/question.dart';

abstract interface class QuestionRepository {
  Future<Question?> nextQuestion({
    required AgeGroup ageGroup,
    required Difficulty difficulty,
    Set<String> excludeIds = const {},
  });
}

abstract interface class ProgressRepository {
  Future<GameProgress?> getProgress(String playerId);
  Future<void> saveProgress(GameProgress progress);
  Future<void> syncPendingProgress(String playerId);
}
