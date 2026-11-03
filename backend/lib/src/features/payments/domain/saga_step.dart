enum SagaStepName {
  authorizePayment('authorize_payment'),
  reserveStock('reserve_stock'),
  fulfillEntitlement('fulfill_entitlement'),
  createOrder('create_order'),
  sendNotification('send_notification');

  const SagaStepName(this.value);
  final String value;
}

enum StepStatus { pending, completed, compensated, failed }

final class SagaStepRecord {
  const SagaStepRecord({
    required this.name,
    required this.status,
    required this.executedAt,
    this.compensationData = const {},
  });

  final SagaStepName name;
  final StepStatus status;
  final DateTime executedAt;
  final Map<String, Object?> compensationData;

  Map<String, Object?> toJson() => {
        'name': name.value,
        'status': status.name,
        'executedAt': executedAt.toIso8601String(),
        'compensationData': compensationData,
      };
}
