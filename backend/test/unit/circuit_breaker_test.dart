import 'package:test/test.dart';
import 'package:pinyata_backend/src/features/payments/infrastructure/circuit_breaker.dart';

void main() {
  group('ProviderCircuitBreaker Tests', () {
    test('Starts in closed state', () {
      final breaker = ProviderCircuitBreaker(name: 'TestProvider', failureThreshold: 3);
      expect(breaker.state, equals(CircuitState.closed));
    });

    test('Transitions to open after threshold failures', () async {
      final breaker = ProviderCircuitBreaker(name: 'TestProvider', failureThreshold: 2);

      // 1. Başarısızlık
      try {
        await breaker.run(() => throw Exception('Hata 1'));
      } catch (_) {}
      expect(breaker.state, equals(CircuitState.closed));

      // 2. Başarısızlık -> Eşik aşıldı
      try {
        await breaker.run(() => throw Exception('Hata 2'));
      } catch (_) {}
      expect(breaker.state, equals(CircuitState.open));

      // Açıkken çağrıldığında CircuitBreakerException fırlatmalı
      expect(
        () => breaker.run(() async => 'sonuc'),
        throwsA(isA<CircuitBreakerException>()),
      );
    });

    test('Successful calls reset failure count', () async {
      final breaker = ProviderCircuitBreaker(name: 'TestProvider', failureThreshold: 3);

      try {
        await breaker.run(() => throw Exception('Hata'));
      } catch (_) {}

      // Başarılı çağrı
      final res = await breaker.run(() async => 42);
      expect(res, equals(42));
      expect(breaker.state, equals(CircuitState.closed));
    });
  });
}
