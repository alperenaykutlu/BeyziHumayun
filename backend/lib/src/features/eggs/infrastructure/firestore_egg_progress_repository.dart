import 'package:google_cloud_firestore/google_cloud_firestore.dart';

import '../../../core/errors/app_exception.dart';
import '../domain/egg_catalog.dart';
import '../domain/egg_progress.dart';
import '../domain/repositories/egg_progress_repository.dart';

final class FirestoreEggProgressRepository implements EggProgressRepository {
  const FirestoreEggProgressRepository(this._firestore);

  final Firestore _firestore;

  DocumentReference<Map<String, Object?>> _progressDoc(String userId) =>
      _firestore.collection('users').doc(userId).collection('gameProgress').doc('eggProgress');

  CollectionReference<Map<String, Object?>> _completionsCol(String userId) =>
      _firestore.collection('users').doc(userId).collection('eggCompletions');

  @override
  Future<EggProgress?> getProgress(String userId) async {
    final snapshot = await _progressDoc(userId).get();
    final data = snapshot.data();
    if (data == null) return null;
    return _fromData(userId, data);
  }

  @override
  Future<EggProgress> initializeProgress(String userId) async {
    final docRef = _progressDoc(userId);
    final existing = await docRef.get();
    if (existing.exists && existing.data() != null) {
      return _fromData(userId, existing.data()!);
    }

    final initial = EggProgress(
      userId: userId,
      currentEggId: 'egg_1',
      eggTypeId: EggType.ornitorenk.id,
      difficultyId: EggDifficulty.bronze.id,
      tapCount: 0,
      tapRequirement: 50,
      currentCrackStage: 0,
      crackStages: const [15, 30, 45],
      isBroken: false,
      totalEggsBroken: 0,
      currentCycleEggCount: 0,
      cycleNumber: 1,
      currentProvinceId: 1, // 01 Adana
      updatedAt: DateTime.now().toUtc(),
    );

    await docRef.set({
      'currentEggId': initial.currentEggId,
      'eggTypeId': initial.eggTypeId,
      'difficultyId': initial.difficultyId,
      'tapCount': initial.tapCount,
      'tapRequirement': initial.tapRequirement,
      'currentCrackStage': initial.currentCrackStage,
      'crackStages': initial.crackStages,
      'isBroken': initial.isBroken,
      'totalEggsBroken': initial.totalEggsBroken,
      'currentCycleEggCount': initial.currentCycleEggCount,
      'cycleNumber': initial.cycleNumber,
      'currentProvinceId': initial.currentProvinceId,
      'updatedAt': FieldValue.serverTimestamp,
    });

    return initial;
  }

  @override
  Future<EggProgress> recordTap(String userId, String eggId, {int tapsToAdd = 1}) async {
    if (tapsToAdd < 1 || tapsToAdd > 100) {
      throw const ValidationException('Geçersiz dokunma sayısı (1-100 arası olmalıdır).');
    }

    final docRef = _progressDoc(userId);
    return await _firestore.runTransaction<EggProgress>((transaction) async {
      final snapshot = await transaction.get(docRef);
      if (!snapshot.exists || snapshot.data() == null) {
        throw const NotFoundException('Aktif yumurta ilerlemesi bulunamadı.');
      }

      final data = snapshot.data()!;
      if (data['currentEggId'] != eggId) {
        throw const ValidationException('Dokunulmak istenen yumurta aktif yumurta ile uyuşmuyor.');
      }
      if (data['isBroken'] == true) {
        throw const ConflictException('Bu yumurta zaten çatladı ve tamamlanmayı bekliyor.');
      }

      final currentTaps = (data['tapCount'] as num).toInt();
      final tapRequirement = (data['tapRequirement'] as num).toInt();
      final newTaps = (currentTaps + tapsToAdd).clamp(0, tapRequirement);

      final rawStages = (data['crackStages'] as List<Object?>? ?? const []).cast<num>();
      final crackStages = rawStages.map((e) => e.toInt()).toList();

      var stage = 0;
      for (var i = 0; i < crackStages.length; i++) {
        if (newTaps >= crackStages[i]) {
          stage = i + 1;
        }
      }

      final isBroken = newTaps >= tapRequirement;

      transaction.update(docRef, {
        'tapCount': newTaps,
        'currentCrackStage': stage,
        'isBroken': isBroken,
        'updatedAt': FieldValue.serverTimestamp,
      });

      return EggProgress(
        userId: userId,
        currentEggId: eggId,
        eggTypeId: data['eggTypeId'] as String,
        difficultyId: data['difficultyId'] as String,
        tapCount: newTaps,
        tapRequirement: tapRequirement,
        currentCrackStage: stage,
        crackStages: crackStages,
        isBroken: isBroken,
        totalEggsBroken: (data['totalEggsBroken'] as num).toInt(),
        currentCycleEggCount: (data['currentCycleEggCount'] as num).toInt(),
        cycleNumber: (data['cycleNumber'] as num).toInt(),
        currentProvinceId: (data['currentProvinceId'] as num).toInt(),
        updatedAt: DateTime.now().toUtc(),
      );
    });
  }

  @override
  Future<EggProgress> completeEgg(String userId, String eggId) async {
    final docRef = _progressDoc(userId);
    final completions = _completionsCol(userId);

    return await _firestore.runTransaction<EggProgress>((transaction) async {
      final snapshot = await transaction.get(docRef);
      if (!snapshot.exists || snapshot.data() == null) {
        throw const NotFoundException('Yumurta bulunamadı.');
      }
      final data = snapshot.data()!;
      if (data['currentEggId'] != eggId) {
        throw const ValidationException('Belirtilen yumurta aktif değil.');
      }
      if (data['isBroken'] != true) {
        throw const ValidationException('Yumurta henüz yeterli dokunmaya ulaşıp çatlamadı.');
      }

      final totalBroken = (data['totalEggsBroken'] as num).toInt() + 1;
      var cycleEgg = (data['currentCycleEggCount'] as num).toInt() + 1;
      var cycleNum = (data['cycleNumber'] as num).toInt();
      var provinceId = (data['currentProvinceId'] as num).toInt();

      // 100 yumurtalık döngü kuralı (100 olunca döngü sıfırlanır, yeni döngüye geçilir)
      if (cycleEgg >= 100) {
        cycleEgg = 0;
        cycleNum += 1;
      }

      // 81 il döngüsü
      provinceId = (provinceId % 81) + 1;

      // Sonraki yumurta türü ve zorluğu belirleme
      final nextType = _determineNextEggType(totalBroken);
      final nextDifficulty = _determineNextDifficulty(totalBroken);
      final nextTapReq = _calculateTapRequirement(nextDifficulty);
      final nextCrackStages = _calculateCrackStages(nextTapReq);
      final nextEggId = 'egg_${totalBroken + 1}';

      // Tamamlama kaydını sub-collection'a yaz
      final completionDoc = completions.doc(eggId);
      transaction.set(completionDoc, {
        'eggId': eggId,
        'eggTypeId': data['eggTypeId'],
        'difficultyId': data['difficultyId'],
        'completedAt': FieldValue.serverTimestamp,
        'cycleNumber': data['cycleNumber'],
        'cycleEggIndex': data['currentCycleEggCount'],
        'provinceId': data['currentProvinceId'],
      });

      // Aktif yumurta durumunu sonraki yumurtaya güncelle
      transaction.update(docRef, {
        'currentEggId': nextEggId,
        'eggTypeId': nextType.id,
        'difficultyId': nextDifficulty.id,
        'tapCount': 0,
        'tapRequirement': nextTapReq,
        'currentCrackStage': 0,
        'crackStages': nextCrackStages,
        'isBroken': false,
        'totalEggsBroken': totalBroken,
        'currentCycleEggCount': cycleEgg,
        'cycleNumber': cycleNum,
        'currentProvinceId': provinceId,
        'updatedAt': FieldValue.serverTimestamp,
      });

      return EggProgress(
        userId: userId,
        currentEggId: nextEggId,
        eggTypeId: nextType.id,
        difficultyId: nextDifficulty.id,
        tapCount: 0,
        tapRequirement: nextTapReq,
        currentCrackStage: 0,
        crackStages: nextCrackStages,
        isBroken: false,
        totalEggsBroken: totalBroken,
        currentCycleEggCount: cycleEgg,
        cycleNumber: cycleNum,
        currentProvinceId: provinceId,
        updatedAt: DateTime.now().toUtc(),
      );
    });
  }

  @override
  Future<List<ProvinceCollection>> getCollections(String userId) async {
    final progress = await getProgress(userId);
    final totalBroken = progress?.totalEggsBroken ?? 0;

    // 81 İl için koleksiyon ilerleme haritası
    return List.generate(81, (index) {
      final id = index + 1;
      final completed = (totalBroken >= id) ? 1 : 0;
      return ProvinceCollection(
        provinceId: id,
        provinceName: _provinceNames[id - 1],
        plateCode: id.toString().padLeft(2, '0'),
        region: _provinceRegions[id - 1],
        targetEggs: 1,
        completedEggs: completed,
        isCompleted: completed >= 1,
      );
    });
  }

  EggProgress _fromData(String userId, Map<String, Object?> data) {
    return EggProgress(
      userId: userId,
      currentEggId: data['currentEggId'] as String,
      eggTypeId: data['eggTypeId'] as String,
      difficultyId: data['difficultyId'] as String,
      tapCount: (data['tapCount'] as num).toInt(),
      tapRequirement: (data['tapRequirement'] as num).toInt(),
      currentCrackStage: (data['currentCrackStage'] as num).toInt(),
      crackStages: (data['crackStages'] as List<Object?>? ?? const [])
          .cast<num>()
          .map((e) => e.toInt())
          .toList(),
      isBroken: data['isBroken'] == true,
      totalEggsBroken: (data['totalEggsBroken'] as num).toInt(),
      currentCycleEggCount: (data['currentCycleEggCount'] as num).toInt(),
      cycleNumber: (data['cycleNumber'] as num).toInt(),
      currentProvinceId: (data['currentProvinceId'] as num).toInt(),
      updatedAt: _toDateTime(data['updatedAt']),
    );
  }

  DateTime _toDateTime(Object? value) {
    if (value is Timestamp) return value.toDate().toUtc();
    if (value is DateTime) return value.toUtc();
    return DateTime.now().toUtc();
  }

  EggType _determineNextEggType(int totalBroken) {
    final types = EggType.values;
    final index = (totalBroken ~/ 10) % types.length;
    return types[index];
  }

  EggDifficulty _determineNextDifficulty(int totalBroken) {
    final diffs = EggDifficulty.values;
    final index = (totalBroken ~/ 5) % diffs.length;
    return diffs[index];
  }

  int _calculateTapRequirement(EggDifficulty diff) {
    return switch (diff) {
      EggDifficulty.bronze => 50,
      EggDifficulty.silver => 80,
      EggDifficulty.gold => 120,
      EggDifficulty.diamond => 180,
      EggDifficulty.rare => 250,
      EggDifficulty.yekta => 350,
    };
  }

  List<int> _calculateCrackStages(int tapReq) {
    return [
      (tapReq * 0.25).round(),
      (tapReq * 0.50).round(),
      (tapReq * 0.75).round(),
    ];
  }

  static const _provinceNames = [
    'Adana', 'Adıyaman', 'Afyonkarahisar', 'Ağrı', 'Amasya', 'Ankara', 'Antalya', 'Artvin',
    'Aydın', 'Balıkesir', 'Bilecik', 'Bingöl', 'Bitlis', 'Bolu', 'Burdur', 'Bursa',
    'Çanakkale', 'Çankırı', 'Çorum', 'Denizli', 'Diyarbakır', 'Edirne', 'Elazığ', 'Erzincan',
    'Erzurum', 'Eskişehir', 'Gaziantep', 'Giresun', 'Gümüşhane', 'Hakkari', 'Hatay', 'Isparta',
    'Mersin', 'İstanbul', 'İzmir', 'Kars', 'Kastamonu', 'Kayseri', 'Kırklareli', 'Kırşehir',
    'Kocaeli', 'Konya', 'Kütahya', 'Malatya', 'Manisa', 'Kahramanmaraş', 'Mardin', 'Muğla',
    'Muş', 'Nevşehir', 'Niğde', 'Ordu', 'Rize', 'Sakarya', 'Samsun', 'Siirt',
    'Sinop', 'Sivas', 'Tekirdağ', 'Tokat', 'Trabzon', 'Tunceli', 'Şanlıurfa', 'Uşak',
    'Van', 'Yozgat', 'Zonguldak', 'Aksaray', 'Bayburt', 'Karaman', 'Kırıkkale', 'Batman',
    'Şırnak', 'Bartın', 'Ardahan', 'Iğdır', 'Yalova', 'Karabük', 'Kilis', 'Osmaniye', 'Düzce',
  ];

  static const _provinceRegions = [
    'Akdeniz', 'Güneydoğu Anadolu', 'Ege', 'Doğu Anadolu', 'Karadeniz', 'İç Anadolu', 'Akdeniz', 'Karadeniz',
    'Ege', 'Marmara', 'Marmara', 'Doğu Anadolu', 'Doğu Anadolu', 'Karadeniz', 'Akdeniz', 'Marmara',
    'Marmara', 'İç Anadolu', 'Karadeniz', 'Ege', 'Güneydoğu Anadolu', 'Marmara', 'Doğu Anadolu', 'Doğu Anadolu',
    'Doğu Anadolu', 'İç Anadolu', 'Güneydoğu Anadolu', 'Karadeniz', 'Karadeniz', 'Doğu Anadolu', 'Akdeniz', 'Akdeniz',
    'Akdeniz', 'Marmara', 'Ege', 'Doğu Anadolu', 'Karadeniz', 'İç Anadolu', 'Marmara', 'İç Anadolu',
    'Marmara', 'İç Anadolu', 'Ege', 'Doğu Anadolu', 'Ege', 'Akdeniz', 'Güneydoğu Anadolu', 'Ege',
    'Doğu Anadolu', 'İç Anadolu', 'İç Anadolu', 'Karadeniz', 'Karadeniz', 'Marmara', 'Karadeniz', 'Güneydoğu Anadolu',
    'Karadeniz', 'İç Anadolu', 'Marmara', 'Karadeniz', 'Karadeniz', 'Doğu Anadolu', 'Güneydoğu Anadolu', 'Ege',
    'Doğu Anadolu', 'İç Anadolu', 'Karadeniz', 'İç Anadolu', 'Karadeniz', 'İç Anadolu', 'İç Anadolu', 'Güneydoğu Anadolu',
    'Güneydoğu Anadolu', 'Karadeniz', 'Doğu Anadolu', 'Doğu Anadolu', 'Marmara', 'Karadeniz', 'Güneydoğu Anadolu', 'Akdeniz', 'Karadeniz',
  ];
}
