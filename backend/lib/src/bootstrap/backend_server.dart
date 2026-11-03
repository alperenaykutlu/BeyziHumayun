import 'dart:io';

import 'package:logger/logger.dart';
import 'package:sentry/sentry.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf_io/shelf_io.dart' as shelf_io;
import 'package:shelf_cors_headers/shelf_cors_headers.dart';

import '../config/app_config.dart';
import '../features/ads/application/ad_service.dart';
import '../features/ads/infrastructure/firestore_ad_repository.dart';
import '../features/diamonds/application/diamond_service.dart';
import '../features/diamonds/infrastructure/firestore_diamond_repository.dart';
import '../features/eggs/application/egg_service.dart';
import '../features/eggs/application/get_egg_catalog.dart';
import '../features/eggs/infrastructure/firestore_egg_configuration_repository.dart';
import '../features/eggs/infrastructure/firestore_egg_progress_repository.dart';
import '../features/identity/infrastructure/firebase_token_verifier.dart';
import '../features/notifications/application/notification_service.dart';
import '../features/notifications/infrastructure/firestore_notification_repository.dart';
import '../features/orders/application/order_service.dart';
import '../features/orders/infrastructure/firestore_order_repository.dart';
import '../features/payments/application/payment_service.dart';
import '../features/payments/infrastructure/firestore_payment_repository.dart';
import '../features/payments/infrastructure/paytr_security.dart';
import '../features/players/application/player_dashboard_service.dart';
import '../features/players/application/player_profile_service.dart';
import '../features/players/application/player_settings_service.dart';
import '../features/players/infrastructure/firestore_player_profile_repository.dart';
import '../features/players/infrastructure/firestore_player_settings_repository.dart';
import '../features/privacy/application/privacy_service.dart';
import '../features/privacy/infrastructure/firestore_privacy_acknowledgement_repository.dart';
import '../features/puzzles/application/puzzle_service.dart';
import '../features/puzzles/infrastructure/firestore_puzzle_repository.dart';
import '../features/rewards/application/reward_service.dart';
import '../features/rewards/infrastructure/firestore_reward_repository.dart';
import '../features/subscriptions/application/subscription_service.dart';
import '../features/subscriptions/infrastructure/firestore_subscription_repository.dart';
import '../features/sync/application/sync_service.dart';
import '../features/toys/application/toy_service.dart';
import '../features/toys/infrastructure/firestore_toy_repository.dart';
import '../features/workers/application/outbox_worker.dart';
import '../features/workers/application/reconciliation_worker.dart';
import '../infrastructure/firebase/firebase_services.dart';
import '../infrastructure/firestore/firestore_health_check.dart';
import '../infrastructure/redis/redis_store.dart';
import '../presentation/middleware/request_middleware.dart';
import '../presentation/routes/api_routes.dart';

final class BackendServer {
  const BackendServer({required AppConfig config, required Logger logger})
      : _config = config,
        _logger = logger;

  final AppConfig _config;
  final Logger _logger;

  Future<HttpServer> start() async {
    final firebase = FirebaseServices.initialize(
      projectId: _config.firebaseProjectId,
    );
    final redisStore = await _connectRedis();
    final tokenVerifier = FirebaseTokenVerifier(
      auth: firebase.auth,
      appCheck: firebase.appCheck,
      requireAppCheck: _config.requireAppCheck,
    );

    final rateLimiter = redisStore == null
        ? InMemoryRequestRateLimiter(
            maximumRequests: _config.rateLimitRequests,
            window: Duration(seconds: _config.rateLimitWindowSeconds),
          )
        : RedisRequestRateLimiter(
            store: redisStore,
            maximumRequests: _config.rateLimitRequests,
            windowSeconds: _config.rateLimitWindowSeconds,
          );

    final profileRepository = FirestorePlayerProfileRepository(firebase.firestore);
    final settingsRepository = FirestorePlayerSettingsRepository(firebase.firestore);
    final eggProgressRepository = FirestoreEggProgressRepository(firebase.firestore);
    final puzzleRepository = FirestorePuzzleRepository(firebase.firestore);
    final diamondRepository = FirestoreDiamondRepository(firebase.firestore);
    final rewardRepository = FirestoreRewardRepository(firebase.firestore);
    final toyRepository = FirestoreToyRepository(firebase.firestore);
    final orderRepository = FirestoreOrderRepository(firebase.firestore);
    final paymentRepository = FirestorePaymentRepository(
      firebase.firestore,
      diamondRepository,
      payTrSecurity: PayTrSecurity(
        merchantId: _config.payTrMerchantId,
        merchantKey: _config.payTrMerchantKey,
        merchantSalt: _config.payTrMerchantSalt,
      ),
    );
    final subscriptionRepository = FirestoreSubscriptionRepository(firebase.firestore);
    final adRepository = FirestoreAdRepository(firebase.firestore, diamondRepository);
    final notificationRepository = FirestoreNotificationRepository(firebase.firestore);
    final privacyRepository = FirestorePrivacyAcknowledgementRepository(firebase.firestore);

    final playerProfileService = PlayerProfileService(profileRepository);
    final playerSettingsService = PlayerSettingsService(
      profiles: profileRepository,
      settings: settingsRepository,
    );
    final eggService = EggService(eggProgressRepository);
    final puzzleService = PuzzleService(puzzleRepository);
    final diamondService = DiamondService(diamondRepository);
    final rewardService = RewardService(rewardRepository);
    final toyService = ToyService(toyRepository);
    final orderService = OrderService(orderRepository);
    final paymentService = PaymentService(paymentRepository);
    final subscriptionService = SubscriptionService(subscriptionRepository);
    final adService = AdService(adRepository);
    final notificationService = NotificationService(notificationRepository);
    final privacyService = PrivacyService(privacyRepository);
    final syncService = SyncService(
      firestore: firebase.firestore,
      eggService: eggService,
      diamondService: diamondService,
    );

    final playerDashboardService = PlayerDashboardService(
      playerProfileService: playerProfileService,
      diamondService: diamondService,
      eggService: eggService,
      rewardService: rewardService,
      notificationService: notificationService,
      orderService: orderService,
    );

    // Arka plan worker'ları başlat
    OutboxWorker(
      firestore: firebase.firestore,
      notificationService: notificationService,
      logger: _logger,
    ).start();

    ReconciliationWorker(
      firestore: firebase.firestore,
      logger: _logger,
    ).start();

    final router = createApiHandler(
      config: _config,
      firestoreHealthCheck: FirestoreHealthCheck(firebase.firestore),
      redisStore: redisStore,
      rateLimiter: rateLimiter,
      authentication: authenticationMiddleware(tokenVerifier),
      playerProfileService: playerProfileService,
      playerSettingsService: playerSettingsService,
      playerDashboardService: playerDashboardService,
      privacyService: privacyService,
      getEggCatalog: GetEggCatalog(
        FirestoreEggConfigurationRepository(firebase.firestore),
      ),
      eggService: eggService,
      puzzleService: puzzleService,
      diamondService: diamondService,
      rewardService: rewardService,
      toyService: toyService,
      orderService: orderService,
      paymentService: paymentService,
      subscriptionService: subscriptionService,
      adService: adService,
      notificationService: notificationService,
      syncService: syncService,
    );

    final cors = _config.allowedOrigins.isEmpty
        ? corsHeaders(originChecker: (_) => false)
        : corsHeaders(
            originChecker: originOneOf(_config.allowedOrigins.toList()));
    final handler = correlationIdMiddleware()(
      requestLoggingMiddleware(_logger)(
        errorHandlingMiddleware(_logger)(cors(router)),
      ),
    );

    final server = await shelf_io.serve(
      handler,
      InternetAddress.anyIPv4,
      _config.port,
      shared: true,
    );
    _logger.i(
      'Pinyata API listening on ${server.address.address}:${server.port} '
      '(${_config.environment.name})',
    );

    server.autoCompress = true;
    return server;
  }

  Future<RedisStore?> _connectRedis() async {
    if (!_config.redisEnabled) {
      if (_config.isProduction) {
        throw StateError('Production ortamında Redis yapılandırılmalıdır.');
      }
      _logger.w('Redis yapılandırılmadı; development rate limiter kullanılacak.');
      return null;
    }

    try {
      return await RedisStore.connect(_config);
    } catch (error, stackTrace) {
      if (_config.isProduction) rethrow;
      _logger.w(
        'Redis bağlantısı kurulamadı; development rate limiter kullanılacak.',
        error: error,
        stackTrace: stackTrace,
      );
      return null;
    }
  }
}

Future<void> initializeSentry(String? dsn) async {
  if (dsn == null) return;
  await Sentry.init((options) => options.dsn = dsn);
}
