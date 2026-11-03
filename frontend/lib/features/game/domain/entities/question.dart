import '../../../player/domain/entities/player_profile.dart';

enum Difficulty { easy, medium, hard }

enum PuzzleType { math, fillBoxes, wordle, scrambledLetters, multipleChoice }

final class Question {
  const Question({
    required this.id,
    required this.ageGroup,
    required this.difficulty,
    required this.type,
    required this.prompt,
    required this.answer,
    this.choices = const [],
  });

  final String id;
  final AgeGroup ageGroup;
  final Difficulty difficulty;
  final PuzzleType type;
  final String prompt;
  final String answer;
  final List<String> choices;
}
