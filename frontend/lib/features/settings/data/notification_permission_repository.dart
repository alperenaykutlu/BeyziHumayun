import 'package:permission_handler/permission_handler.dart';

final class NotificationPermissionRepository {
  Future<PermissionStatus> status() => Permission.notification.status;

  Future<PermissionStatus> request() => Permission.notification.request();

  Future<bool> openDeviceSettings() => openAppSettings();
}
