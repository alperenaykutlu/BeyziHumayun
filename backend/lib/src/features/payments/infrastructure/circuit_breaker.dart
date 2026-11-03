import 'dart:async';

enum CircuitState { closed, open, halfOpen }

final class CircuitBreakerException implements Exception {
  const CircuitBreakerException(this.message);
  final String message;

  @override
  String toString() => 'CircuitBreakerException: $message';
}

final class ProviderCircuitBreaker {
  ProviderCircuitBreaker({
    required this.name,
    this.failureThreshold = 5,
    this.resetTimeout = const Duration(seconds: 30),
  });

  final String name;
  final int failureThreshold;
  final Duration resetTimeout;

  CircuitState _state = CircuitState.closed;
  int _failureCount = 0;
  DateTime? _lastFailureTime;

  CircuitState get state {
    if (_state == CircuitState.open && _lastFailureTime != null) {
      if (DateTime.now().toUtc().difference(_lastFailureTime!) > resetTimeout) {
        _state = CircuitState.halfOpen;
      }
    }
    return _state;
  }

  Future<T> run<T>(Future<T> Function() action) async {
    if (state == CircuitState.open) {
      throw CircuitBreakerException(
        '$name sağlayıcısı geçici olarak devre dışı (Circuit Breaker OPEN). Lütfen daha sonra tekrar deneyin.',
      );
    }

    try {
      final result = await action();
      _onSuccess();
      return result;
    } catch (error) {
      _onFailure();
      rethrow;
    }
  }

  void _onSuccess() {
    _failureCount = 0;
    _state = CircuitState.closed;
  }

  void _onFailure() {
    _failureCount++;
    _lastFailureTime = DateTime.now().toUtc();
    if (_failureCount >= failureThreshold) {
      _state = CircuitState.open;
    }
  }
}
