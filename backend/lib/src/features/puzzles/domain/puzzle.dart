enum PuzzleType {
  math('math', 'Matematik'),
  wordle('wordle', 'Wordle'),
  letterScramble('letter_scramble', 'Karışık Harf'),
  multipleChoice('multiple_choice', 'Şıklı Soru');

  const PuzzleType(this.value, this.label);
  final String value;
  final String label;

  static PuzzleType parse(Object? value) {
    for (final item in values) {
      if (item.value == value || item.name == value) return item;
    }
    return PuzzleType.math;
  }
}

enum PuzzleDifficulty {
  easy('easy', 1),
  medium('medium', 2),
  hard('hard', 3);

  const PuzzleDifficulty(this.value, this.level);
  final String value;
  final int level;

  static PuzzleDifficulty parse(Object? value) {
    for (final item in values) {
      if (item.value == value || item.name == value) return item;
    }
    return PuzzleDifficulty.easy;
  }
}

final class PuzzleQuestion {
  const PuzzleQuestion({
    required this.id,
    required this.type,
    required this.difficulty,
    required this.ageGroup,
    required this.prompt,
    required this.options,
    required this.letterBank,
    required this.normalizedAnswer,
    required this.rewardDiamonds,
  });

  final String id;
  final PuzzleType type;
  final PuzzleDifficulty difficulty;
  final String ageGroup;
  final String prompt;
  final List<String> options;
  final List<String> letterBank;
  final String normalizedAnswer;
  final int rewardDiamonds;

  bool checkAnswer(String answer) {
    final cleanInput = answer.trim().toLowerCase();
    final cleanTarget = normalizedAnswer.trim().toLowerCase();
    return cleanInput == cleanTarget;
  }

  Map<String, Object?> toClientJson() => {
        'id': id,
        'type': type.value,
        'difficulty': difficulty.value,
        'ageGroup': ageGroup,
        'prompt': prompt,
        'options': options,
        'letterBank': letterBank,
        'rewardDiamonds': rewardDiamonds,
      };

  Map<String, Object?> toFirestoreJson() => {
        'id': id,
        'type': type.value,
        'difficulty': difficulty.value,
        'ageGroup': ageGroup,
        'prompt': prompt,
        'options': options,
        'letterBank': letterBank,
        'normalizedAnswer': normalizedAnswer,
        'rewardDiamonds': rewardDiamonds,
      };
}

enum PuzzleSessionStatus {
  active('active'),
  completed('completed'),
  failed('failed');

  const PuzzleSessionStatus(this.value);
  final String value;

  static PuzzleSessionStatus parse(Object? value) {
    for (final item in values) {
      if (item.value == value || item.name == value) return item;
    }
    return PuzzleSessionStatus.active;
  }
}

final class PuzzleSession {
  const PuzzleSession({
    required this.id,
    required this.userId,
    required this.questionId,
    required this.status,
    required this.attempts,
    required this.maxAttempts,
    required this.startedAt,
    required this.completedAt,
    required this.isCorrect,
    required this.rewardDiamonds,
  });

  final String id;
  final String userId;
  final String questionId;
  final PuzzleSessionStatus status;
  final int attempts;
  final int maxAttempts;
  final DateTime startedAt;
  final DateTime? completedAt;
  final bool isCorrect;
  final int rewardDiamonds;

  Map<String, Object?> toJson() => {
        'id': id,
        'userId': userId,
        'questionId': questionId,
        'status': status.value,
        'attempts': attempts,
        'maxAttempts': maxAttempts,
        'startedAt': startedAt.toIso8601String(),
        'completedAt': completedAt?.toIso8601String(),
        'isCorrect': isCorrect,
        'rewardDiamonds': rewardDiamonds,
      };
}
