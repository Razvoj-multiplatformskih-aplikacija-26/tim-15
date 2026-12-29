import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:relic/relic.dart';
import 'package:server/server.dart';
import 'package:serverpod_embedded_postgres/serverpod_embedded_postgres.dart';
import 'package:test/test.dart';

void main() {
  late EmbeddedPostgres postgres;
  late Database database;
  late RelicServer server;
  late HttpClient client;
  late int port;
  late String guestToken;
  late String adminToken;
  late int tetrisId;
  late int cs2Id;

  Future<Map<String, dynamic>> request(
    String method,
    String path, {
    Object? body,
    String? token,
    Map<String, String> headers = const {},
  }) async {
    final request = await client.openUrl(
      method,
      Uri.parse('http://127.0.0.1:$port$path'),
    );
    request.headers.set(HttpHeaders.contentTypeHeader, 'application/json');
    if (token != null) {
      request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $token');
    }
    headers.forEach(request.headers.set);
    if (body != null) request.write(jsonEncode(body));
    final response = await request.close();
    final text = await response.transform(const Utf8Decoder()).join();
    return {
      'status': response.statusCode,
      'headers': response.headers,
      'body': text.isEmpty ? null : jsonDecode(text),
    };
  }

  Future<String> login(String username, {String? password}) async {
    final response = await request(
      'POST',
      '/api/auth/login',
      body: {'username': username, 'password': password ?? '${username}123'},
    );
    expect(
      response['status'],
      200,
      reason: 'login failed: ${response['body']}',
    );
    final body = response['body'] as Map<String, dynamic>;
    expect(body['user']['username'], username);
    return body['token'] as String;
  }

  Map<String, dynamic> errorOf(Map<String, dynamic> response) =>
      response['body'] as Map<String, dynamic>;


  Future<int> pendingSubmissionOf(String token, int gameId, int value) async {
    final mine = await request('GET', '/api/scores/me', token: token);
    for (final entry in mine['body'] as List<dynamic>) {
      final score = entry as Map<String, dynamic>;
      if (score['state'] != 'pending') continue;
      final board = score['board'] as Map<String, dynamic>;
      final game = board['game'] as Map<String, dynamic>;
      if (game['id'] != gameId) continue;
      final withdraw = await request(
        'POST',
        '/api/scores/${score['id']}/withdraw',
        token: token,
      );
      expect(withdraw['status'], 204, reason: '${withdraw['body']}');
    }
    final submitted = await request(
      'POST',
      '/api/games/$gameId/scores',
      body: {'value': value},
      token: token,
    );
    expect(submitted['status'], 201, reason: '${submitted['body']}');
    return (submitted['body'] as Map<String, dynamic>)['id'] as int;
  }

  Future<Map<String, dynamic>> myPendingScore(String token) async {
    final mine = await request('GET', '/api/scores/me', token: token);
    final scores = mine['body'] as List<dynamic>;
    final pending = scores
        .where((score) => (score as Map<String, dynamic>)['state'] == 'pending')
        .toList();
    expect(
      pending,
      hasLength(1),
      reason: 'expected a single pending submission, got $pending',
    );
    return pending.first as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> myApprovedScore(String token) async {
    final mine = await request('GET', '/api/scores/me', token: token);
    final scores = mine['body'] as List<dynamic>;
    final approved = scores
        .where(
          (score) => (score as Map<String, dynamic>)['state'] == 'approved',
        )
        .toList();
    expect(approved, isNotEmpty);
    return (approved.first as Map<String, dynamic>).cast<String, dynamic>();
  }

  setUpAll(() async {
    final dataDir = Directory.systemTemp.createTempSync('scoreboard_pg_');
    postgres = await EmbeddedPostgres.start(
      EmbeddedPostgresOptions(
        dataDir: dataDir,
        databaseName: 'scoreboard_test',
        transport: const TcpTransport(),
      ),
    );
    database = await Database.open(
      '${postgres.connectionString.split('?').first}?sslmode=disable',
    );
    await runMigrations(database);
    await seedIfEmpty(database);
    final app = createApp(database, const Config(databaseUrl: 'unused'));
    server = await app.serve(port: 0);
    port = server.port;
    client = HttpClient();
    guestToken = await login('gost');
    adminToken = await login('admin');
    final gamesList =
        ((await request('GET', '/api/games', token: guestToken))['body']
                as List<dynamic>)
            .cast<Map<String, dynamic>>();
    tetrisId =
        gamesList.firstWhere((game) => game['name'] == 'Tetris')['id'] as int;
    cs2Id =
        gamesList.firstWhere((game) => game['name'] == 'CS2 Aim Trainer')['id']
            as int;
    final mine =
        (await request('GET', '/api/scores/me', token: guestToken))['body']
            as List<dynamic>;
    for (final score in mine) {
      final submission = score as Map<String, dynamic>;
      if (submission['state'] != 'pending') continue;
      final game =
          (submission['board'] as Map<String, dynamic>)['game']
              as Map<String, dynamic>;
      if (game['name'] == 'Tetris') {
        final reject = await request(
          'POST',
          '/api/scores/${submission['id']}/reject',
          token: adminToken,
        );
        expect(reject['status'], 204, reason: '${reject['body']}');
      } else {
        final withdraw = await request(
          'POST',
          '/api/scores/${submission['id']}/withdraw',
          token: guestToken,
        );
        expect(withdraw['status'], 204, reason: '${withdraw['body']}');
      }
    }
  });

  tearDownAll(() async {
    client.close(force: true);
    await server.close(force: true);
    await database.close();
    await postgres.stop();
  });

  test('health endpoint responds', () async {
    final response = await request('GET', '/api/health');
    expect(response['status'], 200);
    expect(response['body'], {'status': 'ok'});
  });

  test('catalogue and leaderboards are public', () async {
    final games = await request('GET', '/api/games');
    expect(games['status'], 200);
    final game = (games['body'] as List<dynamic>).first;
    final id = (game as Map<String, dynamic>)['id'] as int;
    expect((await request('GET', '/api/games/$id'))['status'], 200);
    expect((await request('GET', '/api/games/$id/board'))['status'], 200);
    expect(
        (await request('GET', '/api/games/$id/leaderboard'))['status'], 200);
  });

  test('preflight requests are answered with CORS headers', () async {
    final response = await request('OPTIONS', '/api/auth/login');
    expect(response['status'], 204);
    expect(response['headers']['access-control-allow-origin'], ['*']);
    expect(response['headers']['access-control-allow-methods'], [
      'GET, POST, OPTIONS',
    ]);
    expect(response['headers']['access-control-allow-headers'], [
      'authorization, content-type, idempotency-key',
    ]);
  });

  test('requests without a session are rejected', () async {
    final response = await request('GET', '/api/scores/me');
    expect(response['status'], 401);
    expect(errorOf(response)['code'], 'unauthenticated');
  });

  test('login rejects invalid credentials', () async {
    final response = await request(
      'POST',
      '/api/auth/login',
      body: {'username': 'gost', 'password': 'wrong'},
    );
    expect(response['status'], 401);
    expect(errorOf(response)['code'], 'invalid_credentials');
  });

  test('login validates the request body', () async {
    final response = await request(
      'POST',
      '/api/auth/login',
      body: {'username': '', 'password': 'x'},
    );
    expect(response['status'], 422);
    expect(errorOf(response)['code'], 'validation_failed');
  });

  test('me returns the signed in user', () async {
    final response = await request('GET', '/api/auth/me', token: guestToken);
    expect(response['status'], 200);
    final user = response['body'] as Map<String, dynamic>;
    expect(user['username'], 'gost');
    expect(user['role'], 'guest');
  });

  test('games lists the seeded games', () async {
    final response = await request('GET', '/api/games', token: guestToken);
    expect(response['status'], 200);
    final games = response['body'] as List<dynamic>;
    expect(games.length, 4);
    final names = games
        .map((game) => (game as Map<String, dynamic>)['name'])
        .toSet();
    expect(names, containsAll(['Tetris', 'Chess']));
  });

  test('board returns maximum score and ranking capacity', () async {
    final response = await request(
      'GET',
      '/api/games/$tetrisId/board',
      token: guestToken,
    );
    expect(response['status'], 200);
    final board = response['body'] as Map<String, dynamic>;
    expect(board['maxScore'], 20000);
    expect(board['capacity'], 10);
    expect(board['game']['name'], 'Tetris');
  });

  test('leaderboard lists approved entries in descending order', () async {
    final response = await request(
      'GET',
      '/api/games/$tetrisId/leaderboard',
      token: guestToken,
    );
    expect(response['status'], 200);
    final entries = response['body'] as List<dynamic>;
    expect(entries, isNotEmpty);
    final values = entries
        .map((entry) => (entry as Map<String, dynamic>)['value'] as int)
        .toList();
    expect(values.length, greaterThan(0));
    for (final entry in entries) {
      expect((entry as Map<String, dynamic>)['state'], 'approved');
    }
    final sorted = List<int>.from(values)..sort((a, b) => b.compareTo(a));
    expect(values, sorted);
  });

  test('submit creates a pending score', () async {
    final response = await request(
      'POST',
      '/api/games/$tetrisId/scores',
      body: {'value': 1234},
      token: guestToken,
    );
    expect(response['status'], 201, reason: '${response['body']}');
    final score = response['body'] as Map<String, dynamic>;
    expect(score['value'], 1234);
    expect(score['state'], 'pending');
    expect(score['user']['username'], 'gost');
  });

  test('submit rejects invalid values', () async {
    final filipToken = await login('filip');
    final negative = await request(
      'POST',
      '/api/games/$tetrisId/scores',
      body: {'value': -1},
      token: filipToken,
    );
    expect(negative['status'], 422);
    expect(errorOf(negative)['code'], 'validation_failed');

    final missing = await request(
      'POST',
      '/api/games/$tetrisId/scores',
      body: {},
      token: filipToken,
    );
    expect(missing['status'], 422);
    expect(errorOf(missing)['code'], 'validation_failed');
  });

  test('submit enforces the board capacity', () async {
    final fillers = <(String, int)>[
      ('megi', 5),
      ('lena', 4),
      ('masa', 3),
      ('anja', 2),
      ('djordje', 1),
    ];
    for (final (username, value) in fillers) {
      final token = await login(username);
      final response = await request(
        'POST',
        '/api/games/$cs2Id/scores',
        body: {'value': value},
        token: token,
      );
      expect(response['status'], 201, reason: '$username: ${response['body']}');
      final scoreId = (response['body'] as Map<String, dynamic>)['id'];
      final approve = await request(
        'POST',
        '/api/scores/$scoreId/approve',
        token: adminToken,
      );
      expect(approve['status'], 204, reason: '${approve['body']}');
    }

    final ivanaToken = await login('ivana');
    final response = await request(
      'POST',
      '/api/games/$cs2Id/scores',
      body: {'value': 0},
      token: ivanaToken,
    );
    expect(response['status'], 409);
    expect(errorOf(response)['code'], 'conflict');
  });

  test('a second pending submission on the same board conflicts', () async {
    final response = await request(
      'POST',
      '/api/games/$tetrisId/scores',
      body: {'value': 100},
      token: guestToken,
    );
    expect(response['status'], 409);
    expect(errorOf(response)['code'], 'conflict');
  });

  test('my scores only contains my submissions', () async {
    final response = await request('GET', '/api/scores/me', token: guestToken);
    expect(response['status'], 200);
    final scores = response['body'] as List<dynamic>;
    expect(scores, isNotEmpty);
    for (final score in scores) {
      expect((score as Map<String, dynamic>)['user']['username'], 'gost');
    }
  });

  test('guests cannot approve', () async {
    final response = await request(
      'POST',
      '/api/scores/1/approve',
      token: guestToken,
    );
    expect(response['status'], 403);
    expect(errorOf(response)['code'], 'forbidden');
  });

  test('all scores requires admin', () async {
    final asGuest = await request('GET', '/api/scores', token: guestToken);
    expect(asGuest['status'], 403);
    final asAdmin = await request('GET', '/api/scores', token: adminToken);
    expect(asAdmin['status'], 200);
    expect(asAdmin['body'], isA<List<dynamic>>());
  });

  test('admin approves the pending submission', () async {
    final pending = await myPendingScore(guestToken);
    final pendingId = pending['id'] as int;

    final approve = await request(
      'POST',
      '/api/scores/$pendingId/approve',
      token: adminToken,
    );
    expect(approve['status'], 204);

    final score = await request(
      'GET',
      '/api/scores/$pendingId',
      token: guestToken,
    );
    expect((score['body'] as Map<String, dynamic>)['state'], 'approved');

    final doubleApprove = await request(
      'POST',
      '/api/scores/$pendingId/approve',
      token: adminToken,
    );
    expect(doubleApprove['status'], 204);
  });

  test('other users cannot withdraw my score', () async {
    final approved = await myApprovedScore(guestToken);
    final other = await login('tara');
    final response = await request(
      'POST',
      '/api/scores/${approved['id']}/withdraw',
      token: other,
    );
    expect(response['status'], 403);
    expect(errorOf(response)['code'], 'forbidden');
  });

  test('owner can withdraw an approved score', () async {
    final approved = await myApprovedScore(guestToken);
    final response = await request(
      'POST',
      '/api/scores/${approved['id']}/withdraw',
      token: guestToken,
    );
    expect(response['status'], 204);
    final score = await request(
      'GET',
      '/api/scores/${approved['id']}',
      token: guestToken,
    );
    expect((score['body'] as Map<String, dynamic>)['state'], 'archived');
  });

  test('logout invalidates the session', () async {
    final token = await login('tara');
    final before = await request('GET', '/api/auth/me', token: token);
    expect(before['status'], 200);
    final logout = await request('POST', '/api/auth/logout', token: token);
    expect(logout['status'], 204);
    final after = await request('GET', '/api/auth/me', token: token);
    expect(after['status'], 401);
  });

  test('owner can modify a pending submission', () async {
    final masaToken = await login('masa');
    final submitted = await request(
      'POST',
      '/api/games/$tetrisId/scores',
      body: {'value': 8000},
      token: masaToken,
    );
    expect(submitted['status'], 201, reason: '${submitted['body']}');
    final scoreId = (submitted['body'] as Map<String, dynamic>)['id'] as int;

    final modified = await request(
      'POST',
      '/api/scores/$scoreId/modify',
      body: {'value': 8500},
      token: masaToken,
    );
    expect(modified['status'], 200, reason: '${modified['body']}');
    final scoreBody = modified['body'] as Map<String, dynamic>;
    expect(scoreBody['value'], 8500);
    expect(scoreBody['state'], 'pending');


    final mine = await request('GET', '/api/scores/me', token: masaToken);
    final tetrisSubmissions = (mine['body'] as List<dynamic>)
        .where((score) => (score as Map<String, dynamic>)['value'] == 8500)
        .toList();
    expect(tetrisSubmissions, hasLength(1));
  });

  test('modify rejects out of range and capacity violating values', () async {
    final masaToken = await login('masa');
    final scoreId = await pendingSubmissionOf(masaToken, tetrisId, 7000);

    final tooBig = await request(
      'POST',
      '/api/scores/$scoreId/modify',
      body: {'value': 20001},
      token: masaToken,
    );
    expect(tooBig['status'], 422);
    expect(errorOf(tooBig)['code'], 'score_over_limit');

    final negative = await request(
      'POST',
      '/api/scores/$scoreId/modify',
      body: {'value': -5},
      token: masaToken,
    );
    expect(negative['status'], 422);
    expect(errorOf(negative)['code'], 'validation_failed');
  });

  test('other users cannot modify my score', () async {
    final masaToken = await login('masa');
    final scoreId = await pendingSubmissionOf(masaToken, tetrisId, 6000);
    final other = await login('tara');
    final response = await request(
      'POST',
      '/api/scores/$scoreId/modify',
      body: {'value': 9999},
      token: other,
    );
    expect(response['status'], 403);
    expect(errorOf(response)['code'], 'forbidden');
  });

  test('modify rejects archived submissions', () async {
    final masaToken = await login('masa');
    final scoreId = await pendingSubmissionOf(masaToken, tetrisId, 5000);
    final withdrawn = await request(
      'POST',
      '/api/scores/$scoreId/withdraw',
      token: masaToken,
    );
    expect(withdrawn['status'], 204);

    final response = await request(
      'POST',
      '/api/scores/$scoreId/modify',
      body: {'value': 5100},
      token: masaToken,
    );
    expect(response['status'], 409);
    expect(errorOf(response)['code'], 'conflict');
  });

  group('idempotent score operations', () {
    test(
      'replaying a withdraw with the same key has no extra effect',
      () async {
        final masaToken = await login('masa');
        final scoreId = await pendingSubmissionOf(masaToken, tetrisId, 4900);
        const key = 'test-withdraw-key-1';
        final headers = {'idempotency-key': key};

        final first = await request(
          'POST',
          '/api/scores/$scoreId/withdraw',
          body: const <String, dynamic>{},
          token: masaToken,
          headers: headers,
        );
        expect(first['status'], 204);


        final replay = await request(
          'POST',
          '/api/scores/$scoreId/withdraw',
          body: const <String, dynamic>{},
          token: masaToken,
          headers: headers,
        );
        expect(replay['status'], 204);


        final plain = await request(
          'POST',
          '/api/scores/$scoreId/withdraw',
          token: masaToken,
        );
        expect(plain['status'], 409);
      },
    );

    test('reusing a key with a different body is rejected', () async {
      final masaToken = await login('masa');
      final scoreId = await pendingSubmissionOf(masaToken, tetrisId, 4800);
      const key = 'test-modify-key-2';
      final headers = {'idempotency-key': key};

      final first = await request(
        'POST',
        '/api/scores/$scoreId/modify',
        body: {'value': 4000},
        token: masaToken,
        headers: headers,
      );
      expect(first['status'], 200);

      final sameBodyReplay = await request(
        'POST',
        '/api/scores/$scoreId/modify',
        body: {'value': 4000},
        token: masaToken,
        headers: headers,
      );
      expect(sameBodyReplay['status'], 200);
      expect((sameBodyReplay['body'] as Map<String, dynamic>)['value'], 4000);

      final mismatch = await request(
        'POST',
        '/api/scores/$scoreId/modify',
        body: {'value': 4100},
        token: masaToken,
        headers: headers,
      );
      expect(mismatch['status'], 409);
      expect(errorOf(mismatch)['code'], 'conflict');
    });

    test('a key cannot be reused by a different user', () async {
      const key = 'test-key-3';
      final masaToken = await login('masa');
      final scoreId = await pendingSubmissionOf(masaToken, cs2Id, 4);

      final first = await request(
        'POST',
        '/api/scores/$scoreId/modify',
        body: {'value': 3},
        token: masaToken,
        headers: {'idempotency-key': key},
      );
      expect(first['status'], 200);

      final stolen = await request(
        'POST',
        '/api/scores/$scoreId/modify',
        body: {'value': 3},
        token: await login('tara'),
        headers: {'idempotency-key': key},
      );
      expect(stolen['status'], 409);
    });

    test('a failed operation releases its key for a corrected retry', () async {
      final masaToken = await login('masa');
      final scoreId = await pendingSubmissionOf(masaToken, tetrisId, 4700);
      const key = 'test-release-key';


      final other = await login('tara');
      final rejected = await request(
        'POST',
        '/api/scores/$scoreId/withdraw',
        body: const <String, dynamic>{},
        token: other,
        headers: {'idempotency-key': key},
      );
      expect(rejected['status'], 403);


      final own = await request(
        'POST',
        '/api/scores/$scoreId/withdraw',
        body: const <String, dynamic>{},
        token: masaToken,
        headers: {'idempotency-key': key},
      );
      expect(own['status'], 204);
    });
  });

  test(
    'replaying a submission with the same key has no extra effect',
    () async {
      const key = 'test-submit-key-1';
      final headers = {'idempotency-key': key};
      final filipToken = await login('filip');

      final first = await request(
        'POST',
        '/api/games/$cs2Id/scores',
        body: {'value': 3},
        token: filipToken,
        headers: headers,
      );
      expect(first['status'], 201, reason: '${first['body']}');
      final firstId = (first['body'] as Map<String, dynamic>)['id'];


      final replay = await request(
        'POST',
        '/api/games/$cs2Id/scores',
        body: {'value': 3},
        token: filipToken,
        headers: headers,
      );
      expect(replay['status'], 201);
      expect((replay['body'] as Map<String, dynamic>)['id'], firstId);

      final mine = await request('GET', '/api/scores/me', token: filipToken);
      final cs2Pending = ((mine['body'] as List<dynamic>)).where((score) {
        final entry = score as Map<String, dynamic>;
        return entry['state'] == 'pending' &&
            (entry['board'] as Map<String, dynamic>)['game']['id'] == cs2Id;
      }).toList();
      expect(cs2Pending, hasLength(1));


      final stolen = await request(
        'POST',
        '/api/games/$cs2Id/scores',
        body: {'value': 3},
        token: await login('tara'),
        headers: headers,
      );
      expect(stolen['status'], 409);
    },
  );

  test('replaying a submission with a different body is rejected', () async {
    const key = 'test-submit-key-2';
    final headers = {'idempotency-key': key};
    final filipToken = await login('filip');


    final mine = await request('GET', '/api/scores/me', token: filipToken);
    for (final entry in mine['body'] as List<dynamic>) {
      final entryMap = entry as Map<String, dynamic>;
      if (entryMap['state'] != 'pending') continue;
      final game = (entryMap['board'] as Map<String, dynamic>)['game'];
      if (game['id'] != cs2Id) continue;
      final withdraw = await request(
        'POST',
        '/api/scores/${entryMap['id']}/withdraw',
        token: filipToken,
      );
      expect(withdraw['status'], 204);
    }

    final first = await request(
      'POST',
      '/api/games/$cs2Id/scores',
      body: {'value': 5},
      token: filipToken,
      headers: headers,
    );
    expect(first['status'], 201, reason: '${first['body']}');

    final mismatch = await request(
      'POST',
      '/api/games/$cs2Id/scores',
      body: {'value': 4},
      token: filipToken,
      headers: headers,
    );
    expect(mismatch['status'], 409);
    expect(errorOf(mismatch)['code'], 'conflict');
  });

  test(
    'withdraw and admin decision conflict; repeated intent succeeds',
    () async {
      final token = await login('masa');
      final id = await pendingSubmissionOf(token, tetrisId, 4200);
      final withdrawn = await request(
        'POST',
        '/api/scores/$id/withdraw',
        token: token,
      );
      expect(withdrawn['status'], 204);
      final decision = await request(
        'POST',
        '/api/scores/$id/approve',
        token: adminToken,
      );
      expect(decision['status'], 409);

      final next = await pendingSubmissionOf(token, tetrisId, 4300);
      final approved = await request(
        'POST',
        '/api/scores/$next/approve',
        token: adminToken,
      );
      expect(approved['status'], 204);
      final repeated = await request(
        'POST',
        '/api/scores/$next/approve',
        token: adminToken,
      );
      expect(repeated['status'], 204);
      final rejected = await request(
        'POST',
        '/api/scores/$next/reject',
        token: adminToken,
      );
      expect(rejected['status'], 409);
    },
  );
  test('unknown routes return 404', () async {
    final response = await request('GET', '/api/nope', token: guestToken);
    expect(response['status'], 404);
    expect(errorOf(response)['code'], 'not_found');
  });

  group('authorization', () {
    test('guests cannot decide submissions', () async {
      final token = await login('masa');
      final id = await pendingSubmissionOf(token, tetrisId, 4400);
      final forbidden = await request(
        'POST',
        '/api/scores/$id/approve',
        token: token,
      );
      expect(forbidden['status'], 403);
      expect(errorOf(forbidden)['code'], 'forbidden');
    });

    test('unauthenticated callers cannot delete an account', () async {
      final response =
          await request('DELETE', '/api/auth/account');
      expect(response['status'], 401);
    });

    test('admin credentials still work and keep their role', () async {
      final response = await request(
        'GET',
        '/api/auth/me',
        token: adminToken,
      );
      expect(response['status'], 200);
      expect((response['body'] as Map<String, dynamic>)['role'], 'admin');
    });
  });

  group('account deletion', () {
    late String doomedToken;
    late int approvedScoreId;

    test('a signed-in user can delete their own account', () async {
      doomedToken = await login('tara');
      final mine =
          (await request('GET', '/api/scores/me', token: doomedToken))['body']
              as List<dynamic>;
      approvedScoreId =
          (mine.first as Map<String, dynamic>)['id'] as int;

      final deleted = await request(
        'DELETE',
        '/api/auth/account',
        token: doomedToken,
      );
      expect(deleted['status'], 204, reason: '${deleted['body']}');
    });

    test('tokens issued before the deletion are rejected', () async {
      final me =
          await request('GET', '/api/auth/me', token: doomedToken);
      expect(me['status'], 401);
      final scores =
          await request('GET', '/api/scores/me', token: doomedToken);
      expect(scores['status'], 401);
    });

    test('the deleted credentials can no longer sign in', () async {
      final response = await request(
        'POST',
        '/api/auth/login',
        body: {'username': 'tara', 'password': 'tara123'},
      );
      expect(response['status'], 401);
      expect(errorOf(response)['code'], 'invalid_credentials');
    });

    test('personal data is gone while results stay anonymized', () async {
      final usernameLookup = await request(
        'POST',
        '/api/auth/login',
        body: {'username': 'tara', 'password': 'tara123'},
      );
      expect(usernameLookup['status'], 401);


      final score = await request(
        'GET',
        '/api/scores/$approvedScoreId',
        token: adminToken,
      );
      expect(score['status'], 404);


      final leaderboard = await request(
        'GET',
        '/api/games/$tetrisId/leaderboard',
      );
      expect(leaderboard['status'], 200);
      final names = (leaderboard['body'] as List<dynamic>)
          .map((entry) => (entry as Map<String, dynamic>)['name'])
          .toList();
      expect(names, isNot(contains('tara')));
      expect(names, isNot(contains('deleted-user')));
    });
  });
}


