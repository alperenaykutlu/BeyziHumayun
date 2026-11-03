import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:logger/logger.dart';
import 'package:sentry/sentry.dart';
import 'package:shelf/shelf.dart';
import 'package:uuid/uuid.dart';

import '../../config/app_config.dart';
import '../../core/errors/app_exception.dart';
import '../../core/http/json_response.dart';
import '../../core/security/authenticated_user.dart';
import '../../features/identity/domain/repositories/token_verifier.dart';
import '../../infrastructure/monitoring/metrics_collector.dart';
import '../../infrastructure/redis/redis_store.dart';

Middleware errorHandlingMiddleware(Logger logger) =>
    (Handler innerHandler) => (Request request) async {
          try {
            return await innerHandler(request);
          } on AppException catch (exception) {
            return jsonResponse(
              {
                'error': {
                  'code': exception.code,
                  'message': exception.message,
                  'correlationId': request.context[correlationIdContextKey],
                },
              },
              statusCode: exception.statusCode,
            );
          } catch (error, stackTrace) {
            logger.e(
              'Unhandled request error (${error.runtimeType})',
              stackTrace: stackTrace,
            );
            try {
              await Sentry.captureMessage(
                'Unhandled API error (${error.runtimeType}); '
                'correlationId=${request.context[correlationIdContextKey]}',
                level: SentryLevel.error,
              );
            } catch (_) {
              // Error reporting must not prevent the API error response.
            }
            return jsonResponse(
              {
                'error': {
                  'code': 'internal',
                  'message': 'Beklenmeyen bir sunucu hatası oluştu.',
                  'correlationId': request.context[correlationIdContextKey],
                },
              },
              statusCode: 500,
            );
          }
        };

Middleware correlationIdMiddleware() =>
    (Handler innerHandler) => (Request request) async {
          final supplied = request.headers['x-correlation-id'];
          final correlationId = supplied != null &&
                  supplied.length <= 128 &&
                  RegExp(r'^[a-zA-Z0-9._-]+$').hasMatch(supplied)
              ? supplied
              : const Uuid().v4();
          final response = await innerHandler(
            request.change(context: {correlationIdContextKey: correlationId}),
          );
          return response.change(headers: {'x-correlation-id': correlationId});
        };

Middleware requestLoggingMiddleware(Logger logger) =>
    (Handler innerHandler) => (Request request) async {
          final stopwatch = Stopwatch()..start();
          final response = await innerHandler(request);
          stopwatch.stop();
          MetricsCollector.instance.recordRequest(
            response.statusCode,
            stopwatch.elapsedMilliseconds,
          );
          logger.i(
            '${request.method} ${response.statusCode} '
            '${stopwatch.elapsedMilliseconds}ms '
            'correlationId=${request.context[correlationIdContextKey] ?? "-"}',
          );
          return response;
        };

Middleware authenticationMiddleware(TokenVerifier tokenVerifier) =>
    (Handler innerHandler) => (Request request) async {
          final authorization = request.headers['authorization'];
          if (authorization == null) throw const UnauthorizedException();
          final parts = authorization.trim().split(RegExp(r'\s+'));
          if (parts.length != 2 || parts.first.toLowerCase() != 'bearer') {
            throw const UnauthorizedException();
          }

          final user = await tokenVerifier.verify(
            idToken: parts[1],
            appCheckToken: request.headers['x-firebase-appcheck'],
          );
          return innerHandler(
            request.change(context: {
              ...request.context,
              authenticatedUserContextKey: user,
            }),
          );
        };

abstract interface class RequestRateLimiter {
  Future<bool> allow(String key);
}

final class RedisRequestRateLimiter implements RequestRateLimiter {
  const RedisRequestRateLimiter({
    required RedisStore store,
    required int maximumRequests,
    required int windowSeconds,
  })  : _store = store,
        _maximumRequests = maximumRequests,
        _windowSeconds = windowSeconds;

  final RedisStore _store;
  final int _maximumRequests;
  final int _windowSeconds;

  @override
  Future<bool> allow(String key) async {
    final count = await _store.incrementWindow(
      key,
      windowSeconds: _windowSeconds,
    );
    return count <= _maximumRequests;
  }
}

final class InMemoryRequestRateLimiter implements RequestRateLimiter {
  InMemoryRequestRateLimiter({
    required int maximumRequests,
    required Duration window,
  })  : _maximumRequests = maximumRequests,
        _window = window;

  final int _maximumRequests;
  final Duration _window;
  final Map<String, _RateWindow> _windows = {};

  @override
  Future<bool> allow(String key) async {
    final now = DateTime.now().toUtc();
    if (_windows.length > 10000) {
      _windows.removeWhere(
        (_, value) => now.isAfter(value.startedAt.add(_window)),
      );
    }
    final current = _windows[key];
    final window =
        current == null || now.isAfter(current.startedAt.add(_window))
            ? _RateWindow(startedAt: now, count: 0)
            : current;
    window.count++;
    _windows[key] = window;
    return window.count <= _maximumRequests;
  }
}

final class _RateWindow {
  _RateWindow({required this.startedAt, required this.count});

  final DateTime startedAt;
  int count;
}

Middleware rateLimitMiddleware({
  required RequestRateLimiter limiter,
  required AppEnvironment environment,
}) =>
    (Handler innerHandler) => (Request request) async {
          final address =
              request.connectionInfo?.remoteAddress.address ?? 'unknown';
          final fingerprint = sha256.convert(utf8.encode(address)).toString();
          try {
            final allowed = await limiter.allow('rate:$fingerprint');
            if (!allowed) throw const RateLimitException();
          } catch (error) {
            if (error is RateLimitException) rethrow;
            if (environment == AppEnvironment.production) {
              throw const DependencyUnavailableException();
            }
            // Development can remain usable while Redis is unavailable.
          }
          return innerHandler(request);
        };
