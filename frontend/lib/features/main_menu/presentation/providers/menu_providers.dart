import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/database/app_database.dart';
import '../../data/menu_local_repository.dart';
import '../../domain/menu_repository.dart';
import '../../domain/menu_snapshot.dart';

// Supplied by the authenticated session when that integration is enabled.
// A null identity must never read another player's cached data.
final menuUserIdProvider = Provider<String?>((ref) => null);
final menuDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(() => unawaited(db.close()));
  return db;
});
final menuRepositoryProvider = Provider<MenuRepository>(
    (ref) => MenuLocalRepository(ref.watch(menuDatabaseProvider)));
final menuSnapshotProvider = FutureProvider<MenuSnapshot>((ref) =>
    ref.watch(menuRepositoryProvider).load(ref.watch(menuUserIdProvider)));

final menuProfileProvider = Provider((ref) =>
    ref.watch(menuSnapshotProvider.select((s) => s.asData?.value.profile)));
final menuEggProvider = Provider((ref) =>
    ref.watch(menuSnapshotProvider.select((s) => s.asData?.value.egg)));
final menuWalletProvider = Provider((ref) =>
    ref.watch(menuSnapshotProvider.select((s) => s.asData?.value.wallet)));
final menuCollectionProvider = Provider((ref) =>
    ref.watch(menuSnapshotProvider.select((s) => s.asData?.value.collection)));
final menuToyProvider = Provider((ref) =>
    ref.watch(menuSnapshotProvider.select((s) => s.asData?.value.toys)));
final gameEntryProvider = Provider<GameEntry>((ref) => UnavailableGameEntry());
