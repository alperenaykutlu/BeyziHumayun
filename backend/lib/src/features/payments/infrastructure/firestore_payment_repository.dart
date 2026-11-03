import 'package:google_cloud_firestore/google_cloud_firestore.dart';
import 'package:uuid/uuid.dart';

import '../../../core/errors/app_exception.dart';
import '../../diamonds/domain/diamond_wallet.dart';
import '../../diamonds/domain/repositories/diamond_repository.dart';
import '../domain/payment.dart';
import '../domain/repositories/payment_repository.dart';
import 'circuit_breaker.dart';
import 'paytr_security.dart';

final class FirestorePaymentRepository implements PaymentRepository {
  FirestorePaymentRepository(
    this._firestore,
    this._diamondRepository, {
    PayTrSecurity? payTrSecurity,
  }) : _payTrSecurity = payTrSecurity ??
            const PayTrSecurity(
              merchantId: '',
              merchantKey: '',
              merchantSalt: '',
            );

  final Firestore _firestore;
  final DiamondRepository _diamondRepository;
  final PayTrSecurity _payTrSecurity;

  final ProviderCircuitBreaker _payTrBreaker =
      ProviderCircuitBreaker(name: 'PayTR');
  final ProviderCircuitBreaker _googlePlayBreaker =
      ProviderCircuitBreaker(name: 'GooglePlay');
  final ProviderCircuitBreaker _appleBreaker =
      ProviderCircuitBreaker(name: 'AppleIAP');

  CollectionReference<Map<String, Object?>> get _paymentsCol =>
      _firestore.collection('payments');

  CollectionReference<Map<String, Object?>> get _sagasCol =>
      _firestore.collection('paymentSagas');

  CollectionReference<Map<String, Object?>> get _inboxCol =>
      _firestore.collection('paymentInbox');

  CollectionReference<Map<String, Object?>> get _outboxCol =>
      _firestore.collection('outbox');

  @override
  Future<PaymentOrder> createPayment({
    required String userId,
    required PaymentProvider provider,
    required double amount,
    required String currency,
    required String productId,
    required String productType,
  }) async {
    // Provider Circuit Breaker kontrolü
    final breaker = switch (provider) {
      PaymentProvider.paytr => _payTrBreaker,
      PaymentProvider.googlePlay => _googlePlayBreaker,
      PaymentProvider.appleIap => _appleBreaker,
    };

    return breaker.run(() async {
      final paymentId = const Uuid().v4();
      final sagaId = const Uuid().v4();
      final now = DateTime.now().toUtc();

      final payment = PaymentOrder(
        id: paymentId,
        userId: userId,
        provider: provider,
        amount: amount,
        currency: currency,
        productId: productId,
        productType: productType,
        status: PaymentStatus.pending,
        providerReference: null,
        createdAt: now,
        updatedAt: now,
      );

      final paymentDoc = _paymentsCol.doc(paymentId);
      final sagaDoc = _sagasCol.doc(sagaId);

      await _firestore.runTransaction((transaction) async {
        transaction.set(paymentDoc, {
          'id': payment.id,
          'userId': payment.userId,
          'provider': payment.provider.value,
          'amount': payment.amount,
          'currency': payment.currency,
          'productId': payment.productId,
          'productType': payment.productType,
          'status': payment.status.value,
          'providerReference': null,
          'createdAt': FieldValue.serverTimestamp,
          'updatedAt': FieldValue.serverTimestamp,
        });

        transaction.set(sagaDoc, {
          'sagaId': sagaId,
          'paymentId': paymentId,
          'userId': userId,
          'sagaType': 'payment_fulfillment',
          'currentStep': 'awaiting_provider',
          'status': SagaStatus.pendingProvider.value,
          'retryCount': 0,
          'startedAt': FieldValue.serverTimestamp,
          'updatedAt': FieldValue.serverTimestamp,
        });
      });

      return payment;
    });
  }

  @override
  Future<PaymentOrder?> getPaymentById(String paymentId) async {
    final doc = await _paymentsCol.doc(paymentId).get();
    final data = doc.data();
    if (data == null) return null;
    return _parsePayment(doc.id, data);
  }

  @override
  Future<PaymentSagaState?> getSagaByPaymentId(String paymentId) async {
    final snapshot = await _sagasCol
        .where('paymentId', isEqualTo: paymentId)
        .limit(1)
        .get();

    if (snapshot.docs.isEmpty) return null;
    final doc = snapshot.docs.first;
    return _parseSaga(doc.id, doc.data());
  }

  @override
  Future<PaymentOrder> processPayTrCallback({
    required String merchantOid,
    required String status,
    required double totalAmount,
    required String hash,
  }) async {
    // 1. PayTR HMAC-SHA256 İmza Doğrulaması
    final isValidHash = _payTrSecurity.verifyCallbackHash(
      merchantOid: merchantOid,
      status: status,
      totalAmount: totalAmount.toString(),
      hash: hash,
    );
    if (!isValidHash) {
      throw const UnauthorizedException();
    }

    // 2. Idempotency kontrolü
    final inboxDoc = _inboxCol.doc(merchantOid);
    final existingInbox = await inboxDoc.get();
    if (existingInbox.exists) {
      final existingPayment = await getPaymentById(merchantOid);
      if (existingPayment != null) return existingPayment;
    }

    final isSuccess = status.toLowerCase() == 'success';
    final paymentDoc = _paymentsCol.doc(merchantOid);

    return await _firestore.runTransaction<PaymentOrder>((transaction) async {
      final paymentSnap = await transaction.get(paymentDoc);
      if (!paymentSnap.exists || paymentSnap.data() == null) {
        throw const NotFoundException('Ödeme kaydı bulunamadı.');
      }
      final data = paymentSnap.data()!;
      final userId = data['userId'] as String;
      final productType = data['productType'] as String;
      final productId = data['productId'] as String;

      final newStatus = isSuccess ? PaymentStatus.completed : PaymentStatus.failed;

      // Inbox kaydı
      transaction.set(inboxDoc, {
        'eventId': merchantOid,
        'provider': 'paytr',
        'status': status,
        'receivedAt': FieldValue.serverTimestamp,
      });

      // Payment güncellemesi
      transaction.update(paymentDoc, {
        'status': newStatus.value,
        'updatedAt': FieldValue.serverTimestamp,
      });

      // Transactional Outbox kaydı
      final outboxDoc = _outboxCol.doc(const Uuid().v4());
      transaction.set(outboxDoc, {
        'aggregateId': merchantOid,
        'eventType': isSuccess ? 'PaymentVerified' : 'PaymentFailed',
        'payload': {
          'paymentId': merchantOid,
          'userId': userId,
          'amount': totalAmount,
        },
        'status': 'pending',
        'retryCount': 0,
        'createdAt': FieldValue.serverTimestamp,
      });

      // Eğer başarılıysa ve elmas ise entitlement yükle
      if (isSuccess && productType == 'diamonds') {
        final diamondAmount = _resolveDiamondAmount(productId);
        await _diamondRepository.credit(
          userId: userId,
          amount: diamondAmount,
          type: DiamondTransactionType.inAppPurchase,
          description: 'Satın alınan elmas paketi ($productId)',
          referenceId: merchantOid,
        );
      }

      return PaymentOrder(
        id: merchantOid,
        userId: userId,
        provider: PaymentProvider.paytr,
        amount: totalAmount,
        currency: 'TRY',
        productId: productId,
        productType: productType,
        status: newStatus,
        providerReference: merchantOid,
        createdAt: _toDateTime(data['createdAt']),
        updatedAt: DateTime.now().toUtc(),
      );
    });
  }

  @override
  Future<PaymentOrder> verifyGooglePlay({
    required String paymentId,
    required String userId,
    required String purchaseToken,
    required String productId,
  }) async {
    return _googlePlayBreaker.run(() async {
      final paymentDoc = _paymentsCol.doc(paymentId);
      final paymentSnap = await paymentDoc.get();
      if (!paymentSnap.exists || paymentSnap.data() == null) {
        throw const NotFoundException('Ödeme bulunamadı.');
      }
      final data = paymentSnap.data()!;
      if (data['userId'] != userId) throw const UnauthorizedException();

      await _firestore.runTransaction((transaction) async {
        transaction.update(paymentDoc, {
          'status': PaymentStatus.completed.value,
          'providerReference': purchaseToken,
          'updatedAt': FieldValue.serverTimestamp,
        });

        final outboxDoc = _outboxCol.doc(const Uuid().v4());
        transaction.set(outboxDoc, {
          'aggregateId': paymentId,
          'eventType': 'PaymentVerified',
          'provider': 'google_play',
          'status': 'pending',
          'retryCount': 0,
          'createdAt': FieldValue.serverTimestamp,
        });
      });

      if (data['productType'] == 'diamonds') {
        final diamonds = _resolveDiamondAmount(productId);
        await _diamondRepository.credit(
          userId: userId,
          amount: diamonds,
          type: DiamondTransactionType.inAppPurchase,
          description: 'Google Play Elmas Paketi ($productId)',
          referenceId: purchaseToken,
        );
      }

      return (await getPaymentById(paymentId))!;
    });
  }

  @override
  Future<PaymentOrder> verifyApple({
    required String paymentId,
    required String userId,
    required String transactionReceipt,
    required String productId,
  }) async {
    return _appleBreaker.run(() async {
      final paymentDoc = _paymentsCol.doc(paymentId);
      final paymentSnap = await paymentDoc.get();
      if (!paymentSnap.exists || paymentSnap.data() == null) {
        throw const NotFoundException('Ödeme bulunamadı.');
      }
      final data = paymentSnap.data()!;
      if (data['userId'] != userId) throw const UnauthorizedException();

      await _firestore.runTransaction((transaction) async {
        transaction.update(paymentDoc, {
          'status': PaymentStatus.completed.value,
          'providerReference': transactionReceipt.hashCode.toString(),
          'updatedAt': FieldValue.serverTimestamp,
        });

        final outboxDoc = _outboxCol.doc(const Uuid().v4());
        transaction.set(outboxDoc, {
          'aggregateId': paymentId,
          'eventType': 'PaymentVerified',
          'provider': 'apple_iap',
          'status': 'pending',
          'retryCount': 0,
          'createdAt': FieldValue.serverTimestamp,
        });
      });

      if (data['productType'] == 'diamonds') {
        final diamonds = _resolveDiamondAmount(productId);
        await _diamondRepository.credit(
          userId: userId,
          amount: diamonds,
          type: DiamondTransactionType.inAppPurchase,
          description: 'Apple IAP Elmas Paketi ($productId)',
          referenceId: transactionReceipt.hashCode.toString(),
        );
      }

      return (await getPaymentById(paymentId))!;
    });
  }

  int _resolveDiamondAmount(String productId) {
    return switch (productId) {
      'diamonds_50' => 50,
      'diamonds_120' => 120,
      'diamonds_300' => 300,
      'diamonds_1000' => 1000,
      _ => 50,
    };
  }

  PaymentOrder _parsePayment(String id, Map<String, Object?> data) {
    return PaymentOrder(
      id: id,
      userId: data['userId'] as String,
      provider: PaymentProvider.parse(data['provider']),
      amount: (data['amount'] as num).toDouble(),
      currency: data['currency'] as String,
      productId: data['productId'] as String,
      productType: data['productType'] as String,
      status: PaymentStatus.parse(data['status']),
      providerReference: data['providerReference'] as String?,
      createdAt: _toDateTime(data['createdAt']),
      updatedAt: _toDateTime(data['updatedAt']),
    );
  }

  PaymentSagaState _parseSaga(String id, Map<String, Object?> data) {
    return PaymentSagaState(
      sagaId: id,
      paymentId: data['paymentId'] as String,
      userId: data['userId'] as String,
      sagaType: data['sagaType'] as String,
      currentStep: data['currentStep'] as String,
      status: SagaStatus.parse(data['status']),
      retryCount: (data['retryCount'] as num).toInt(),
      lastError: data['lastError'] as String?,
      startedAt: _toDateTime(data['startedAt']),
      updatedAt: _toDateTime(data['updatedAt']),
      completedAt: data['completedAt'] != null ? _toDateTime(data['completedAt']) : null,
    );
  }

  DateTime _toDateTime(Object? value) {
    if (value is Timestamp) return value.toDate().toUtc();
    if (value is DateTime) return value.toUtc();
    return DateTime.now().toUtc();
  }
}
