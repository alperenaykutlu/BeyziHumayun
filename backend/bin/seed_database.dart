import 'dart:io';

import 'package:google_cloud_firestore/google_cloud_firestore.dart';
import 'package:logger/logger.dart';
import 'package:pinyata_backend/src/config/app_config.dart';
import 'package:pinyata_backend/src/features/eggs/domain/egg_catalog.dart';
import 'package:pinyata_backend/src/infrastructure/firebase/firebase_services.dart';

Future<void> main(List<String> args) async {
  final logger = Logger(printer: SimplePrinter(printTime: true));
  logger.i('Pinyata Veritabanı Seeding işlemi başlatılıyor...');

  final config = AppConfig.fromEnvironment(Platform.environment);
  final firebase = FirebaseServices.initialize(projectId: config.firebaseProjectId);
  final firestore = firebase.firestore;

  await _seedEggCatalog(firestore, logger);
  await _seedProvinces(firestore, logger);
  await _seedToysAndShelves(firestore, logger);
  await _seedPuzzleQuestions(firestore, logger);

  logger.i('Tüm seeding işlemleri başarıyla tamamlandı!');
  exit(0);
}

Future<void> _seedEggCatalog(Firestore firestore, Logger logger) async {
  logger.i('Yumurta türleri ve zorluk kademeleri yükleniyor...');

  final eggTypesCol = firestore.collection('eggTypes');
  for (final type in EggType.values) {
    await eggTypesCol.doc(type.id).set({
      'id': type.id,
      'label': type.label,
      'valueOrder': type.valueOrder,
      'published': true,
    });
  }

  final diffCol = firestore.collection('difficultyTiers');
  for (final diff in EggDifficulty.values) {
    await diffCol.doc(diff.id).set({
      'id': diff.id,
      'label': diff.label,
      'level': diff.level,
      'published': true,
    });
  }

  // 42 kombinasyonluk (7 tür x 6 kademe) yumurta yapılandırmaları
  final eggConfigsCol = firestore.collection('eggConfigurations');
  for (final type in EggType.values) {
    for (final diff in EggDifficulty.values) {
      final configId = '${type.id}_${diff.id}';
      final tapReq = _tapRequirementFor(diff);
      await eggConfigsCol.doc(configId).set({
        'id': configId,
        'eggTypeId': type.id,
        'difficultyId': diff.id,
        'tapRequirement': tapReq,
        'crackStages': [
          (tapReq * 0.25).round(),
          (tapReq * 0.50).round(),
          (tapReq * 0.75).round(),
        ],
        'enabled': true,
        'published': true,
      });
    }
  }
}

int _tapRequirementFor(EggDifficulty diff) {
  return switch (diff) {
    EggDifficulty.bronze => 50,
    EggDifficulty.silver => 80,
    EggDifficulty.gold => 120,
    EggDifficulty.diamond => 180,
    EggDifficulty.rare => 250,
    EggDifficulty.yekta => 350,
  };
}

Future<void> _seedProvinces(Firestore firestore, Logger logger) async {
  logger.i('81 İl verisi yükleniyor...');
  final provincesCol = firestore.collection('provinces');

  for (var i = 0; i < 81; i++) {
    final plate = (i + 1).toString().padLeft(2, '0');
    final name = _provinceNames[i];
    await provincesCol.doc(plate).set({
      'plateCode': plate,
      'name': name,
      'region': _provinceRegions[i],
      'order': i + 1,
      'published': true,
    });
  }
}

Future<void> _seedToysAndShelves(Firestore firestore, Logger logger) async {
  logger.i('10 Raf ve 100 Oyuncak Alanı yükleniyor...');
  final shelvesCol = firestore.collection('toyShelves');
  final areasCol = firestore.collection('toyAreas');
  final toysCol = firestore.collection('toys');
  final invCol = firestore.collection('inventory');

  for (var s = 1; s <= 10; s++) {
    final sId = 'shelf_$s';
    await shelvesCol.doc(sId).set({
      'id': sId,
      'order': s,
      'title': '$s. Raf - ${_shelfCategories[s - 1]}',
      'category': _shelfCategories[s - 1],
      'published': true,
    });

    for (var a = 1; a <= 10; a++) {
      final globalAreaNum = (s - 1) * 10 + a;
      final areaId = 'area_$globalAreaNum';
      await areasCol.doc(areaId).set({
        'id': areaId,
        'shelfId': sId,
        'areaNumber': globalAreaNum,
        'isUnlockedByDefault': globalAreaNum == 1,
        'requiredMilestoneEggs': globalAreaNum * 10,
        'published': true,
      });

      // İlk birkaç alana örnek oyuncaklar ekle
      if (globalAreaNum <= 5) {
        for (var t = 1; t <= 3; t++) {
          final toyId = 'toy_${globalAreaNum}_$t';
          const price = 149.90;
          await toysCol.doc(toyId).set({
            'id': toyId,
            'shelfId': sId,
            'areaId': areaId,
            'name': 'Oyuncak #$globalAreaNum-$t',
            'price': price,
            'stock': 20,
            'imageUrl': 'https://storage.googleapis.com/pinyata/toys/toy_$t.png',
            'description': 'Eğlenceli ve güvenli pinyata oyuncağı.',
            'published': true,
          });

          await invCol.doc(toyId).set({
            'toyId': toyId,
            'stock': 20,
            'reserved': 0,
            'published': true,
          });
        }
      }
    }
  }
}

Future<void> _seedPuzzleQuestions(Firestore firestore, Logger logger) async {
  logger.i('Örnek Bulmaca Soru Havuzu yükleniyor...');
  final questionsCol = firestore.collection('puzzleQuestions');

  final questions = [
    {
      'id': 'q_math_1',
      'type': 'math',
      'difficulty': 'easy',
      'ageGroup': '7-12',
      'prompt': '5 x 6 işleminin sonucu kaçtır?',
      'options': ['25', '30', '35', '40'],
      'letterBank': <String>[],
      'normalizedAnswer': '30',
      'rewardDiamonds': 2,
      'published': true,
    },
    {
      'id': 'q_math_2',
      'type': 'math',
      'difficulty': 'medium',
      'ageGroup': '12-16',
      'prompt': 'Bir sayının 3 katının 5 eksiği 16 dır. Bu sayı kaçtır?',
      'options': ['5', '7', '8', '9'],
      'letterBank': <String>[],
      'normalizedAnswer': '7',
      'rewardDiamonds': 3,
      'published': true,
    },
    {
      'id': 'q_wordle_1',
      'type': 'wordle',
      'difficulty': 'easy',
      'ageGroup': 'all',
      'prompt': '5 harfli sevimli bir evcil hayvan: K _ D İ',
      'options': <String>[],
      'letterBank': ['K', 'E', 'D', 'İ', 'L', 'M', 'A'],
      'normalizedAnswer': 'kedi',
      'rewardDiamonds': 3,
      'published': true,
    },
    {
      'id': 'q_scramble_1',
      'type': 'letter_scramble',
      'difficulty': 'easy',
      'ageGroup': 'all',
      'prompt': 'Harfleri birleştirip Türkiye nin başkentini bul: N A K R A A',
      'options': <String>[],
      'letterBank': ['A', 'N', 'K', 'A', 'R', 'A'],
      'normalizedAnswer': 'ankara',
      'rewardDiamonds': 2,
      'published': true,
    },
    {
      'id': 'q_mc_1',
      'type': 'multiple_choice',
      'difficulty': 'easy',
      'ageGroup': 'all',
      'prompt': 'Güneş sistemimizdeki en büyük gezegen hangisidir?',
      'options': ['Dünya', 'Mars', 'Jüpiter', 'Satürn'],
      'letterBank': <String>[],
      'normalizedAnswer': 'jüpiter',
      'rewardDiamonds': 2,
      'published': true,
    },
  ];

  for (final q in questions) {
    await questionsCol.doc(q['id'] as String).set(q);
  }
}

const _shelfCategories = [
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

const _provinceNames = [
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

const _provinceRegions = [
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
