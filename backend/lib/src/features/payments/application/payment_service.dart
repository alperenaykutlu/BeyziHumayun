import '../domain/payment.dart';
import '../domain/repositories/payment_repository.dart';

final class PaymentService {
  const PaymentService(this._repository);

  final PaymentRepository _repository;

  Future<PaymentOrder> initiatePayment({
    required String userId,
    required PaymentProvider provider,
    required double amount,
    required String currency,
    required String productId,
    required String productType,
  }) {
    return _repository.createPayment(
      userId: userId,
      provider: provider,
      amount: amount,
      currency: currency,
      productId: productId,
      productType: productType,
    );
  }

  Future<PaymentOrder?> getPayment(String paymentId) =>
      _repository.getPaymentById(paymentId);

  Future<PaymentSagaState?> getSaga(String paymentId) =>
      _repository.getSagaByPaymentId(paymentId);

  Future<PaymentOrder> handlePayTrCallback({
    required String merchantOid,
    required String status,
    required double totalAmount,
    required String hash,
  }) {
    return _repository.processPayTrCallback(
      merchantOid: merchantOid,
      status: status,
      totalAmount: totalAmount,
      hash: hash,
    );
  }

  Future<PaymentOrder> verifyGooglePlay({
    required String paymentId,
    required String userId,
    required String purchaseToken,
    required String productId,
  }) {
    return _repository.verifyGooglePlay(
      paymentId: paymentId,
      userId: userId,
      purchaseToken: purchaseToken,
      productId: productId,
    );
  }

  Future<PaymentOrder> verifyApple({
    required String paymentId,
    required String userId,
    required String transactionReceipt,
    required String productId,
  }) {
    return _repository.verifyApple(
      paymentId: paymentId,
      userId: userId,
      transactionReceipt: transactionReceipt,
      productId: productId,
    );
  }
}
