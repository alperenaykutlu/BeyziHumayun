import 'package:google_cloud_firestore/google_cloud_firestore.dart';

import '../domain/repositories/toy_repository.dart';
import '../domain/toy.dart';

final class FirestoreToyRepository implements ToyRepository {
  const FirestoreToyRepository(this._firestore);

  final Firestore _firestore;

  CollectionReference<Map<String, Object?>> get _shelvesCol =>
      _firestore.collection('toyShelves');

  CollectionReference<Map<String, Object?>> get _areasCol =>
      _firestore.collection('toyAreas');

  CollectionReference<Map<String, Object?>> get _toysCol =>
      _firestore.collection('toys');

  CollectionReference<Map<String, Object?>> _claimsCol(String userId) =>
      _firestore.collection('users').doc(userId).collection('rewardClaims');

  @override
  Future<List<ToyShelf>> getShelves() async {
    try {
      final snapshot = await _shelvesCol.orderBy('order').get();
      if (snapshot.docs.isNotEmpty) {
        return snapshot.docs.map((doc) => _parseShelf(doc.id, doc.data())).toList();
      }
    } catch (_) {}

    // Fallback seed 10 raf
    return List.generate(10, (i) {
      final id = 'shelf_${i + 1}';
      return ToyShelf(
        id: id,
        order: i + 1,
        title: '${i + 1}. Raf - ${_shelfCategories[i]}',
        category: _shelfCategories[i],
      );
    });
  }

  @override
  Future<List<ToyArea>> getAreas({String? shelfId}) async {
    try {
      var query = _areasCol.orderBy('areaNumber');
      if (shelfId != null) {
        query = query.where('shelfId', isEqualTo: shelfId);
      }
      final snapshot = await query.get();
      if (snapshot.docs.isNotEmpty) {
        return snapshot.docs.map((doc) => _parseArea(doc.id, doc.data())).toList();
      }
    } catch (_) {}

    // Fallback seed: 100 alan (10 raf x 10 alan)
    final areas = <ToyArea>[];
    for (var s = 1; s <= 10; s++) {
      final sId = 'shelf_$s';
      if (shelfId != null && shelfId != sId) continue;
      for (var a = 1; a <= 10; a++) {
        final globalAreaNum = (s - 1) * 10 + a;
        areas.add(
          ToyArea(
            id: 'area_$globalAreaNum',
            shelfId: sId,
            areaNumber: globalAreaNum,
            isUnlockedByDefault: globalAreaNum == 1,
            requiredMilestoneEggs: globalAreaNum * 10,
          ),
        );
      }
    }
    return areas;
  }

  @override
  Future<List<Toy>> getToys({
    String? shelfId,
    String? areaId,
    int limit = 50,
    int offset = 0,
  }) async {
    try {
      var query = _toysCol.where('published', isEqualTo: true);
      if (shelfId != null) query = query.where('shelfId', isEqualTo: shelfId);
      if (areaId != null) query = query.where('areaId', isEqualTo: areaId);

      final snapshot = await query.limit(limit).get();
      if (snapshot.docs.isNotEmpty) {
        return snapshot.docs.map((doc) => _parseToy(doc.id, doc.data())).toList();
      }
    } catch (_) {}

    // Fallback seed oyuncaklar
    final list = _seedToys.where((t) {
      if (shelfId != null && t.shelfId != shelfId) return false;
      if (areaId != null && t.areaId != areaId) return false;
      return true;
    }).skip(offset).take(limit).toList();

    return list;
  }

  @override
  Future<Toy?> getToyById(String toyId) async {
    try {
      final doc = await _toysCol.doc(toyId).get();
      final data = doc.data();
      if (data != null) return _parseToy(doc.id, data);
    } catch (_) {}

    return _seedToys.cast<Toy?>().firstWhere(
          (t) => t?.id == toyId,
          orElse: () => null,
        );
  }

  @override
  Future<ToyProgress> getProgress(String userId) async {
    final claims = await _claimsCol(userId)
        .where('rewardType', isEqualTo: 'toy_area_unlock_10_eggs')
        .get();

    final unlockedIds = <String>{'area_1'}; // İlk alan varsayılan açık
    for (final doc in claims.docs) {
      final target = doc.data()['targetId'] as String?;
      if (target != null && target.isNotEmpty) {
        unlockedIds.add(target);
      } else {
        // Otomatik sıradaki alan açma
        unlockedIds.add('area_${unlockedIds.length + 1}');
      }
    }

    return ToyProgress(
      unlockedAreaIds: unlockedIds.toList(),
      totalAreas: 100,
      totalToys: 1000,
    );
  }

  ToyShelf _parseShelf(String id, Map<String, Object?> data) {
    return ToyShelf(
      id: id,
      order: (data['order'] as num).toInt(),
      title: data['title'] as String,
      category: data['category'] as String,
    );
  }

  ToyArea _parseArea(String id, Map<String, Object?> data) {
    return ToyArea(
      id: id,
      shelfId: data['shelfId'] as String,
      areaNumber: (data['areaNumber'] as num).toInt(),
      isUnlockedByDefault: data['isUnlockedByDefault'] == true,
      requiredMilestoneEggs: (data['requiredMilestoneEggs'] as num).toInt(),
    );
  }

  Toy _parseToy(String id, Map<String, Object?> data) {
    return Toy(
      id: id,
      shelfId: data['shelfId'] as String,
      areaId: data['areaId'] as String,
      name: data['name'] as String,
      price: (data['price'] as num).toDouble(),
      stock: (data['stock'] as num).toInt(),
      imageUrl: (data['imageUrl'] as String?) ?? '',
      description: (data['description'] as String?) ?? '',
      published: data['published'] == true,
    );
  }

  static const _shelfCategories = [
    'Arabalar & Taşıtlar',
    'Bebekler & Figürler',
    'Peluş Canavarlar',
    'Zeka & Eğitici Oyunlar',
    'Robotlar & Uzay',
    'Mutfak & Meslek Setleri',
    'Lego & Yapı Blokları',
    'Açık Hava & Spor',
    'Koleksiyon Özel',
    'Altın Sandık & Efsanevi',
  ];

  static const List<Toy> _seedToys = [
    Toy(
      id: 'toy_1',
      shelfId: 'shelf_1',
      areaId: 'area_1',
      name: 'Kırmızı Yarış Arabası',
      price: 149.90,
      stock: 25,
      imageUrl: 'https://storage.googleapis.com/pinyata/toys/car_red.png',
      description: 'Hızlı ve dayanıklı die-cast yarış arabası.',
      published: true,
    ),
    Toy(
      id: 'toy_2',
      shelfId: 'shelf_1',
      areaId: 'area_1',
      name: 'Sarı İtfaiye Kamyonu',
      price: 199.90,
      stock: 18,
      imageUrl: 'https://storage.googleapis.com/pinyata/toys/truck_yellow.png',
      description: 'Merdivenli ve sirenli itfaiye aracı.',
      published: true,
    ),
    Toy(
      id: 'toy_3',
      shelfId: 'shelf_2',
      areaId: 'area_2',
      name: 'Sevimli Panda Peluşu',
      price: 249.90,
      stock: 12,
      imageUrl: 'https://storage.googleapis.com/pinyata/toys/panda_plush.png',
      description: 'Yumuşacık antialerjik peluş panda.',
      published: true,
    ),
  ];
}
