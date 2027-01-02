
import 'dart:io';

import 'package:serverpod_embedded_postgres/serverpod_embedded_postgres.dart';
import 'package:relic/relic.dart';
import 'package:server/server.dart';

Future<void> main() async {
  final dataDir = Directory.systemTemp.createTempSync('scoreboard_demo_');
  final postgres = await EmbeddedPostgres.start(
    EmbeddedPostgresOptions(
      dataDir: dataDir,
      databaseName: 'scoreboard_demo',
      transport: const TcpTransport(),
    ),
  );
  final database = await Database.open(
    '${postgres.connectionString.split('?').first}?sslmode=disable',
  );
  await runMigrations(database);
  await seedIfEmpty(database);
  final app = createApp(database, const Config(databaseUrl: 'unused'));
  final server = await app.serve(port: 18080);
  stdout.writeln('API on http://localhost:${server.port}');

  final scriptDir = File.fromUri(Platform.script).parent;
  final repoRoot = scriptDir.parent.parent.parent;
  final exeName =
      'public_web${Platform.isWindows ? '.exe' : ''}';
  final webExe =
      '${repoRoot.path}/build_tmp/$exeName';

  Process? web;
  if (File(webExe).existsSync()) {
    web = await Process.start(
      webExe,
      [],
      environment: {
        'API_BASE_URL': 'http://localhost:${server.port}',
        'PORT': '18081',
      },
      mode: ProcessStartMode.inheritStdio,
    );
    await Future<void>.delayed(const Duration(seconds: 2));
  } else {
    stdout.writeln(
      'Public website executable not found at $webExe; starting the API '
      'only. Build it first:\n'
      '  dart compile exe apps/public_web/lib/main.dart '
      '-o build_tmp/$exeName',
    );
  }

  Future<void> check(String url, {required bool expectOk}) async {
    final client = HttpClient();
    final request = await client.getUrl(Uri.parse(url));
    final response = await request.close();
    final body = await response.transform(const SystemEncoding().decoder).join();
    final ok = response.statusCode == 200;
    final passed = expectOk ? ok : response.statusCode == 404;
    stdout.writeln('${passed ? 'PASS' : 'FAIL'} $url -> ${response.statusCode}');
    if (!passed) exitCode = 1;
    client.close(force: true);
    stdout.writeln('  snippet: ${body.replaceAll(RegExp(r'\s+'), ' ').substring(0, 120)}');
  }

  await check('http://localhost:18080/api/games', expectOk: true);
  if (web != null) {
    await check('http://localhost:18081/', expectOk: true);
    await check('http://localhost:18081/games/1', expectOk: true);
    await check('http://localhost:18081/privacy', expectOk: true);
    await check('http://localhost:18081/nope', expectOk: false);
    await check('http://localhost:18081/styles', expectOk: true);
  }

  web?.kill(ProcessSignal.sigkill);
  await server.close(force: true);
  await database.close();
  await postgres.stop();
  exit(exitCode);
}
