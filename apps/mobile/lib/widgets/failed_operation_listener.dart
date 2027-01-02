import 'dart:async';

import 'package:flutter/material.dart';

import '../local/offline_repository.dart';

class FailedOperationListener extends StatefulWidget {
  const FailedOperationListener({
    super.key,
    required this.repository,
    required this.userId,
    required this.child,
  });

  final OfflineRepository repository;
  final String userId;
  final Widget child;

  @override
  State<FailedOperationListener> createState() =>
      _FailedOperationListenerState();
}

class _FailedOperationListenerState
    extends State<FailedOperationListener> {
  StreamSubscription<List<({String key, String message})>>?
  _subscription;

  bool _showing = false;

  @override
  void initState() {
    super.initState();

    _subscription = widget.repository
        .watchFailedOperations(widget.userId)
        .listen((operations) {
      if (operations.isEmpty || _showing) return;

      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || _showing) return;
        _showFailures();
      });

      WidgetsBinding.instance.ensureVisualUpdate();
    });
  }

  Future<void> _showFailures() async {
    _showing = true;

    final repository = widget.repository;
    final userId = widget.userId;

    try {
      while (mounted) {
        final operations =
        await repository.failedOperations(userId);

        if (!mounted || operations.isEmpty) return;

        final operation = operations.first;

        final confirmed = await showDialog<bool>(
          context: context,
          barrierDismissible: false,
          builder: (dialogContext) => PopScope(
            canPop: false,
            child: AlertDialog(
              title: const Text('Operation rejected'),
              content: Text(operation.message),
              actions: [
                TextButton(
                  onPressed: () =>
                      Navigator.of(dialogContext).pop(true),
                  child: const Text('OK'),
                ),
              ],
            ),
          ),
        );

        if (!mounted || confirmed != true) return;

        await repository.acknowledgeFailedOperation(
          userId,
          operation.key,
        );
      }
    } finally {
      _showing = false;
    }
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
