import 'package:test/test.dart';
import 'package:pinyata_backend/src/features/sync/domain/sync_event.dart';

void main() {
  group('Sync Domain Tests', () {
    test('ClientSyncEvent json parsing', () {
      final json = {
        'eventId': 'evt_123',
        'eventType': 'egg_tap_batch',
        'payload': {'eggId': 'egg_1', 'taps': 10},
        'clientTimestamp': '2026-10-30T20:00:00.000Z',
      };

      final event = ClientSyncEvent.fromJson(json);
      expect(event.eventId, equals('evt_123'));
      expect(event.eventType, equals('egg_tap_batch'));
      expect(event.payload['taps'], equals(10));
    });

    test('SyncResult serialization', () {
      final now = DateTime.now().toUtc();
      final result = SyncResult(
        processedEventIds: ['evt_1', 'evt_2'],
        skippedEventIds: ['evt_dup'],
        latestEggProgress: {'currentEggId': 'egg_1', 'tapCount': 25},
        latestWalletBalance: 35,
        serverTime: now,
      );

      final json = result.toJson();
      expect((json['processedEventIds'] as List).length, equals(2));
      expect((json['skippedEventIds'] as List).length, equals(1));
      expect(json['latestWalletBalance'], equals(35));
    });
  });
}
