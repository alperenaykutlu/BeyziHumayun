import 'dart:async';

import 'package:google_cloud_firestore/google_cloud_firestore.dart';
import 'package:logger/logger.dart';

import '../../notifications/application/notification_service.dart';
import '../domain/outbox_event.dart';

final class OutboxWorker {
  OutboxWorker({
    required Firestore firestore,
    required NotificationService notificationService,
    required Logger logger,
    Duration pollInterval = const Duration(seconds: 10),
  })  : _firestore = firestore,
        _notificationService = notificationService,
        _logger = logger,
        _pollInterval = pollInterval;

  final Firestore _firestore;
  final NotificationService _notificationService;
  final Logger _logger;
  final Duration _pollInterval;

  Timer? _timer;
  bool _isProcessing = false;

  CollectionReference<Map<String, Object?>> get _outboxCol =>
      _firestore.collection('outbox');

  void start() {
    _logger.i('OutboxWorker başlatıldı (Interval: ${_pollInterval.inSeconds}s)');
    _timer = Timer.periodic(_pollInterval, (_) => processPendingEvents());
  }

  void stop() {
    _timer?.cancel();
    _timer = null;
    _logger.i('OutboxWorker durduruldu.');
  }

  Future<int> processPendingEvents() async {
    if (_isProcessing) return 0;
    _isProcessing = true;

    var processedCount = 0;
    try {
      final snapshot = await _outboxCol
          .where('status', isEqualTo: 'pending')
          .limit(20)
          .get();

      for (final doc in snapshot.docs) {
        final data = doc.data();
        final event = _parseEvent(doc.id, data);

        try {
          // Lease al
          await doc.reference.update({
            'status': 'processing',
            'leasedAt': FieldValue.serverTimestamp,
          });

          // Event dispatch mantığı
          await _dispatchEvent(event);

          // Tamamlandı
          await doc.reference.update({
            'status': 'completed',
            'processedAt': FieldValue.serverTimestamp,
          });
          processedCount++;
        } catch (e) {
          final retryCount = event.retryCount + 1;
          final isDead = retryCount >= 5;

          await doc.reference.update({
            'status': isDead ? 'failed' : 'pending',
            'retryCount': retryCount,
            'lastError': e.toString(),
            'updatedAt': FieldValue.serverTimestamp,
          });

          _logger.w('Outbox event işlenirken hata: ${event.id}', error: e);
        }
      }
    } catch (e, st) {
      _logger.e('OutboxWorker batch işleme hatası', error: e, stackTrace: st);
    } finally {
      _isProcessing = false;
    }

    return processedCount;
  }

  Future<void> _dispatchEvent(OutboxEvent event) async {
    switch (event.eventType) {
      case 'PaymentVerified':
        final userId = event.payload['userId'] as String?;
        if (userId != null) {
          await _notificationService.pushNotification(
            userId: userId,
            title: 'Ödeme Onaylandı',
            body: 'Satın alımınız başarıyla onaylandı ve hesabınıza tanımlandı.',
            type: 'order_status',
            metadata: event.payload,
          );
        }
        break;

      case 'AccountDeletionRequested':
        _logger.i('Hesap silme işlemi Outbox tarafından işlendi: ${event.aggregateId}');
        break;

      default:
        _logger.d('Bilinmeyen outbox event: ${event.eventType}');
        break;
    }
  }

  OutboxEvent _parseEvent(String id, Map<String, Object?> data) {
    return OutboxEvent(
      id: id,
      aggregateId: (data['aggregateId'] as String?) ?? '',
      eventType: (data['eventType'] as String?) ?? 'Unknown',
      payload: (data['payload'] as Map<String, Object?>?) ?? const {},
      status: (data['status'] as String?) ?? 'pending',
      retryCount: (data['retryCount'] as num?)?.toInt() ?? 0,
      createdAt: _toDateTime(data['createdAt']),
      processedAt: data['processedAt'] != null ? _toDateTime(data['processedAt']) : null,
      lastError: data['lastError'] as String?,
    );
  }

  DateTime _toDateTime(Object? value) {
    if (value is Timestamp) return value.toDate().toUtc();
    if (value is DateTime) return value.toUtc();
    return DateTime.now().toUtc();
  }
}
