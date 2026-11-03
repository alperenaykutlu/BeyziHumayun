import '../domain/egg_catalog.dart';
import '../domain/repositories/egg_configuration_repository.dart';

final class GetEggCatalog {
  const GetEggCatalog(this._repository);

  final EggConfigurationRepository _repository;

  Future<EggCatalog> call() async => EggCatalog(
        await _repository.listEnabled(),
      );
}
