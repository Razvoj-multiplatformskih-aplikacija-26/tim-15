import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:scoreboard_api_client/scoreboard_api_client.dart';

/// Securely persists the last authenticated identity (user + session token)
/// so the mobile app can start offline with the previously signed-in user.
final class SecureUserCache implements CachedUserStore {
  SecureUserCache({FlutterSecureStorage? storage})
      : _storage = storage ??
            const FlutterSecureStorage(
              aOptions: AndroidOptions(
                resetOnError: true,
                migrateWithBackup: true,
              ),
              webOptions: WebOptions(dbName: 'scoreboard_session'),
            );

  final FlutterSecureStorage _storage;

  static const _userKey = 'scoreboard.cached_user';

  @override
  Future<String?> readUserJson() => _storage.read(key: _userKey);

  @override
  Future<void> writeUserJson(String userJson, String token) =>
      _storage.write(key: _userKey, value: userJson);

  @override
  Future<void> clear() => _storage.delete(key: _userKey);
}