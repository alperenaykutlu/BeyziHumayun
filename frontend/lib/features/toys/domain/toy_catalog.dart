import 'dart:math' as math;

/// Layout slots only. Product identity, price, stock and eligibility must come
/// from the catalog service before ordering is enabled.
final class ToyShelf {
  const ToyShelf(this.number, this.name);

  final int number;
  final String name;

  int get firstArea => (number - 1) * 10 + 1;
}

final class ToyArea {
  const ToyArea(this.number);

  final int number;

  int get shelfNumber => ((number - 1) ~/ 10) + 1;
  int get requiredEggs => number * 10;
  Iterable<int> get toySlots =>
      Iterable<int>.generate(10, (index) => (number - 1) * 10 + index + 1);
}

const toyShelves = <ToyShelf>[
  ToyShelf(1, 'Peluş oyuncaklar'),
  ToyShelf(2, 'Arabalar ve taşıtlar'),
  ToyShelf(3, 'Dinozorlar'),
  ToyShelf(4, 'Robotlar'),
  ToyShelf(5, 'Bebekler'),
  ToyShelf(6, 'Yapı blokları'),
  ToyShelf(7, 'Hayvan figürleri'),
  ToyShelf(8, 'Eğitici oyuncaklar'),
  ToyShelf(9, 'Koleksiyon figürleri'),
  ToyShelf(10, 'Özel oyuncaklar'),
];

int unlockedAreaCount(int completedEggCount) =>
    math.min(100, math.max(0, completedEggCount) ~/ 10);

int earnedRewardClaims(int completedEggCount) =>
    math.max(0, completedEggCount) ~/ 100;

int eggsUntilNextArea(int completedEggCount) {
  if (completedEggCount >= 1000) return 0;
  final safeCount = math.max(0, completedEggCount);
  return 10 - safeCount % 10;
}
