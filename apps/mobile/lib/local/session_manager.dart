import 'package:domain/domain.dart';

import 'db.dart';
import 'offline_store.dart';

/// Wraps the server-backed [AuthRepository] and keeps the offline session
/// in sync with the sign-in state:
///
/// - On login, the signed-in user is bound to the local store. The
///   synchronization engine only ever drains the queue of the bound user,
///   so one account can never push another account's queued changes.
/// - On logout, all cached user data (submissions, catalogue, sync metadata)
///   is discarded while the persistent queue is preserved; queued operations
///   are replayed only when their own user signs in again.
class SessionManager implements AuthRepository {
  SessionManager(this._inner, {required AppDatabase db, required OfflineScoreboardStore store})
      : _db = db,
        _store = store;

  final AuthRepository _inner;
  final AppDatabase _db;
  final OfflineScoreboardStore _store;

  User? _currentUser;

  User? get currentUserOrNull => _currentUser;

  @override
  Future<User> login(String username, String password) async {
    final user = await _inner.login(username, password);
    _currentUser = user;
    await _store.setUser(user.id);
    return user;
  }

  @override
  Future<void> logout() async {
    await _inner.logout();
    _currentUser = null;
    await _store.setUser(null);
    // Remove this session's user data but keep the persistent queue so
    // queued operations survive and are replayed by their own user.
    await _store.clearUserData();
  }

  @override
  Future<User?> getSession() async {
    final user = await _inner.getSession();
    if (user != null) {
      _currentUser = user;
      await _store.setUser(user.id);
    }
    return user;
  }
}