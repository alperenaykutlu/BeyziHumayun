import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import '../../config/app_config.dart';
import '../../core/http/json_response.dart';
import '../../core/security/authenticated_user.dart';
import '../../features/ads/application/ad_service.dart';
import '../../features/diamonds/application/diamond_service.dart';
import '../../features/eggs/application/egg_service.dart';
import '../../features/eggs/application/get_egg_catalog.dart';
import '../../features/notifications/application/notification_service.dart';
import '../../features/orders/application/order_service.dart';
import '../../features/payments/application/payment_service.dart';
import '../../features/players/application/player_dashboard_service.dart';
import '../../features/players/application/player_profile_service.dart';
import '../../features/players/application/player_settings_service.dart';
import '../../features/privacy/application/privacy_service.dart';
import '../../features/puzzles/application/puzzle_service.dart';
import '../../features/rewards/application/reward_service.dart';
import '../../features/subscriptions/application/subscription_service.dart';
import '../../features/sync/application/sync_service.dart';
import '../../features/toys/application/toy_service.dart';
import '../../infrastructure/firestore/firestore_health_check.dart';
import '../../infrastructure/redis/redis_store.dart';
import '../middleware/request_middleware.dart';
import 'ad_routes.dart';
import 'diamond_routes.dart';
import 'egg_routes.dart';
import 'notification_routes.dart';
import 'order_routes.dart';
import 'payment_routes.dart';
import 'player_routes.dart';
import 'privacy_routes.dart';
import 'puzzle_routes.dart';
import 'reward_routes.dart';
import 'subscription_routes.dart';
import 'sync_routes.dart';
import 'toy_routes.dart';

Handler createApiHandler({
  required AppConfig config,
  required FirestoreHealthCheck firestoreHealthCheck,
  required RedisStore? redisStore,
  required RequestRateLimiter rateLimiter,
  required Middleware authentication,
  required PlayerProfileService playerProfileService,
  required PlayerSettingsService playerSettingsService,
  required PlayerDashboardService playerDashboardService,
  required PrivacyService privacyService,
  required GetEggCatalog getEggCatalog,
  required EggService eggService,
  required PuzzleService puzzleService,
  required DiamondService diamondService,
  required RewardService rewardService,
  required ToyService toyService,
  required OrderService orderService,
  required PaymentService paymentService,
  required SubscriptionService subscriptionService,
  required AdService adService,
  required NotificationService notificationService,
  required SyncService syncService,
}) {
  final router = Router();

  router.get('/healthz', (Request _) => jsonResponse({'status': 'ok'}));

  router.get('/readyz', (Request _) async {
    final dependencyStatus = <String, String>{};
    var ready = true;

    try {
      await firestoreHealthCheck.check();
      dependencyStatus['firestore'] = 'ok';
    } catch (_) {
      dependencyStatus['firestore'] = 'unavailable';
      ready = false;
    }

    if (redisStore == null) {
      dependencyStatus['redis'] = 'development-fallback';
      if (config.isProduction) ready = false;
    } else {
      try {
        await redisStore.ping();
        dependencyStatus['redis'] = 'ok';
      } catch (_) {
        dependencyStatus['redis'] = 'unavailable';
        ready = false;
      }
    }

    return jsonResponse(
      {
        'status': ready ? 'ready' : 'not-ready',
        'dependencies': dependencyStatus,
      },
      statusCode: ready ? 200 : 503,
    );
  });

  // PayTR webhook
  router.mount('/v1', createPayTrCallbackRoute(paymentService));

  final authenticatedRoutes = Router();

  authenticatedRoutes.get('/auth/me', (Request request) {
    final user = request.context[authenticatedUserContextKey] as AuthenticatedUser;
    return jsonResponse({
      'uid': user.uid,
      'emailVerified': user.claims['email_verified'] == true,
    });
  });

  authenticatedRoutes.post('/auth/logout', (Request _) => Response(204));

  authenticatedRoutes.mount(
    '/players',
    createPlayerRoutes(playerProfileService, playerSettingsService, playerDashboardService),
  );

  authenticatedRoutes.mount(
    '/privacy',
    createPrivacyRoutes(privacyService),
  );

  authenticatedRoutes.mount(
    '/eggs',
    createEggRoutes(
      getEggCatalog: getEggCatalog,
      eggService: eggService,
    ),
  );

  authenticatedRoutes.get('/collections', (Request request) async {
    final user = request.context[authenticatedUserContextKey] as AuthenticatedUser;
    final collections = await eggService.getCollections(user.uid);
    return jsonResponse({
      'collections': collections.map((c) => c.toJson()).toList(),
    });
  });

  authenticatedRoutes.mount(
    '/puzzles',
    createPuzzleRoutes(
      puzzleService: puzzleService,
      playerProfileService: playerProfileService,
    ),
  );

  authenticatedRoutes.mount(
    '/diamonds',
    createDiamondRoutes(diamondService),
  );

  authenticatedRoutes.mount(
    '/rewards',
    createRewardRoutes(rewardService),
  );

  authenticatedRoutes.mount(
    '/toys',
    createToyRoutes(toyService),
  );

  authenticatedRoutes.mount(
    '/orders',
    createOrderRoutes(orderService),
  );

  authenticatedRoutes.mount(
    '/payments',
    createPaymentRoutes(paymentService),
  );

  authenticatedRoutes.mount(
    '/subscriptions',
    createSubscriptionRoutes(subscriptionService),
  );

  authenticatedRoutes.mount(
    '/ads',
    createAdRoutes(adService),
  );

  authenticatedRoutes.mount(
    '/notifications',
    createNotificationRoutes(notificationService),
  );

  authenticatedRoutes.mount(
    '/sync',
    createSyncRoutes(syncService),
  );

  final protectedApi = Pipeline()
      .addMiddleware(
        rateLimitMiddleware(
          limiter: rateLimiter,
          environment: config.environment,
        ),
      )
      .addMiddleware(authentication)
      .addHandler(authenticatedRoutes.call);

  router.mount('/v1', protectedApi);

  return router.call;
}
