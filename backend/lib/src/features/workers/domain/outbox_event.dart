final class OutboxEvent {
  const OutboxEvent({
    required this.id,
    required this.aggregateId,
    required this.eventType,
    required this.payload,
    required this.status,
    required this.retryCount,
    required this.createdAt,
    this.processedAt,
    this.lastError,
  });

  final String id;
  final String aggregateId;
  final String eventType;
  final Map<String, Object?> payload;
  final String status; // 'pending', 'processing', 'completed', 'failed'
  final int retryCount;
  final DateTime createdAt;
  final DateTime? processedAt;
  final String? lastError;

  Map<String, Object?> toJson() => {
        'id': id,
        'aggregateId': aggregateId,
        'eventType': eventType,
        'payload': payload,
        'status': status,
        'retryCount': retryCount,
        'createdAt': createdAt.toIso8601String(),
        if (processedAt != null) 'processedAt': processedAt?.toIso8601String(),
        if (lastError != null) 'lastError': lastError,
      };
}
