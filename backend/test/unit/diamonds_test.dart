import 'package:test/test.dart';
import 'package:pinyata_backend/src/features/diamonds/domain/diamond_wallet.dart';

void main() {
  group('Diamond Domain Tests', () {
    test('DiamondWallet serialization', () {
      final now = DateTime.now().toUtc();
      final wallet = DiamondWallet(
        userId: 'user_123',
        balance: 25,
        updatedAt: now,
        version: 1,
      );

      final json = wallet.toJson();
      expect(json['userId'], equals('user_123'));
      expect(json['balance'], equals(25));
      expect(json['version'], equals(1));
    });

    test('DiamondLedgerEntry stores transaction amount and type', () {
      final now = DateTime.now().toUtc();
      final entry = DiamondLedgerEntry(
        id: 'tx_1',
        userId: 'user_123',
        amount: 5,
        type: DiamondTransactionType.rewardAd,
        description: 'Ödüllü reklam elması',
        referenceId: 'ad_ref_1',
        balanceAfter: 30,
        createdAt: now,
      );

      expect(entry.amount, equals(5));
      expect(entry.type, equals(DiamondTransactionType.rewardAd));
      expect(entry.balanceAfter, equals(30));
    });
  });
}
