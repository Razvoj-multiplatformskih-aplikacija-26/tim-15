import 'dart:convert';

import 'package:crypto/crypto.dart';

import 'package:server/src/db/database.dart';
import 'package:server/src/http/error_handling.dart';

/// Server-side idempotency for operations replayed by offline clients.
///
/// A key is bound to the requesting user and to the hash of the request
/// body. Replaying the same key with the same body returns the stored
/// outcome without applying the effect again; reusing the key with a
/// different body (or by a different user) is rejected.
final class IdempotencyRepository {
  IdempotencyRepository(this._db);

  final Database _db;

  static String hashBody(String rawBody) =>
      sha256.convert(utf8.encode(rawBody)).toString();

  /// Runs [action] guarded by [key].
  ///
  /// - First use of the key: claims it, runs [action] and returns
  ///   (applied: true, action result).
  /// - Repeated use with an identical body by the same user: returns
  ///   (applied: false, null) so the route can answer with the original,
  ///   safe response without touching the data again.
  /// - The key reused with a different body, or by another user: throws
  ///   [IdempotencyMismatchException].
  Future<({bool applied, T? result})> guard<T>(
    String key,
    String userId,
    String bodyHash,
    Future<T> Function() action,
  ) async {
    // Claim the key; a concurrent/earlier claim means this is a replay.
    final claimed = await _db.pool.execute(
      'INSERT INTO idempotency_keys (idempotency_key, user_id, request_hash) '
      'VALUES (\$1, \$2, \$3) ON CONFLICT (idempotency_key) DO NOTHING',
      parameters: [key, userId, bodyHash],
    );
    if (claimed.affectedRows == 1) {
      try {
        final result = await action();
        return (applied: true, result: result);
      } on Object {
        // The action failed; release the claim so a corrected retry with
        // the same key can still be applied.
        await _db.pool.execute(
          'DELETE FROM idempotency_keys WHERE idempotency_key = \$1',
          parameters: [key],
        );
        rethrow;
      }
    }

    final rows = await _db.pool.execute(
      'SELECT user_id, request_hash FROM idempotency_keys '
      'WHERE idempotency_key = \$1',
      parameters: [key],
    );
    if (rows.isEmpty) {
      // The conflicting claim vanished between insert and read; retry.
      return guard(key, userId, bodyHash, action);
    }
    final row = rows.first.toColumnMap();
    if (row['user_id'].toString() != userId ||
        row['request_hash'] as String != bodyHash) {
      throw const IdempotencyMismatchException();
    }
    return (applied: false, result: null);
  }

  /// Removes claims of a user, e.g. during maintenance.
  Future<void> clearUser(int userId) => _db.pool.execute(
        'DELETE FROM idempotency_keys WHERE user_id = \$1',
        parameters: [userId],
      );
}