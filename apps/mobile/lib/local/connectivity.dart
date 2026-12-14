import 'dart:async';

/// Reports whether the server is currently reachable.
///
/// Production uses a cheap health-endpoint probe; tests provide a scripted
/// checker.
abstract interface class ConnectivityChecker {
  Future<bool> isOnline();
}

/// Polls [probe] (the server health endpoint) to derive connectivity.
class HealthProbeConnectivity implements ConnectivityChecker {
  HealthProbeConnectivity(this._probe);

  final Future<bool> Function() _probe;

  @override
  Future<bool> isOnline() => _probe();
}

/// Connectivity whose state can be flipped by hand in tests.
class ScriptedConnectivity implements ConnectivityChecker {
  ScriptedConnectivity(this._online);

  bool _online;

  @override
  Future<bool> isOnline() async => _online;

  set online(bool value) => _online = value;
}