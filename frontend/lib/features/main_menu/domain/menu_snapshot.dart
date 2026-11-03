final class MenuSnapshot {
  const MenuSnapshot(
      {this.profile,
      this.egg,
      this.wallet,
      this.collection,
      this.toys,
      this.unreadNotifications,
      this.syncedAt,
      this.issues = const {}});
  final Map<String, dynamic>? profile;
  final Map<String, dynamic>? egg;
  final Map<String, dynamic>? wallet;
  final Map<String, dynamic>? collection;
  final Map<String, dynamic>? toys;
  final int? unreadNotifications;
  final DateTime? syncedAt;
  final Set<String> issues;

  String? get displayName => menuText(profile, 'displayName');
  int? get playerLevel =>
      menuInt(profile, 'level') ?? menuInt(profile, 'player_level');
  double? get levelProgress {
    final value = profile?['levelProgress'];
    if (value is num && value >= 0 && value <= 1) return value.toDouble();
    return null;
  }

  int? get diamondBalance => menuInt(wallet, 'balance');
  int? get coinBalance => menuInt(wallet, 'coinBalance');

  factory MenuSnapshot.fromJson(Map<String, dynamic> json, DateTime syncedAt) {
    final issues = <String>{};
    Map<String, dynamic>? section(String key, List<String> integers) {
      final value = json[key];
      if (value == null) return null;
      if (value is! Map<String, dynamic> ||
          integers.any((field) =>
              value[field] != null &&
              (value[field] is! int || (value[field] as int) < 0))) {
        issues.add(key);
        return null;
      }
      return Map.unmodifiable(value);
    }

    return MenuSnapshot(
      profile: section('profile', []),
      egg: section('eggProgress', [
        'tapCount',
        'tapRequirement',
        'currentCrackStage',
        'currentCycleEggCount',
        'cycleNumber'
      ]),
      wallet: section('wallet', ['balance']),
      // Do not infer completed eggs from currentCycleEggCount (an ordinal).
      collection: section(
          'collection', ['completedEggs', 'totalEggsBroken', 'cycleNumber']),
      toys: section('rewardEligibility', [
        'availableFreeToys',
        'claimedAreaUnlocks',
        'unlockedToyCount',
        'nextUnlockEggCount'
      ]),
      unreadNotifications: json['unreadNotificationCount'] is int &&
              (json['unreadNotificationCount'] as int) >= 0
          ? json['unreadNotificationCount'] as int
          : null,
      syncedAt: syncedAt, issues: Set.unmodifiable(issues),
    );
  }
}

String? menuText(Map<String, dynamic>? data, String key) =>
    data?[key] is String && (data![key] as String).isNotEmpty
        ? data[key] as String
        : null;
int? menuInt(Map<String, dynamic>? data, String key) =>
    data?[key] is int ? data![key] as int : null;
