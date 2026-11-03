import '../../../player/domain/entities/player_profile.dart';
import '../entities/question.dart';
import '../repositories/question_repository.dart';

final class GetNextQuestion {
  const GetNextQuestion(this._repository);

  final QuestionRepository _repository;

  Future<Question?> call({
    required AgeGroup ageGroup,
    required Difficulty difficulty,
    Set<String> excludeIds = const {},
  }) =>
      _repository.nextQuestion(
        ageGroup: ageGroup,
        difficulty: difficulty,
        excludeIds: excludeIds,
      );
}
