import 'dart:convert';
import '../../../core/database/app_database.dart';
import '../domain/menu_repository.dart';
import '../domain/menu_snapshot.dart';

final class MenuLocalRepository implements MenuRepository {
  const MenuLocalRepository(this.database);
  final AppDatabase database;

  @override
  Future<MenuSnapshot> load(String? userId) async {
    if (userId == null) return const MenuSnapshot();
    final cached = await database.readDashboard(userId);
    if (cached == null) return const MenuSnapshot();
    final json = jsonDecode(cached.payload);
    if (json is! Map<String, dynamic>) {
      throw const FormatException('Dashboard format');
    }
    final profile = json['profile'];
    if (profile is! Map || profile['uid'] != userId) {
      throw const FormatException('Dashboard account mismatch');
    }
    return MenuSnapshot.fromJson(json, cached.syncedAt);
  }
}
