final class GameProgress {
  const GameProgress({
    required this.playerId,
    required this.eggCount,
    required this.currentStreak,
    required this.updatedAt,
  })  : assert(eggCount >= 0),
        assert(currentStreak >= 0);

  final String playerId;
  final int eggCount;
  final int currentStreak;
  final DateTime updatedAt;

  bool get canChooseToy => eggCount >= 100;
  int get eggsUntilToy => eggCount >= 100 ? 0 : 100 - eggCount;
}
