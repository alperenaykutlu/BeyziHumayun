import 'package:google_cloud_firestore/google_cloud_firestore.dart';
import 'package:uuid/uuid.dart';

import '../../../core/errors/app_exception.dart';
import '../domain/repositories/reward_repository.dart';
import '../domain/reward_claim.dart';

final class FirestoreRewardRepository implements RewardRepository {
  const FirestoreRewardRepository(this._firestore);

  final Firestore _firestore;

  DocumentReference<Map<String, Object?>> _eggProgressDoc(String userId) =>
      _firestore.collection('users').doc(userId).collection('gameProgress').doc('eggProgress');

  CollectionReference<Map<String, Object?>> _claimsCol(String userId) =>
      _firestore.collection('users').doc(userId).collection('rewardClaims');

  @override
  Future<RewardEligibility> getEligibility(String userId) async {
    final progressSnap = await _eggProgressDoc(userId).get();
    final totalEggsBroken = (progressSnap.data()?['totalEggsBroken'] as num?)?.toInt() ?? 0;

    final claimsSnap = await _claimsCol(userId).get();
    var claimedAreaUnlocks = 0;
    var claimedFreeToys = 0;

    for (final doc in claimsSnap.docs) {
      final type = RewardType.parse(doc.data()['rewardType']);
      if (type == RewardType.toyAreaUnlock) {
        claimedAreaUnlocks++;
      } else if (type == RewardType.freeToy) {
        claimedFreeToys++;
      }
    }

    final earnedAreaUnlocks = totalEggsBroken ~/ 10;
    final earnedFreeToys = totalEggsBroken ~/ 100;

    return RewardEligibility(
      userId: userId,
      totalEggsBroken: totalEggsBroken,
      earnedAreaUnlocks: earnedAreaUnlocks,
      claimedAreaUnlocks: claimedAreaUnlocks,
      availableAreaUnlocks: (earnedAreaUnlocks - claimedAreaUnlocks).clamp(0, 9999),
      earnedFreeToys: earnedFreeToys,
      claimedFreeToys: claimedFreeToys,
      availableFreeToys: (earnedFreeToys - claimedFreeToys).clamp(0, 9999),
    );
  }

  @override
  Future<List<RewardClaim>> getClaims(String userId) async {
    final snapshot = await _claimsCol(userId)
        .orderBy('claimedAt', descending: true)
        .get();

    return snapshot.docs.map((doc) => _parseClaim(doc.id, doc.data())).toList();
  }

  @override
  Future<RewardClaim> claimReward({
    required String userId,
    required RewardType type,
    String? targetId,
  }) async {
    final progressDoc = _eggProgressDoc(userId);
    final claimsCol = _claimsCol(userId);

    return await _firestore.runTransaction<RewardClaim>((transaction) async {
      final progressSnap = await transaction.get(progressDoc);
      final totalEggs = (progressSnap.data()?['totalEggsBroken'] as num?)?.toInt() ?? 0;

      final claimsSnap = await claimsCol.where('rewardType', isEqualTo: type.value).get();
      final currentClaimCount = claimsSnap.docs.length;

      final earnedCount = type == RewardType.toyAreaUnlock
          ? totalEggs ~/ 10
          : totalEggs ~/ 100;

      if (currentClaimCount >= earnedCount) {
        throw const ConflictException('Kullanılabilir ödül hakkınız bulunmamaktadır.');
      }

      final claimId = const Uuid().v4();
      final milestone = (currentClaimCount + 1) * (type == RewardType.toyAreaUnlock ? 10 : 100);
      final now = DateTime.now().toUtc();

      final claimRef = claimsCol.doc(claimId);
      transaction.set(claimRef, {
        'id': claimId,
        'userId': userId,
        'rewardType': type.value,
        'milestone': milestone,
        'status': RewardClaimStatus.claimed.value,
        'claimedAt': FieldValue.serverTimestamp,
        if (targetId != null) 'targetId': targetId,
      });

      return RewardClaim(
        id: claimId,
        userId: userId,
        rewardType: type,
        milestone: milestone,
        status: RewardClaimStatus.claimed,
        claimedAt: now,
        targetId: targetId,
      );
    });
  }

  RewardClaim _parseClaim(String id, Map<String, Object?> data) {
    return RewardClaim(
      id: id,
      userId: data['userId'] as String,
      rewardType: RewardType.parse(data['rewardType']),
      milestone: (data['milestone'] as num).toInt(),
      status: RewardClaimStatus.parse(data['status']),
      claimedAt: _toDateTime(data['claimedAt']),
      targetId: data['targetId'] as String?,
    );
  }

  DateTime _toDateTime(Object? value) {
    if (value is Timestamp) return value.toDate().toUtc();
    if (value is DateTime) return value.toUtc();
    return DateTime.now().toUtc();
  }
}
