import 'package:domain/domain.dart';

import 'offline_store.dart';


class SessionManager implements AuthRepository {
  SessionManager(this._inner, {required OfflineScoreboardStore store})
      : _store = store;

  final AuthRepository _inner;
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

    await _store.clearUserData();
  }

  @override
  Future<void> deleteAccount() async {
    await _inner.deleteAccount();
    _currentUser = null;
    await _store.setUser(null);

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
