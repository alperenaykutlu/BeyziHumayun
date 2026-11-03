import 'package:test/test.dart';
import 'package:pinyata_backend/src/features/puzzles/domain/puzzle.dart';

void main() {
  group('Puzzle Domain Tests', () {
    test('PuzzleQuestion checks case-insensitive answers correctly', () {
      const question = PuzzleQuestion(
        id: 'q_1',
        type: PuzzleType.wordle,
        difficulty: PuzzleDifficulty.easy,
        ageGroup: 'all',
        prompt: '5 harfli meyve: E _ L M A',
        options: [],
        letterBank: ['E', 'L', 'M', 'A'],
        normalizedAnswer: 'elma',
        rewardDiamonds: 3,
      );

      expect(question.checkAnswer('elma'), isTrue);
      expect(question.checkAnswer('ELMA '), isTrue);
      expect(question.checkAnswer('armut'), isFalse);
    });

    test('PuzzleQuestion client JSON omits normalizedAnswer', () {
      const question = PuzzleQuestion(
        id: 'q_1',
        type: PuzzleType.math,
        difficulty: PuzzleDifficulty.easy,
        ageGroup: '7-9',
        prompt: '2 + 2 = ?',
        options: ['3', '4', '5'],
        letterBank: [],
        normalizedAnswer: '4',
        rewardDiamonds: 1,
      );

      final clientJson = question.toClientJson();
      expect(clientJson.containsKey('normalizedAnswer'), isFalse);
      expect(clientJson['prompt'], equals('2 + 2 = ?'));
      expect(clientJson['rewardDiamonds'], equals(1));
    });
  });
}
