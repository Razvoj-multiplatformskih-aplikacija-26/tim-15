import 'dart:async';
import 'dart:io';

import 'package:jaspr/server.dart';
import 'package:shelf/shelf_io.dart' as shelf_io;
import 'package:public_web/public_web.dart';

Handler createSiteHandler(SiteApi api) {
  return serveApp((request, render) async {
    final path = request.requestedUri.path;

    if (path == '/styles') {
      return Response.ok(
        buildStylesheet(),
        headers: const {'content-type': 'text/css; charset=utf-8'},
      );
    }
    if (path == '/health') {
      return Response.ok(
        '{}',
        headers: const {'content-type': 'application/json'},
      );
    }

    final data = await SiteData.load(api);
    final page = SiteRouter.pageFor(path, data);
    if (page == null) {

      final rendered = await render(NotFoundPage(requestedPath: path));
      final body = await rendered.readAsString();
      return Response(
        404,
        body: body,
        headers: const {'content-type': 'text/html; charset=utf-8'},
      );
    }
    return render(page);
  });
}

void main(List<String> args) async {
  Jaspr.initializeApp();

  final apiBaseUrl =
      Platform.environment['API_BASE_URL'] ?? 'http://localhost:8080';
  final port = int.tryParse(Platform.environment['PORT'] ?? '') ?? 8081;
  final api = SiteApi(apiBaseUrl);

  final server = await shelf_io.serve(
    createSiteHandler(api),
    InternetAddress.anyIPv4,
    port,
  );
  stdout.writeln(
    'Public website is running on http://localhost:$port '
    '(API: $apiBaseUrl)',
  );

  final shutdown = Completer<void>();
  ProcessSignal.sigint.watch().listen((_) => shutdown.complete());
  await shutdown.future;
  await server.close(force: true);
}
