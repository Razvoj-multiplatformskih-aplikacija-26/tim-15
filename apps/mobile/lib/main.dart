import 'dart:async';

import 'package:domain/domain.dart';
import 'package:flutter/widgets.dart';
import 'package:http/http.dart' as http;
import 'package:scoreboard_api_client/scoreboard_api_client.dart';
import 'package:scoreboard_platform/scoreboard_platform.dart' as platform;
import 'package:scoreboard_system/local/api_operations.dart';
import 'package:scoreboard_system/local/connectivity.dart';
import 'package:scoreboard_system/local/db.dart';
import 'package:scoreboard_system/local/native_feedback.dart';
import 'package:scoreboard_system/local/offline_repository.dart';
import 'package:scoreboard_system/local/offline_store.dart';
import 'package:scoreboard_system/local/session_manager.dart';
import 'package:scoreboard_system/sync/sync_engine.dart';

import 'app.dart';

const String serverUrl = String.fromEnvironment(
  'SERVER_URL',
  defaultValue: 'http://localhost:8080',
);

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  late final AuthBloc auth;

  final tokenStore = platform.SecureTokenStore();
  final userStore = platform.SecureUserCache();
  final client = ScoreboardApiClient(
    http.Client(),
    baseUrl: Uri.parse(serverUrl),
    tokenStore: tokenStore,
    userStore: userStore,
    onUnauthorized: () => auth.add(const AuthSessionExpired()),
  );

  // Offline state: local SQLite cache plus the persistent operation queue.
  final db = AppDatabase.local();
  final store = OfflineScoreboardStore(db);
  final source =
      ApiScoreboardSource(operations: ApiClientOperations(client));
  final connectivity = HealthProbeConnectivity(source.probeHealth);
  final repository = OfflineRepository(
    db: db,
    store: store,
    connectivity: connectivity,
    source: source,
    feedback: const NativeScoreFeedback(),
  );
  final engine = SyncEngine(
    db: db,
    store: store,
    repository: repository,
    connectivity: connectivity,
    source: source,
  );

  final authRepository = SessionManager(
    ServerAuthRepository(client, userStore: userStore),
    db: db,
    store: store,
  );

  auth = AuthBloc(authRepository);

  // Bind the signed-in user to the offline stack whenever the session
  // changes and synchronize immediately; the sync engine only drains the
  // queue of the bound user.
  auth.stream.listen((state) {
    if (state is AuthLoggedIn) {
      repository.setUser(state.user);
      unawaited(engine.syncNow());
    } else if (state is AuthLoggedOut) {
      repository.setUser(null);
    }
  });

  WidgetsBinding.instance.addObserver(_SyncOnResume(engine));
  unawaited(engine.start());
  runApp(
    ScoreboardApp(
      auth: auth,
      repository: repository,
    ),
  );
  WidgetsBinding.instance.addPostFrameCallback((_) {
    auth.add(const AuthRestore());
  });
}

/// Synchronizes the offline cache when the application returns to the
/// foreground - the moment a connection lost while suspended is detected.
class _SyncOnResume with WidgetsBindingObserver {
  _SyncOnResume(this._engine);

  final SyncEngine _engine;

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(_engine.syncNow());
    }
  }
}
