import 'package:google_cloud_firestore/google_cloud_firestore.dart';

import '../../diamonds/application/diamond_service.dart';
import '../../eggs/application/egg_service.dart';
import '../domain/sync_event.dart';

final class SyncService {
  const SyncService({
    required Firestore firestore,
    required EggService eggService,
    required DiamondService diamondService,
  })  : _firestore = firestore,
        _eggService = eggService,
        _diamondService = diamondService;

  final Firestore _firestore;
  final EggService _eggService;
  final DiamondService _diamondService;

  CollectionReference<Map<String, Object?>> _syncInbox(String userId) =>
      _firestore.collection('users').doc(userId).collection('syncInbox');

  Future<SyncResult> processEvents({
    required String userId,
    required List<ClientSyncEvent> events,
  }) async {
    final processed = <String>[];
    final skipped = <String>[];

    final inbox = _syncInbox(userId);

    for (final event in events) {
      if (event.eventId.isEmpty) continue;

      final existingDoc = await inbox.doc(event.eventId).get();
      if (existingDoc.exists) {
        skipped.add(event.eventId);
        continue;
      }

      try {
        if (event.eventType == 'egg_tap_batch') {
          final eggId = event.payload['eggId'] as String?;
          final taps = (event.payload['taps'] as num?)?.toInt() ?? 1;
          if (eggId != null && eggId.isNotEmpty) {
            await _eggService.tap(userId, eggId, taps: taps.clamp(1, 100));
          }
        }

        // Inbox'a işle
        await inbox.doc(event.eventId).set({
          'eventId': event.eventId,
          'eventType': event.eventType,
          'receivedAt': FieldValue.serverTimestamp,
        });

        processed.add(event.eventId);
      } catch (_) {
        skipped.add(event.eventId);
      }
    }

    final latestEgg = await _eggService.getActiveEgg(userId);
    final latestWallet = await _diamondService.getBalance(userId);

    return SyncResult(
      processedEventIds: processed,
      skippedEventIds: skipped,
      latestEggProgress: latestEgg.toJson(),
      latestWalletBalance: latestWallet.balance,
      serverTime: DateTime.now().toUtc(),
    );
  }
}
