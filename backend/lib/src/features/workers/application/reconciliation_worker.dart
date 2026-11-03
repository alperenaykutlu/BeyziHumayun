import 'dart:async';

import 'package:google_cloud_firestore/google_cloud_firestore.dart';
import 'package:logger/logger.dart';

import '../../payments/application/saga_orchestrator.dart';

final class ReconciliationWorker {
  ReconciliationWorker({
    required Firestore firestore,
    required Logger logger,
    SagaOrchestrator? sagaOrchestrator,
    Duration interval = const Duration(minutes: 5),
    Duration timeoutThreshold = const Duration(minutes: 15),
  })  : _firestore = firestore,
        _logger = logger,
        _sagaOrchestrator = sagaOrchestrator,
        _interval = interval,
        _timeoutThreshold = timeoutThreshold;

  final Firestore _firestore;
  final Logger _logger;
  final SagaOrchestrator? _sagaOrchestrator;
  final Duration _interval;
  final Duration _timeoutThreshold;

  Timer? _timer;
  bool _isRunning = false;

  CollectionReference<Map<String, Object?>> get _paymentsCol =>
      _firestore.collection('payments');

  CollectionReference<Map<String, Object?>> get _sagasCol =>
      _firestore.collection('paymentSagas');

  void start() {
    _logger.i('ReconciliationWorker başlatıldı (Interval: ${_interval.inMinutes}m)');
    _timer = Timer.periodic(_interval, (_) => reconcilePendingPayments());
  }

  void stop() {
    _timer?.cancel();
    _timer = null;
    _logger.i('ReconciliationWorker durduruldu.');
  }

  Future<int> reconcilePendingPayments() async {
    if (_isRunning) return 0;
    _isRunning = true;

    var reconciledCount = 0;
    try {
      final cutoff = DateTime.now().toUtc().subtract(_timeoutThreshold);
      final snapshot = await _paymentsCol
          .where('status', isEqualTo: 'pending')
          .limit(50)
          .get();

      for (final doc in snapshot.docs) {
        final data = doc.data();
        final createdAt = _toDateTime(data['createdAt']);

        // Eşik süreden daha eski olan ödemeler zaman aşımına uğramıştır
        if (createdAt.isBefore(cutoff)) {
          final paymentId = doc.id;
          _logger.w('Zaman aşımına uğrayan ödeme bulundu: $paymentId');

          // İlişkili Saga kaydını bul
          final sagas = await _sagasCol
              .where('paymentId', isEqualTo: paymentId)
              .limit(1)
              .get();

          if (sagas.docs.isNotEmpty && _sagaOrchestrator != null) {
            final sagaDoc = sagas.docs.first;
            // Saga Compensation motoru ile ters işlemleri güvenle yürüt
            await _sagaOrchestrator.compensateSaga(
              sagaDoc.id,
              reason: 'Reconciliation timeout (${_timeoutThreshold.inMinutes}m)',
            );
          } else {
            // Standart iptal
            await doc.reference.update({
              'status': 'failed',
              'failureReason': 'Provider timeout - reconciliation cancelled',
              'updatedAt': FieldValue.serverTimestamp,
            });
          }

          reconciledCount++;
        }
      }
    } catch (e, st) {
      _logger.e('ReconciliationWorker çalışma hatası', error: e, stackTrace: st);
    } finally {
      _isRunning = false;
    }

    return reconciledCount;
  }

  DateTime _toDateTime(Object? value) {
    if (value is Timestamp) return value.toDate().toUtc();
    if (value is DateTime) return value.toUtc();
    return DateTime.now().toUtc();
  }
}
