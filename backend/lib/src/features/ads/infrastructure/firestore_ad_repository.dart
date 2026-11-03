import 'package:google_cloud_firestore/google_cloud_firestore.dart';

import '../../../core/errors/app_exception.dart';
import '../../diamonds/domain/diamond_wallet.dart';
import '../../diamonds/domain/repositories/diamond_repository.dart';
import '../domain/ad_config.dart';
import '../domain/repositories/ad_repository.dart';

final class FirestoreAdRepository implements AdRepository {
  const FirestoreAdRepository(this._firestore, this._diamondRepository);

  final Firestore _firestore;
  final DiamondRepository _diamondRepository;

  DocumentReference<Map<String, Object?>> _userDoc(String userId) =>
      _firestore.collection('users').doc(userId);

  DocumentReference<Map<String, Object?>> _dailyAdDoc(String userId, String dateKey) =>
      _firestore.collection('users').doc(userId).collection('adViews').doc(dateKey);

  @override
  Future<AdConfig> getAdConfig(String userId) async {
    final userSnap = await _userDoc(userId).get();
    final isPremium = userSnap.data()?['isPremium'] == true;

    final dateKey = _todayKey();
    final dailySnap = await _dailyAdDoc(userId, dateKey).get();
    final watchedCount = (dailySnap.data()?['rewardedCount'] as num?)?.toInt() ?? 0;
    const maxDaily = 10;
    final remaining = (maxDaily - watchedCount).clamp(0, maxDaily);

    return AdConfig(
      bannerEnabled: !isPremium,
      interstitialEnabled: !isPremium,
      rewardedEnabled: remaining > 0,
      interstitialCooldownSeconds: 60,
      remainingDailyRewardedAds: remaining,
      rewardDiamondAmount: 5,
    );
  }

  @override
  Future<bool> verifyAndReward({
    required String userId,
    required String adNetworkTransactionId,
    required int rewardAmount,
  }) async {
    final dateKey = _todayKey();
    final dailyRef = _dailyAdDoc(userId, dateKey);

    return await _firestore.runTransaction<bool>((transaction) async {
      final snap = await transaction.get(dailyRef);
      final watchedCount = (snap.data()?['rewardedCount'] as num?)?.toInt() ?? 0;

      if (watchedCount >= 10) {
        throw const ConflictException('Günlük ödüllü reklam izleme sınırına ulaştınız.');
      }

      transaction.set(
        dailyRef,
        {
          'rewardedCount': watchedCount + 1,
          'lastViewedAt': FieldValue.serverTimestamp,
        },
        SetOptions(merge: true),
      );

      // 5 Elmas ödülünü atomik olarak diamond repository'ye ekle
      await _diamondRepository.credit(
        userId: userId,
        amount: rewardAmount > 0 ? rewardAmount : 5,
        type: DiamondTransactionType.rewardAd,
        description: 'Ödüllü reklam izleme hediyesi',
        referenceId: adNetworkTransactionId,
      );

      return true;
    });
  }

  String _todayKey() {
    final now = DateTime.now().toUtc();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }
}
