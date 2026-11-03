import '../domain/diamond_wallet.dart';
import '../domain/repositories/diamond_repository.dart';

final class DiamondService {
  const DiamondService(this._repository);

  final DiamondRepository _repository;

  Future<DiamondWallet> getBalance(String userId) {
    return _repository.getOrCreateWallet(userId);
  }

  Future<List<DiamondLedgerEntry>> getLedger(String userId, {int limit = 50}) {
    return _repository.getLedger(userId, limit: limit);
  }

  Future<DiamondWallet> spend({
    required String userId,
    required int amount,
    required DiamondTransactionType type,
    required String description,
    String? referenceId,
  }) {
    return _repository.debit(
      userId: userId,
      amount: amount,
      type: type,
      description: description,
      referenceId: referenceId,
    );
  }

  Future<DiamondWallet> reward({
    required String userId,
    required int amount,
    required DiamondTransactionType type,
    required String description,
    String? referenceId,
  }) {
    return _repository.credit(
      userId: userId,
      amount: amount,
      type: type,
      description: description,
      referenceId: referenceId,
    );
  }
}
