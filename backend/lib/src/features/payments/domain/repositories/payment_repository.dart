import '../payment.dart';

abstract interface class PaymentRepository {
  Future<PaymentOrder> createPayment({
    required String userId,
    required PaymentProvider provider,
    required double amount,
    required String currency,
    required String productId,
    required String productType,
  });

  Future<PaymentOrder?> getPaymentById(String paymentId);

  Future<PaymentSagaState?> getSagaByPaymentId(String paymentId);

  Future<PaymentOrder> processPayTrCallback({
    required String merchantOid,
    required String status,
    required double totalAmount,
    required String hash,
  });

  Future<PaymentOrder> verifyGooglePlay({
    required String paymentId,
    required String userId,
    required String purchaseToken,
    required String productId,
  });

  Future<PaymentOrder> verifyApple({
    required String paymentId,
    required String userId,
    required String transactionReceipt,
    required String productId,
  });
}
