import '../../../../core/errors/app_exception.dart';
import '../repositories/economy_repository.dart';

final class SpendDiamonds {
  const SpendDiamonds(this._repository);

  final EconomyRepository _repository;

  Future<int> call({
    required String playerId,
    required int amount,
    required String reason,
    required String idempotencyKey,
  }) {
    if (amount <= 0) {
      throw const ValidationException('Elmas miktarı pozitif olmalıdır.');
    }
    if (playerId.isEmpty || idempotencyKey.isEmpty || reason.isEmpty) {
      throw const ValidationException('İşlem bilgileri eksik.');
    }
    return _repository.spendDiamonds(
      playerId: playerId,
      amount: amount,
      reason: reason,
      idempotencyKey: idempotencyKey,
    );
  }
}
