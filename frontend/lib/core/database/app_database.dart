import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Local Drift database used by startup and offline game features.
///
/// SQL is kept in the migration because the application currently has no
/// generated Drift table accessors. This still uses Drift's migration and
/// background-isolate database executor, without requiring generated files.
final class AppDatabase extends GeneratedDatabase {
  AppDatabase() : super(LazyDatabase(_openConnection));
  AppDatabase.forTesting(super.executor);

  static Future<QueryExecutor> _openConnection() async {
    final directory = await getApplicationSupportDirectory();
    final file = File(p.join(directory.path, 'pinyata.sqlite'));
    return NativeDatabase.createInBackground(file);
  }

  @override
  int get schemaVersion => 2;

  @override
  Iterable<TableInfo> get allTables => const [];

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (_) async {
          await _createDashboardCache();
          await customStatement('''
            CREATE TABLE local_questions (
              question_id TEXT PRIMARY KEY NOT NULL,
              age_group TEXT NOT NULL,
              difficulty TEXT NOT NULL,
              question_type TEXT NOT NULL,
              payload_json TEXT NOT NULL,
              updated_at INTEGER NOT NULL
            )
          ''');
          await customStatement('''
            CREATE TABLE local_player_state (
              user_id TEXT PRIMARY KEY NOT NULL,
              display_name TEXT,
              age_group TEXT,
              player_level INTEGER NOT NULL DEFAULT 0,
              egg_count INTEGER NOT NULL DEFAULT 0,
              current_egg_id TEXT,
              diamond_balance INTEGER NOT NULL DEFAULT 0,
              premium INTEGER NOT NULL DEFAULT 0,
              last_session_at INTEGER,
              sync_status TEXT NOT NULL DEFAULT 'synced',
              updated_at INTEGER NOT NULL
            )
          ''');
          await customStatement('''
            CREATE TABLE local_game_progress (
              user_id TEXT PRIMARY KEY NOT NULL,
              eggs_broken INTEGER NOT NULL DEFAULT 0,
              current_egg_id TEXT,
              egg_taps INTEGER NOT NULL DEFAULT 0,
              current_streak INTEGER NOT NULL DEFAULT 0,
              last_session_id TEXT,
              updated_at INTEGER NOT NULL
            )
          ''');
          await customStatement('''
            CREATE TABLE pending_sync_events (
              event_id TEXT PRIMARY KEY NOT NULL,
              user_id TEXT NOT NULL,
              event_type TEXT NOT NULL,
              payload_json TEXT NOT NULL,
              created_at INTEGER NOT NULL,
              sync_status TEXT NOT NULL DEFAULT 'pending'
            )
          ''');
        },
        onUpgrade: (_, from, to) async {
          if (from < 2) await _createDashboardCache();
        },
      );

  Future<void> _createDashboardCache() => customStatement('''
    CREATE TABLE IF NOT EXISTS dashboard_cache (
      user_id TEXT PRIMARY KEY NOT NULL,
      payload_json TEXT NOT NULL,
      synced_at INTEGER NOT NULL
    )
  ''');

  Future<({String payload, DateTime syncedAt})?> readDashboard(
      String userId) async {
    final rows = await customSelect(
      'SELECT payload_json, synced_at FROM dashboard_cache WHERE user_id = ?',
      variables: [Variable.withString(userId)],
    ).get();
    if (rows.isEmpty) return null;
    return (
      payload: rows.first.read<String>('payload_json'),
      syncedAt:
          DateTime.fromMillisecondsSinceEpoch(rows.first.read<int>('synced_at'))
    );
  }

  /// Only authenticated server responses may be supplied by the future sync layer.
  Future<void> cacheDashboard(
          String userId, String payload, DateTime syncedAt) =>
      customStatement('''
        INSERT INTO dashboard_cache (user_id, payload_json, synced_at) VALUES (?, ?, ?)
        ON CONFLICT(user_id) DO UPDATE SET payload_json = excluded.payload_json,
          synced_at = excluded.synced_at
      ''', [userId, payload, syncedAt.millisecondsSinceEpoch]);

  Future<void> initialize() async {
    await customSelect('SELECT 1').get();
  }

  Future<Map<String, Object?>?> readPlayerState(String userId) async {
    final rows = await customSelect(
      '''
        SELECT
          player.*,
          progress.eggs_broken AS local_eggs_broken,
          progress.current_egg_id AS progress_egg_id,
          progress.egg_taps AS progress_egg_taps,
          progress.current_streak AS progress_current_streak,
          progress.last_session_id AS progress_last_session_id
        FROM local_player_state AS player
        LEFT JOIN local_game_progress AS progress
          ON progress.user_id = player.user_id
        WHERE player.user_id = ?
      ''',
      variables: [Variable.withString(userId)],
    ).get();
    return rows.isEmpty ? null : rows.first.data;
  }

  Future<void> cachePlayerState({
    required String userId,
    required String? displayName,
    required String? ageGroup,
  }) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    await customStatement(
      '''
        INSERT INTO local_player_state (
          user_id, display_name, age_group, updated_at
        ) VALUES (?, ?, ?, ?)
        ON CONFLICT(user_id) DO UPDATE SET
          display_name = excluded.display_name,
          age_group = excluded.age_group,
          updated_at = excluded.updated_at
      ''',
      [userId, displayName, ageGroup, now],
    );
  }

  Future<int> getQuestionCount() async {
    final row = await customSelect(
      'SELECT COUNT(*) AS question_count FROM local_questions',
    ).getSingle();
    return row.read<int>('question_count');
  }
}
