import '../egg_progress.dart';

abstract interface class EggProgressRepository {
  Future<EggProgress?> getProgress(String userId);
  Future<EggProgress> initializeProgress(String userId);
  Future<EggProgress> recordTap(String userId, String eggId, {int tapsToAdd = 1});
  Future<EggProgress> completeEgg(String userId, String eggId);
  Future<List<ProvinceCollection>> getCollections(String userId);
}
