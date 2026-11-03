import 'dart:io';

import 'package:logger/logger.dart';

import 'package:pinyata_backend/pinyata_backend.dart';

Future<void> main() async {
  final config = AppConfig.fromEnvironment(Platform.environment);
  await initializeSentry(config.sentryDsn);

  final logger = Logger(
    printer: SimplePrinter(printTime: true, colors: false),
  );
  final server = await BackendServer(config: config, logger: logger).start();

  ProcessSignal.sigint.watch().listen((_) async {
    logger.i('SIGINT received; shutting down server.');
    await server.close(force: true);
    exit(0);
  });
  ProcessSignal.sigterm.watch().listen((_) async {
    logger.i('SIGTERM received; shutting down server.');
    await server.close(force: true);
    exit(0);
  });
}
