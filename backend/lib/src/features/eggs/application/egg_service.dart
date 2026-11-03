import '../domain/egg_progress.dart';
import '../domain/repositories/egg_progress_repository.dart';

final class EggService {
  const EggService(this._repository);

  final EggProgressRepository _repository;

  Future<EggProgress> getActiveEgg(String userId) async {
    final existing = await _repository.getProgress(userId);
    if (existing != null) return existing;
    return _repository.initializeProgress(userId);
  }

  Future<EggProgress> tap(String userId, String eggId, {int taps = 1}) {
    return _repository.recordTap(userId, eggId, tapsToAdd: taps);
  }

  Future<EggProgress> complete(String userId, String eggId) {
    return _repository.completeEgg(userId, eggId);
  }

  Future<EggProgress> getProgress(String userId) async {
    final progress = await _repository.getProgress(userId);
    if (progress != null) return progress;
    return _repository.initializeProgress(userId);
  }

  Future<List<ProvinceCollection>> getCollections(String userId) {
    return _repository.getCollections(userId);
  }
}
