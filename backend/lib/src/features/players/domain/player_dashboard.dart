import '../../diamonds/domain/diamond_wallet.dart';
import '../../eggs/domain/egg_progress.dart';
import '../../rewards/domain/reward_claim.dart';
import 'player_profile.dart';

final class PlayerDashboard {
  const PlayerDashboard({
    required this.profile,
    required this.wallet,
    required this.eggProgress,
    required this.rewardEligibility,
    required this.unreadNotificationCount,
    required this.activeOrderCount,
  });

  final PlayerProfile profile;
  final DiamondWallet wallet;
  final EggProgress eggProgress;
  final RewardEligibility rewardEligibility;
  final int unreadNotificationCount;
  final int activeOrderCount;

  Map<String, Object?> toJson() => {
        'profile': profile.toJson(),
        'wallet': wallet.toJson(),
        'eggProgress': eggProgress.toJson(),
        'rewardEligibility': rewardEligibility.toJson(),
        'unreadNotificationCount': unreadNotificationCount,
        'activeOrderCount': activeOrderCount,
      };
}
