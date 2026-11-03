import 'dart:async';

import 'package:redis/redis.dart';

import '../../config/app_config.dart';

final class RedisStore {
  RedisStore._({required RedisConnection connection, required Command command})
      : _connection = connection,
        _command = command;

  final RedisConnection _connection;
  final Command _command;
  Future<void> _tail = Future<void>.value();

  static const _rateLimitScript = '''
local count = redis.call('INCR', KEYS[1])
if count == 1 then
  redis.call('EXPIRE', KEYS[1], ARGV[1])
end
return count
''';

  static Future<RedisStore> connect(AppConfig config) async {
    final host = config.redisHost;
    if (host == null) throw StateError('REDIS_HOST tanımlı değil.');

    final connection = RedisConnection();
    final command = config.redisTls
        ? await connection.connectSecure(host, config.redisPort)
        : await connection.connect(host, config.redisPort);

    final password = config.redisPassword;
    if (password != null) {
      final username = config.redisUsername;
      final auth =
          username == null ? ['AUTH', password] : ['AUTH', username, password];
      await command.send_object(auth);
    }

    final store = RedisStore._(connection: connection, command: command);
    await store.ping();
    return store;
  }

  Future<void> ping() async {
    final result = await _serialize(() => _command.send_object(['PING']));
    if (result.toString().toUpperCase() != 'PONG') {
      throw StateError('Redis PING yanıtı geçersiz.');
    }
  }

  Future<String?> get(String key) async {
    final result = await _serialize(() => _command.send_object(['GET', key]));
    return result?.toString();
  }

  Future<void> set(String key, String value, {required Duration ttl}) async {
    final seconds = ttl.inSeconds;
    if (seconds < 1) throw ArgumentError.value(ttl, 'ttl');
    await _serialize(
      () => _command.send_object(['SET', key, value, 'EX', seconds]),
    );
  }

  Future<void> delete(String key) async {
    await _serialize(() => _command.send_object(['DEL', key]));
  }

  Future<int> incrementWindow(String key, {required int windowSeconds}) async {
    final result = await _serialize(
      () => _command.send_object([
        'EVAL',
        _rateLimitScript,
        1,
        key,
        windowSeconds,
      ]),
    );
    return int.parse(result.toString());
  }

  Future<void> close() async {
    await _connection.close();
  }

  Future<T> _serialize<T>(Future<T> Function() action) async {
    final previous = _tail;
    final release = Completer<void>();
    _tail = release.future;
    await previous;
    try {
      return await action();
    } finally {
      release.complete();
    }
  }
}
