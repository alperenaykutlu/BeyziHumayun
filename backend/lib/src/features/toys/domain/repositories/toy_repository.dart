import '../toy.dart';

abstract interface class ToyRepository {
  Future<List<ToyShelf>> getShelves();
  Future<List<ToyArea>> getAreas({String? shelfId});
  Future<List<Toy>> getToys({
    String? shelfId,
    String? areaId,
    int limit = 50,
    int offset = 0,
  });
  Future<Toy?> getToyById(String toyId);
  Future<ToyProgress> getProgress(String userId);
}
