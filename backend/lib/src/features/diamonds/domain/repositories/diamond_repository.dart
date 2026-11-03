import '../diamond_wallet.dart';

abstract interface class DiamondRepository {
  Future<DiamondWallet> getOrCreateWallet(String userId);
  Future<List<DiamondLedgerEntry>> getLedger(String userId, {int limit = 50});
  Future<DiamondWallet> credit({
    required String userId,
    required int amount,
    required DiamondTransactionType type,
    required String description,
    String? referenceId,
  });
  Future<DiamondWallet> debit({
    required String userId,
    required int amount,
    required DiamondTransactionType type,
    required String description,
    String? referenceId,
  });
}
