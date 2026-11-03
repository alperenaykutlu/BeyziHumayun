final class ToyShelf {
  const ToyShelf({
    required this.id,
    required this.order,
    required this.title,
    required this.category,
  });

  final String id;
  final int order;
  final String title;
  final String category;

  Map<String, Object?> toJson() => {
        'id': id,
        'order': order,
        'title': title,
        'category': category,
      };
}

final class ToyArea {
  const ToyArea({
    required this.id,
    required this.shelfId,
    required this.areaNumber,
    required this.isUnlockedByDefault,
    required this.requiredMilestoneEggs,
  });

  final String id;
  final String shelfId;
  final int areaNumber;
  final bool isUnlockedByDefault;
  final int requiredMilestoneEggs;

  Map<String, Object?> toJson() => {
        'id': id,
        'shelfId': shelfId,
        'areaNumber': areaNumber,
        'isUnlockedByDefault': isUnlockedByDefault,
        'requiredMilestoneEggs': requiredMilestoneEggs,
      };
}

final class Toy {
  const Toy({
    required this.id,
    required this.shelfId,
    required this.areaId,
    required this.name,
    required this.price,
    required this.stock,
    required this.imageUrl,
    required this.description,
    required this.published,
  });

  final String id;
  final String shelfId;
  final String areaId;
  final String name;
  final double price;
  final int stock;
  final String imageUrl;
  final String description;
  final bool published;

  Map<String, Object?> toJson() => {
        'id': id,
        'shelfId': shelfId,
        'areaId': areaId,
        'name': name,
        'price': price,
        'stock': stock,
        'imageUrl': imageUrl,
        'description': description,
        'published': published,
      };
}

final class ToyProgress {
  const ToyProgress({
    required this.unlockedAreaIds,
    required this.totalAreas,
    required this.totalToys,
  });

  final List<String> unlockedAreaIds;
  final int totalAreas;
  final int totalToys;

  Map<String, Object?> toJson() => {
        'unlockedAreaIds': unlockedAreaIds,
        'totalAreas': totalAreas,
        'totalToys': totalToys,
      };
}
