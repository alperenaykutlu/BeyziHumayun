enum PaymentProvider {
  paytr('paytr'),
  googlePlay('google_play'),
  appleIap('apple_iap');

  const PaymentProvider(this.value);
  final String value;

  static PaymentProvider parse(Object? value) {
    for (final item in values) {
      if (item.value == value || item.name == value) return item;
    }
    return PaymentProvider.paytr;
  }
}

enum PaymentStatus {
  pending('pending'),
  processing('processing'),
  completed('completed'),
  failed('failed'),
  refunded('refunded');

  const PaymentStatus(this.value);
  final String value;

  static PaymentStatus parse(Object? value) {
    for (final item in values) {
      if (item.value == value || item.name == value) return item;
    }
    return PaymentStatus.pending;
  }
}

enum SagaStatus {
  started('started'),
  pendingProvider('pending_provider'),
  verified('verified'),
  compensating('compensating'),
  completed('completed'),
  failed('failed');

  const SagaStatus(this.value);
  final String value;

  static SagaStatus parse(Object? value) {
    for (final item in values) {
      if (item.value == value || item.name == value) return item;
    }
    return SagaStatus.started;
  }
}

final class PaymentOrder {
  const PaymentOrder({
    required this.id,
    required this.userId,
    required this.provider,
    required this.amount,
    required this.currency,
    required this.productId,
    required this.productType, // 'diamonds', 'subscription', 'toy'
    required this.status,
    required this.providerReference,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String userId;
  final PaymentProvider provider;
  final double amount;
  final String currency;
  final String productId;
  final String productType;
  final PaymentStatus status;
  final String? providerReference;
  final DateTime createdAt;
  final DateTime updatedAt;

  Map<String, Object?> toJson() => {
        'id': id,
        'userId': userId,
        'provider': provider.value,
        'amount': amount,
        'currency': currency,
        'productId': productId,
        'productType': productType,
        'status': status.value,
        if (providerReference != null) 'providerReference': providerReference,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
      };
}

final class PaymentSagaState {
  const PaymentSagaState({
    required this.sagaId,
    required this.paymentId,
    required this.userId,
    required this.sagaType,
    required this.currentStep,
    required this.status,
    required this.retryCount,
    this.lastError,
    required this.startedAt,
    required this.updatedAt,
    this.completedAt,
  });

  final String sagaId;
  final String paymentId;
  final String userId;
  final String sagaType;
  final String currentStep;
  final SagaStatus status;
  final int retryCount;
  final String? lastError;
  final DateTime startedAt;
  final DateTime updatedAt;
  final DateTime? completedAt;

  Map<String, Object?> toJson() => {
        'sagaId': sagaId,
        'paymentId': paymentId,
        'userId': userId,
        'sagaType': sagaType,
        'currentStep': currentStep,
        'status': status.value,
        'retryCount': retryCount,
        if (lastError != null) 'lastError': lastError,
        'startedAt': startedAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
        if (completedAt != null) 'completedAt': completedAt?.toIso8601String(),
      };
}
