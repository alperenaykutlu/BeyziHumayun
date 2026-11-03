import '../egg_catalog.dart';

abstract interface class EggConfigurationRepository {
  Future<List<EggConfiguration>> listEnabled();
}
