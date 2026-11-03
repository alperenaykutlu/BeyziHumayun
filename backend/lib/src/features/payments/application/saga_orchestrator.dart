import 'package:google_cloud_firestore/google_cloud_firestore.dart';
import 'package:logger/logger.dart';
import 'package:uuid/uuid.dart';

import '../../diamonds/domain/diamond_wallet.dart';
import '../../diamonds/domain/repositories/diamond_repository.dart';
import '../domain/payment.dart';

final class SagaOrchestrator {
  const SagaOrchestrator({
    required Firestore firestore,
    required DiamondRepository diamondRepository,
    required Logger logger,
  })  : _firestore = firestore,
        _diamondRepository = diamondRepository,
        _logger = logger;

  final Firestore _firestore;
  final DiamondRepository _diamondRepository;
  final Logger _logger;

  CollectionReference<Map<String, Object?>> get _sagasCol =>
      _firestore.collection('paymentSagas');

  CollectionReference<Map<String, Object?>> get _paymentsCol =>
      _firestore.collection('payments');

  CollectionReference<Map<String, Object?>> get _refundsCol =>
      _firestore.collection('paymentRefunds');

  CollectionReference<Map<String, Object?>> get _inventoryCol =>
      _firestore.collection('inventory');

  CollectionReference<Map<String, Object?>> get _outboxCol =>
      _firestore.collection('outbox');

  Future<bool> compensateSaga(String sagaId, {String? reason}) async {
    _logger.w('Saga Compensation başlatılıyor: $sagaId (Neden: $reason)');

    final sagaDoc = _sagasCol.doc(sagaId);
    final sagaSnap = await sagaDoc.get();
    if (!sagaSnap.exists || sagaSnap.data() == null) {
      _logger.e('Saga bulunamadı: $sagaId');
      return false;
    }

    final sagaData = sagaSnap.data()!;
    final paymentId = sagaData['paymentId'] as String;
    final userId = sagaData['userId'] as String;

    await sagaDoc.update({
      'status': SagaStatus.compensating.value,
      'compensationStatus': 'in_progress',
      'compensationReason': reason ?? 'Adım hatası nedeniyle telafi tetiklendi',
      'updatedAt': FieldValue.serverTimestamp,
    });

    final paymentDoc = _paymentsCol.doc(paymentId);
    final paymentSnap = await paymentDoc.get();

    await _firestore.runTransaction((transaction) async {
      // 1. Ödeme durumunu 'refunded' veya 'failed' yap
      if (paymentSnap.exists && paymentSnap.data() != null) {
        final paymentData = paymentSnap.data()!;
        final amount = (paymentData['amount'] as num).toDouble();
        final productType = paymentData['productType'] as String;
        final productId = paymentData['productId'] as String;

        transaction.update(paymentDoc, {
          'status': PaymentStatus.refunded.value,
          'updatedAt': FieldValue.serverTimestamp,
        });

        // 2. Refund kaydı oluştur (Finansal geçmiş silinmez, ters kayıt eklenir)
        final refundId = const Uuid().v4();
        transaction.set(_refundsCol.doc(refundId), {
          'refundId': refundId,
          'paymentId': paymentId,
          'sagaId': sagaId,
          'userId': userId,
          'amount': amount,
          'reason': reason ?? 'Saga compensation',
          'status': 'completed',
          'createdAt': FieldValue.serverTimestamp,
        });

        // 3. Ters elmas ledger kaydı (Eğer elmas verilmişse geri düşülür)
        if (productType == 'diamonds') {
          final diamondAmount = _resolveDiamondAmount(productId);
          await _diamondRepository.debit(
            userId: userId,
            amount: diamondAmount,
            type: DiamondTransactionType.manualAdjustment,
            description: 'İptal edilen işlem iadesi ($paymentId)',
            referenceId: 'reversal_$paymentId',
          );
        }
      }

      // 4. Saga'yı tamamlanmış telafi ile kapat
      transaction.update(sagaDoc, {
        'status': SagaStatus.failed.value,
        'compensationStatus': 'completed',
        'currentStep': 'compensated',
        'completedAt': FieldValue.serverTimestamp,
        'updatedAt': FieldValue.serverTimestamp,
      });

      // 5. Outbox Event
      transaction.set(_outboxCol.doc(const Uuid().v4()), {
        'aggregateId': sagaId,
        'eventType': 'SagaCompensated',
        'payload': {
          'sagaId': sagaId,
          'paymentId': paymentId,
          'userId': userId,
          'reason': reason,
        },
        'status': 'pending',
        'retryCount': 0,
        'createdAt': FieldValue.serverTimestamp,
      });
    });

    _logger.i('Saga Compensation başarıyla tamamlandı: $sagaId');
    return true;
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
}
