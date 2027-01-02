import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:scoreboard_api_client/scoreboard_api_client.dart';
import 'package:scoreboard_system/app.dart';

import 'package:domain/domain.dart';

http.Response jsonResponse(Object body, [int status = 200]) => http.Response(
      jsonEncode(body),
      status,
      headers: {'content-type': 'application/json'},
    );

void main() {

  Future<void> pumpApp(
    WidgetTester tester, {
    required MockClient server,
    required List<http.Request> requests,
  }) async {
    final store = InMemoryTokenStore();
    await store.writeToken('test-token');
    final client = ScoreboardApiClient(
      server,
      baseUrl: Uri.parse('http://server.test'),
      tokenStore: store,
    );
    final authRepository = ServerAuthRepository(client);
    final auth = AuthBloc(authRepository)..add(const AuthRestore());

    await tester.pumpWidget(
      ScoreboardApp(
        auth: auth,
        repository: ServerRepository(client, authRepository),
      ),
    );
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
  }

  MockClient okServer({required List<http.Request> requests}) {
    return MockClient((request, [client]) async {
      requests.add(request);
      if (request.method == 'GET' && request.url.path == '/api/auth/me') {
        return jsonResponse(
            {'id': '1', 'username': 'gost', 'role': 'guest', 'active': true});
      }
      if (request.method == 'GET' && request.url.path == '/api/games') {
        return jsonResponse([
          {'id': 1, 'name': 'Tetris', 'genre': 'Puzzle', 'date': '1984-01-01'},
        ]);
      }
      if (request.url.path == '/api/scores/me') return jsonResponse([]);
      if (request.url.path == '/api/scores') return jsonResponse([]);
      if (request.method == 'DELETE' &&
          request.url.path == '/api/auth/account') {
        return http.Response('', 204);
      }
      return jsonResponse({'code': 'not_found', 'message': 'Not found.'}, 404);
    });
  }

  testWidgets(
      'deleting the account requires confirmation, calls the server and '
      'signs the user out', (tester) async {
    final requests = <http.Request>[];
    await pumpApp(tester, server: okServer(requests: requests), requests: requests);

    expect(find.text('gost'), findsWidgets);

    await tester.tap(find.byKey(const Key('account-menu')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete account'));
    await tester.pumpAndSettle();

    expect(find.textContaining('permanently deletes your account'),
        findsOneWidget);
    final confirm = find.byKey(const Key('delete-account-confirm'));
    expect(confirm, findsOneWidget);
    await tester.tap(confirm);
    await tester.pump();
    expect(
      requests.where((r) => r.method == 'DELETE').toList(),
      isEmpty,
      reason: 'no request may be sent before the confirmation',
    );

    await tester.tap(find.byKey(const Key('delete-account-acknowledge')));
    await tester.pumpAndSettle();
    await tester.tap(confirm);
    await tester.pumpAndSettle();

    final deletes =
        requests.where((r) => r.method == 'DELETE').toList();
    expect(deletes, hasLength(1));
    expect(deletes.single.url.path, '/api/auth/account');

    expect(find.text('Sign in to continue'), findsOneWidget);
    expect(find.text('Your account has been deleted.'), findsOneWidget);
  });

  testWidgets(
      'a rejected deletion keeps the session and reports the server '
      'message', (tester) async {
    final requests = <http.Request>[];
    final server = MockClient((request, [client]) async {
      requests.add(request);
      if (request.method == 'GET' && request.url.path == '/api/auth/me') {
        return jsonResponse(
            {'id': '1', 'username': 'gost', 'role': 'guest', 'active': true});
      }
      if (request.method == 'GET' && request.url.path == '/api/games') {
        return jsonResponse([
          {'id': 1, 'name': 'Tetris', 'genre': 'Puzzle', 'date': '1984-01-01'},
        ]);
      }
      if (request.url.path == '/api/scores/me') return jsonResponse([]);
      if (request.url.path == '/api/scores') return jsonResponse([]);
      if (request.method == 'DELETE' &&
          request.url.path == '/api/auth/account') {
        return jsonResponse(
            {'code': 'internal_error', 'message': 'Server is busy.'}, 500);
      }
      return jsonResponse({'code': 'not_found', 'message': 'Not found.'}, 404);
    });

    await pumpApp(tester, server: server, requests: requests);

    await tester.tap(find.byKey(const Key('account-menu')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete account'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('delete-account-acknowledge')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('delete-account-confirm')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('account-menu')), findsOneWidget);
    expect(find.text('Sign in to continue'), findsNothing);
    expect(find.textContaining('Server is busy'), findsWidgets);
  });
}
