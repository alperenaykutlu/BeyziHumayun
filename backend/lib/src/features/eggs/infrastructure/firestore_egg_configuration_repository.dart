import 'package:google_cloud_firestore/google_cloud_firestore.dart';

import '../domain/egg_catalog.dart';
import '../domain/repositories/egg_configuration_repository.dart';

final class FirestoreEggConfigurationRepository
    implements EggConfigurationRepository {
  const FirestoreEggConfigurationRepository(this._firestore);

  final Firestore _firestore;

  @override
  Future<List<EggConfiguration>> listEnabled() async {
    final snapshot = await _firestore.collection('eggConfigurations').get();
    final configurations = <EggConfiguration>[];
    for (final document in snapshot.docs) {
      final data = document.data();
      if (data['enabled'] != true) continue;
      configurations.add(_parse(document.id, data));
    }
    final pairs = <String>{};
    for (final configuration in configurations) {
      final pair = '${configuration.eggTypeId}:${configuration.difficultyId}';
      if (!pairs.add(pair)) {
        throw FormatException('Duplicate egg configuration for $pair.');
      }
    }
    configurations.sort((left, right) {
      final typeOrder = _typeOrder(left.eggTypeId) - _typeOrder(right.eggTypeId);
      return typeOrder != 0
          ? typeOrder
          : _tierOrder(left.difficultyId) - _tierOrder(right.difficultyId);
    });
    return configurations;
  }

  EggConfiguration _parse(String id, Map<String, Object?> data) {
    final eggTypeId = data['eggTypeId'];
    final difficultyId = data['difficultyId'];
    final tapRequirement = data['tapRequirement'];
    final rawCrackStages = data['crackStages'];

    if (eggTypeId is! String || !_containsEggType(eggTypeId)) {
      throw FormatException('Invalid eggTypeId in eggConfigurations/$id.');
    }
    if (difficultyId is! String || !_containsDifficulty(difficultyId)) {
      throw FormatException('Invalid difficultyId in eggConfigurations/$id.');
    }
    if (tapRequirement is! int || tapRequirement < 1) {
      throw FormatException('Invalid tapRequirement in eggConfigurations/$id.');
    }
    if (rawCrackStages is! List || rawCrackStages.isEmpty) {
      throw FormatException('Invalid crackStages in eggConfigurations/$id.');
    }
    final crackStages = rawCrackStages.cast<int>();
    if (crackStages.any((stage) => stage < 1 || stage >= tapRequirement) ||
        !_strictlyIncreasing(crackStages)) {
      throw FormatException('Invalid crackStages in eggConfigurations/$id.');
    }

    return EggConfiguration(
      id: id,
      eggTypeId: eggTypeId,
      difficultyId: difficultyId,
      tapRequirement: tapRequirement,
      crackStages: List<int>.unmodifiable(crackStages),
    );
  }

  bool _containsEggType(String id) => EggType.values.any((item) => item.id == id);

  bool _containsDifficulty(String id) =>
      EggDifficulty.values.any((item) => item.id == id);

  int _typeOrder(String id) =>
      EggType.values.firstWhere((item) => item.id == id).valueOrder;

  int _tierOrder(String id) =>
      EggDifficulty.values.firstWhere((item) => item.id == id).level;

  bool _strictlyIncreasing(List<int> values) {
    for (var index = 1; index < values.length; index++) {
      if (values[index] <= values[index - 1]) return false;
    }
    return true;
  }
}
