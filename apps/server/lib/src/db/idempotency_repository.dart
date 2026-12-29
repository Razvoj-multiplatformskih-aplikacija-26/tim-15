import 'dart:convert';

import 'package:crypto/crypto.dart';

import 'package:server/src/db/database.dart';
import 'package:server/src/http/error_handling.dart';


final class IdempotencyRepository {
  IdempotencyRepository(this._db);

  final Database _db;

  static String hashBody(String rawBody) =>
      sha256.convert(utf8.encode(rawBody)).toString();


  Future<
    ({
      bool applied,
      T? result,
      int? replayedResultId,
      String? responseJson,
      int? responseStatus,
    })
  >
  guard<T>(
    String key,
    String userId,
    String bodyHash,
    Future<T> Function() action, {
    int? Function(T result)? resultId,
    String? Function(T result)? responseJson,
    int? responseStatus,
  }) => _db.tx((session) async {

    final claimed = await session.execute(
      'INSERT INTO idempotency_keys (idempotency_key, user_id, request_hash) '
      'VALUES (\$1, \$2, \$3) ON CONFLICT (idempotency_key) DO NOTHING',
      parameters: [key, userId, bodyHash],
    );
    if (claimed.affectedRows == 1) {
      try {
        final result = await action();
        final createdId = resultId?.call(result);
        if (createdId != null) {
          await session.execute(
            'UPDATE idempotency_keys SET result_id = \$1 '
            'WHERE idempotency_key = \$2',
            parameters: [createdId, key],
          );
        }
        final payload = responseJson?.call(result);
        if (payload != null) {
          await session.execute(
            'UPDATE idempotency_keys SET response_json = \$1, response_status = \$2 '
            'WHERE idempotency_key = \$3',
            parameters: [payload, responseStatus ?? 200, key],
          );
        }
        return (
          applied: true,
          result: result,
          replayedResultId: null,
          responseJson: null,
          responseStatus: null,
        );
      } on Object {

        await session.execute(
          'DELETE FROM idempotency_keys WHERE idempotency_key = \$1',
          parameters: [key],
        );
        rethrow;
      }
    }

    final rows = await session.execute(
      'SELECT user_id, request_hash, result_id, response_json, response_status FROM idempotency_keys '
      'WHERE idempotency_key = \$1',
      parameters: [key],
    );
    if (rows.isEmpty) {

      throw StateError('Idempotency claim disappeared.');
    }
    final row = rows.first.toColumnMap();
    if (row['user_id'].toString() != userId ||
        row['request_hash'] as String != bodyHash) {
      throw const IdempotencyMismatchException();
    }
    return (
      applied: false,
      result: null,
      replayedResultId: row['result_id'] as int?,
      responseJson: row['response_json'] as String?,
      responseStatus: row['response_status'] as int?,
    );
  });


  Future<void> clearUser(int userId) async => _db.pool.execute(
    'DELETE FROM idempotency_keys WHERE user_id = \$1',
    parameters: [userId],
  );
}
