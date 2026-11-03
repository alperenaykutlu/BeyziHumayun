import '../../diamonds/application/diamond_service.dart';
import '../../eggs/application/egg_service.dart';
import '../../notifications/application/notification_service.dart';
import '../../orders/application/order_service.dart';
import '../../rewards/application/reward_service.dart';
import '../domain/player_dashboard.dart';
import 'player_profile_service.dart';

final class PlayerDashboardService {
  const PlayerDashboardService({
    required this.playerProfileService,
    required this.diamondService,
    required this.eggService,
    required this.rewardService,
    required this.notificationService,
    required this.orderService,
  });

  final PlayerProfileService playerProfileService;
  final DiamondService diamondService;
  final EggService eggService;
  final RewardService rewardService;
  final NotificationService notificationService;
  final OrderService orderService;

  Future<PlayerDashboard> getDashboard(String uid) async {
    final profileFuture = playerProfileService.getMyProfile(uid);
    final walletFuture = diamondService.getBalance(uid);
    final eggProgressFuture = eggService.getActiveEgg(uid);
    final rewardFuture = rewardService.validate(uid);
    final notifsFuture = notificationService.getMyNotifications(uid, limit: 10);
    final ordersFuture = orderService.getUserOrders(uid);

    final results = await Future.wait([
      profileFuture,
      walletFuture,
      eggProgressFuture,
      rewardFuture,
      notifsFuture,
      ordersFuture,
    ]);

    final profile = results[0] as dynamic;
    final wallet = results[1] as dynamic;
    final eggProgress = results[2] as dynamic;
    final rewardEligibility = results[3] as dynamic;
    final notifs = (results[4] as List<dynamic>);
    final orders = (results[5] as List<dynamic>);

    final unreadNotifs = notifs.where((n) => n.read == false).length;
    final activeOrders = orders
        .where((o) => o.status.value != 'delivered' && o.status.value != 'cancelled')
        .length;

    return PlayerDashboard(
      profile: profile,
      wallet: wallet,
      eggProgress: eggProgress,
      rewardEligibility: rewardEligibility,
      unreadNotificationCount: unreadNotifs,
      activeOrderCount: activeOrders,
    );
  }
}
