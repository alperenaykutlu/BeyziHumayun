import '../notification.dart';

abstract interface class NotificationRepository {
  Future<List<AppNotification>> getNotifications(String userId, {int limit = 50});
  Future<void> markAsRead(String userId, String notificationId);
  Future<void> sendNotification({
    required String userId,
    required String title,
    required String body,
    required String type,
    Map<String, Object?> metadata = const {},
  });
}
