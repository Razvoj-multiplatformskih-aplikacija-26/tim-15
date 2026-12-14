import 'dart:async';

import 'package:scoreboard_api_client/scoreboard_api_client.dart';

/// Monitors whether the server is reachable.
///
/// The web backoffice is online-only; this stream only feeds a banner that
/// informs administrators when the connection is lost.
class BackofficeConnectivity {
  BackofficeConnectivity(
    this._client, {
    Duration interval = const Duration(seconds: 10),
  }) : _interval = interval;

  final ScoreboardApiClient _client;
  final Duration _interval;

  final _controller = StreamController<bool>.broadcast();
  Timer? _timer;
  bool _online = true;

  Stream<bool> get stream => _controller.stream;

  bool get isOnline => _online;

  void start() {
    _probe();
    _timer ??= Timer.periodic(_interval, (_) => _probe());
  }

  Future<void> stop() async {
    _timer?.cancel();
    _timer = null;
    await _controller.close();
  }

  Future<void> _probe() async {
    final online = await _probeOnce();
    if (online == _online) return;
    _online = online;
    if (!_controller.isClosed) _controller.add(online);
  }

  Future<bool> _probeOnce() async {
    try {
      await _client.health();
      return true;
    } on Object {
      return false;
    }
  }
}