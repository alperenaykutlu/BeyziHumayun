final class ClientSyncEvent {
  const ClientSyncEvent({
    required this.eventId,
    required this.eventType, // 'egg_tap_batch', 'puzzle_completed'
    required this.payload,
    required this.clientTimestamp,
  });

  final String eventId;
  final String eventType;
  final Map<String, Object?> payload;
  final DateTime clientTimestamp;

  factory ClientSyncEvent.fromJson(Map<String, Object?> json) {
    return ClientSyncEvent(
      eventId: json['eventId'] as String? ?? '',
      eventType: json['eventType'] as String? ?? '',
      payload: (json['payload'] as Map<String, Object?>?) ?? const {},
      clientTimestamp: DateTime.tryParse(json['clientTimestamp'] as String? ?? '') ??
          DateTime.now().toUtc(),
    );
  }
}

final class SyncResult {
  const SyncResult({
    required this.processedEventIds,
    required this.skippedEventIds,
    required this.latestEggProgress,
    required this.latestWalletBalance,
    required this.serverTime,
  });

  final List<String> processedEventIds;
  final List<String> skippedEventIds;
  final Map<String, Object?> latestEggProgress;
  final int latestWalletBalance;
  final DateTime serverTime;

  Map<String, Object?> toJson() => {
        'processedEventIds': processedEventIds,
        'skippedEventIds': skippedEventIds,
        'latestEggProgress': latestEggProgress,
        'latestWalletBalance': latestWalletBalance,
        'serverTime': serverTime.toIso8601String(),
      };
}
