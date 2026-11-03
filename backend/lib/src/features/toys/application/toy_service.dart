import '../domain/repositories/toy_repository.dart';
import '../domain/toy.dart';

final class ToyService {
  const ToyService(this._repository);

  final ToyRepository _repository;

  Future<List<ToyShelf>> getShelves() => _repository.getShelves();

  Future<List<ToyArea>> getAreas({String? shelfId}) =>
      _repository.getAreas(shelfId: shelfId);

  Future<List<Toy>> getToys({
    String? shelfId,
    String? areaId,
    int limit = 50,
    int offset = 0,
  }) =>
      _repository.getToys(
        shelfId: shelfId,
        areaId: areaId,
        limit: limit,
        offset: offset,
      );

  Future<Toy?> getToyById(String toyId) => _repository.getToyById(toyId);

  Future<ToyProgress> getProgress(String userId) =>
      _repository.getProgress(userId);
}
