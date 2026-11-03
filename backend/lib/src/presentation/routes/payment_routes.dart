import 'dart:convert';

import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import '../../core/errors/app_exception.dart';
import '../../core/http/json_response.dart';
import '../../core/security/authenticated_user.dart';
import '../../features/payments/application/payment_service.dart';
import '../../features/payments/domain/payment.dart';

Handler createPaymentRoutes(PaymentService paymentService) {
  final router = Router();

  router.post('/', (Request request) async {
    final user = request.context[authenticatedUserContextKey] as AuthenticatedUser;
    final body = await request.readAsString();
    if (body.isEmpty) throw const ValidationException('Request body zorunludur.');
    final json = jsonDecode(body) as Map<String, Object?>;

    final provider = PaymentProvider.parse(json['provider']);
    final amount = (json['amount'] as num?)?.toDouble() ?? 0.0;
    final currency = (json['currency'] as String?) ?? 'TRY';
    final productId = (json['productId'] as String?) ?? '';
    final productType = (json['productType'] as String?) ?? 'diamonds';

    if (amount <= 0 || productId.isEmpty) {
      throw const ValidationException('Tutar ve ürün bilgisi geçerli olmalıdır.');
    }

    final payment = await paymentService.initiatePayment(
      userId: user.uid,
      provider: provider,
      amount: amount,
      currency: currency,
      productId: productId,
      productType: productType,
    );
    return jsonResponse(payment.toJson(), statusCode: 201);
  });

  router.get('/<paymentId>', (Request _, String paymentId) async {
    final payment = await paymentService.getPayment(paymentId);
    if (payment == null) throw const NotFoundException('Ödeme bulunamadı.');
    return jsonResponse(payment.toJson());
  });

  router.get('/<paymentId>/status', (Request _, String paymentId) async {
    final payment = await paymentService.getPayment(paymentId);
    if (payment == null) throw const NotFoundException('Ödeme bulunamadı.');
    final saga = await paymentService.getSaga(paymentId);

    return jsonResponse({
      'paymentId': payment.id,
      'status': payment.status.value,
      'provider': payment.provider.value,
      'sagaStatus': saga?.status.value ?? 'not_available',
      'updatedAt': payment.updatedAt.toIso8601String(),
    });
  });

  router.post('/google-play/verify', (Request request) async {
    final user = request.context[authenticatedUserContextKey] as AuthenticatedUser;
    final body = await request.readAsString();
    if (body.isEmpty) throw const ValidationException('Request body zorunludur.');
    final json = jsonDecode(body) as Map<String, Object?>;

    final paymentId = json['paymentId'] as String?;
    final purchaseToken = json['purchaseToken'] as String?;
    final productId = json['productId'] as String?;

    if (paymentId == null || purchaseToken == null || productId == null) {
      throw const ValidationException('paymentId, purchaseToken ve productId zorunludur.');
    }

    final verified = await paymentService.verifyGooglePlay(
      paymentId: paymentId,
      userId: user.uid,
      purchaseToken: purchaseToken,
      productId: productId,
    );
    return jsonResponse(verified.toJson());
  });

  router.post('/apple/verify', (Request request) async {
    final user = request.context[authenticatedUserContextKey] as AuthenticatedUser;
    final body = await request.readAsString();
    if (body.isEmpty) throw const ValidationException('Request body zorunludur.');
    final json = jsonDecode(body) as Map<String, Object?>;

    final paymentId = json['paymentId'] as String?;
    final receipt = json['transactionReceipt'] as String?;
    final productId = json['productId'] as String?;

    if (paymentId == null || receipt == null || productId == null) {
      throw const ValidationException('paymentId, transactionReceipt ve productId zorunludur.');
    }

    final verified = await paymentService.verifyApple(
      paymentId: paymentId,
      userId: user.uid,
      transactionReceipt: receipt,
      productId: productId,
    );
    return jsonResponse(verified.toJson());
  });

  return router.call;
}

Handler createPayTrCallbackRoute(PaymentService paymentService) {
  final router = Router();

  router.post('/payments/paytr/callback', (Request request) async {
    final formString = await request.readAsString();
    final params = Uri.splitQueryString(formString);

    final merchantOid = params['merchant_oid'];
    final status = params['status'];
    final totalAmount = double.tryParse(params['total_amount'] ?? '0') ?? 0.0;
    final hash = params['hash'] ?? '';

    if (merchantOid == null || status == null) {
      return Response(400, body: 'BAD REQUEST');
    }

    await paymentService.handlePayTrCallback(
      merchantOid: merchantOid,
      status: status,
      totalAmount: totalAmount,
      hash: hash,
    );

    // PayTR callback onay cevabı
    return Response.ok('OK');
  });

  return router.call;
}
