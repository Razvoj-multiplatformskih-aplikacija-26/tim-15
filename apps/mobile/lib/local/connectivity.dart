import 'dart:async';


abstract interface class ConnectivityChecker {
  Future<bool> isOnline();
}


class HealthProbeConnectivity implements ConnectivityChecker {
  HealthProbeConnectivity(this._probe);

  final Future<bool> Function() _probe;

  @override
  Future<bool> isOnline() => _probe();
}


class ScriptedConnectivity implements ConnectivityChecker {
  ScriptedConnectivity(this._online);

  bool _online;

  @override
  Future<bool> isOnline() async => _online;

  set online(bool value) => _online = value;
}
