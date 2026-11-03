import 'menu_snapshot.dart';

abstract interface class MenuRepository {
  Future<MenuSnapshot> load(String? userId);
}

/// Session creation belongs to the game domain. Main menu only requests a route.
abstract interface class GameEntry {
  Future<String> resumeOrStart(String userId);
}

final class UnavailableGameEntry implements GameEntry {
  @override
  Future<String> resumeOrStart(String userId) async => throw StateError(
      'Oyun oturumu şu anda açılamıyor. Lütfen daha sonra tekrar dene.');
}
