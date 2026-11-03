/// Economy mutations are delegated to an authenticated trusted server.
/// The client must never increment or debit a balance directly in Firestore.
abstract interface class EconomyRepository {
  /// Creates the initial wallet once; repeated calls must be idempotent.
  Future<int> initializeWallet(String playerId);

  Future<int> getDiamondBalance(String playerId);

  /// Atomically spends [amount] and returns the authoritative new balance.
  Future<int> spendDiamonds({
    required String playerId,
    required int amount,
    required String reason,
    required String idempotencyKey,
  });
}
