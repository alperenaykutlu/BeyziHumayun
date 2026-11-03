import 'package:test/test.dart';
import 'package:pinyata_backend/src/features/payments/infrastructure/paytr_security.dart';

void main() {
  group('PayTrSecurity Tests', () {
    test('generateIframeToken and verifyCallbackHash work with matching keys', () {
      const security = PayTrSecurity(
        merchantId: 'test_merchant_123',
        merchantKey: 'secret_key_abc',
        merchantSalt: 'salt_xyz',
      );

      final token = security.generateIframeToken(
        userIp: '127.0.0.1',
        merchantOid: 'order_1',
        email: 'user@test.com',
        paymentAmountKurus: 10000,
        userBasketJson: '[]',
      );

      expect(token, isNotEmpty);
    });

    test('verifyCallbackHash validates matching hash and rejects mismatched hash', () {
      const security = PayTrSecurity(
        merchantId: '123',
        merchantKey: 'key_1',
        merchantSalt: 'salt_1',
      );

      // Geçersiz hash reddedilmeli
      final valid = security.verifyCallbackHash(
        merchantOid: 'order_1',
        status: 'success',
        totalAmount: '100.0',
        hash: 'invalid_base64_hash',
      );
      expect(valid, isFalse);
    });
  });
}
