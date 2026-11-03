enum AppEnvironment { development, staging, production }

final class AppConfig {
  const AppConfig({
    required this.environment,
    required this.port,
    required this.firebaseProjectId,
    required this.redisHost,
    required this.redisPort,
    required this.redisUsername,
    required this.redisPassword,
    required this.redisTls,
    required this.allowedOrigins,
    required this.sentryDsn,
    required this.requireAppCheck,
    required this.rateLimitRequests,
    required this.rateLimitWindowSeconds,
    required this.payTrMerchantId,
    required this.payTrMerchantKey,
    required this.payTrMerchantSalt,
    required this.googlePlayPackageName,
    required this.appleBundleId,
  });

  factory AppConfig.fromEnvironment(Map<String, String> environment) {
    final environmentName =
        environment['APP_ENV']?.trim().toLowerCase() ?? 'development';
    final appEnvironment = switch (environmentName) {
      'development' || 'dev' => AppEnvironment.development,
      'staging' => AppEnvironment.staging,
      'production' || 'prod' => AppEnvironment.production,
      _ => throw FormatException('APP_ENV değeri tanınmıyor.'),
    };

    final projectId =
        environment['FIREBASE_PROJECT_ID']?.trim().isNotEmpty == true
            ? environment['FIREBASE_PROJECT_ID']!.trim()
            : environment['GOOGLE_CLOUD_PROJECT']?.trim().isNotEmpty == true
                ? environment['GOOGLE_CLOUD_PROJECT']!.trim()
                : appEnvironment == AppEnvironment.development
                    ? 'pinyata-dev'
                    : '';

    final port = _readInt(environment, 'PORT',
        fallback: _readInt(environment, 'APP_PORT', fallback: 8080));
    final redisPort = _readInt(environment, 'REDIS_PORT', fallback: 6379);
    final rateLimitRequests =
        _readInt(environment, 'RATE_LIMIT_REQUESTS', fallback: 120);
    final rateLimitWindowSeconds =
        _readInt(environment, 'RATE_LIMIT_WINDOW_SECONDS', fallback: 60);

    if (port < 1 || port > 65535 || redisPort < 1 || redisPort > 65535) {
      throw const FormatException('Port numarası geçerli değil.');
    }
    if (rateLimitRequests < 1 || rateLimitWindowSeconds < 1) {
      throw const FormatException('Rate limit ayarları pozitif olmalıdır.');
    }
    if (projectId.isEmpty) {
      throw const FormatException(
        'FIREBASE_PROJECT_ID veya GOOGLE_CLOUD_PROJECT tanımlanmalıdır.',
      );
    }

    final redisHost = environment['REDIS_HOST']?.trim();
    final redisUsername = _optional(environment, 'REDIS_USERNAME');
    final redisPassword = _optional(environment, 'REDIS_PASSWORD');
    if (redisUsername != null && redisPassword == null) {
      throw const FormatException(
        'REDIS_USERNAME tanımlandıysa REDIS_PASSWORD da tanımlanmalıdır.',
      );
    }
    if (appEnvironment == AppEnvironment.production &&
        (redisHost == null || redisHost.isEmpty)) {
      throw const FormatException(
        'Production ortamında REDIS_HOST zorunludur.',
      );
    }

    return AppConfig(
      environment: appEnvironment,
      port: port,
      firebaseProjectId: projectId,
      redisHost: redisHost?.isEmpty == true ? null : redisHost,
      redisPort: redisPort,
      redisUsername: redisUsername,
      redisPassword: redisPassword,
      redisTls: environment['REDIS_TLS']?.toLowerCase() == 'true',
      allowedOrigins: (environment['CORS_ALLOWED_ORIGINS'] ?? '')
          .split(',')
          .map((origin) => origin.trim())
          .where((origin) => origin.isNotEmpty)
          .toSet(),
      sentryDsn: _optional(environment, 'SENTRY_DSN'),
      requireAppCheck:
          environment['REQUIRE_APP_CHECK']?.toLowerCase() == 'true' ||
              appEnvironment == AppEnvironment.production,
      rateLimitRequests: rateLimitRequests,
      rateLimitWindowSeconds: rateLimitWindowSeconds,
      payTrMerchantId: _optional(environment, 'PAYTR_MERCHANT_ID') ?? '',
      payTrMerchantKey: _optional(environment, 'PAYTR_MERCHANT_KEY') ?? '',
      payTrMerchantSalt: _optional(environment, 'PAYTR_MERCHANT_SALT') ?? '',
      googlePlayPackageName: _optional(environment, 'GOOGLE_PLAY_PACKAGE_NAME') ?? 'com.pinyata.app',
      appleBundleId: _optional(environment, 'APPLE_BUNDLE_ID') ?? 'com.pinyata.app',
    );
  }

  final AppEnvironment environment;
  final int port;
  final String firebaseProjectId;
  final String? redisHost;
  final int redisPort;
  final String? redisUsername;
  final String? redisPassword;
  final bool redisTls;
  final Set<String> allowedOrigins;
  final String? sentryDsn;
  final bool requireAppCheck;
  final int rateLimitRequests;
  final int rateLimitWindowSeconds;
  final String payTrMerchantId;
  final String payTrMerchantKey;
  final String payTrMerchantSalt;
  final String googlePlayPackageName;
  final String appleBundleId;

  bool get isProduction => environment == AppEnvironment.production;
  bool get redisEnabled => redisHost != null;

  static int _readInt(
    Map<String, String> environment,
    String key, {
    required int fallback,
  }) {
    final value = environment[key];
    if (value == null || value.trim().isEmpty) return fallback;
    final parsed = int.tryParse(value);
    if (parsed == null) throw FormatException('$key tam sayı olmalıdır.');
    return parsed;
  }

  static String? _optional(Map<String, String> environment, String key) {
    final value = environment[key]?.trim();
    return value == null || value.isEmpty ? null : value;
  }
}
