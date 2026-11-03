import '../domain/notification.dart';
import '../domain/repositories/notification_repository.dart';

final class NotificationService {
  const NotificationService(this._repository);

  final NotificationRepository _repository;

  Future<List<AppNotification>> getMyNotifications(String userId, {int limit = 50}) =>
      _repository.getNotifications(userId, limit: limit);

  Future<void> markAsRead(String userId, String notificationId) =>
      _repository.markAsRead(userId, notificationId);

  Future<void> pushNotification({
    required String userId,
    required String title,
    required String body,
    required String type,
    Map<String, Object?> metadata = const {},
  }) {
    return _repository.sendNotification(
      userId: userId,
      title: title,
      body: body,
      type: type,
      metadata: metadata,
    );
  }
}
