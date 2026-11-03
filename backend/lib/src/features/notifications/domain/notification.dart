final class AppNotification {
  const AppNotification({
    required this.id,
    required this.userId,
    required this.title,
    required this.body,
    required this.type,
    required this.read,
    required this.createdAt,
    this.metadata = const {},
  });

  final String id;
  final String userId;
  final String title;
  final String body;
  final String type; // 'system', 'order_status', 'reward', 'toy_unlocked'
  final bool read;
  final DateTime createdAt;
  final Map<String, Object?> metadata;

  Map<String, Object?> toJson() => {
        'id': id,
        'userId': userId,
        'title': title,
        'body': body,
        'type': type,
        'read': read,
        'createdAt': createdAt.toIso8601String(),
        'metadata': metadata,
      };
}
