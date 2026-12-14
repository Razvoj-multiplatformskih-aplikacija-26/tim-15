import 'package:domain/domain.dart';
import 'package:flutter/material.dart';

import '../local/offline_scope.dart';

/// Shows the connection status, the last successful synchronization time and
/// the number of queued operations waiting to be synchronized.
class SyncStatusChip extends StatelessWidget {
  const SyncStatusChip({super.key});

  @override
  Widget build(BuildContext context) {
    final offline = OfflineScope.of(context);
    if (offline == null) return const SizedBox.shrink();

    return StreamBuilder<SyncStatus>(
      stream: offline.watchSyncStatus(),
      builder: (context, statusSnapshot) {
        final status = statusSnapshot.data;
        final online = status?.online ?? false;
        final lastSyncedAt = status?.lastSyncedAt;
        final syncing = status?.syncing ?? false;

        return StreamBuilder<List<PendingOperation>>(
          stream: offline.watchMyPending(),
          builder: (context, pendingSnapshot) {
            final pendingCount = pendingSnapshot.data?.length ?? 0;

            final tooltipParts = <String>[
              online ? 'Connected' : 'Offline',
              if (lastSyncedAt != null)
                'Last sync: ${_formatTime(lastSyncedAt)}'
              else
                'Never synchronized',
              if (pendingCount > 0)
                '$pendingCount change(s) waiting to sync',
            ];

            return Padding(
              padding: const EdgeInsets.only(right: 4),
              child: Tooltip(
                message: tooltipParts.join('\n'),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      syncing
                          ? Icons.sync
                          : (online ? Icons.cloud_done : Icons.cloud_off),
                      size: 18,
                      color: online
                          ? Theme.of(context).colorScheme.primary
                          : Theme.of(context).colorScheme.error,
                    ),
                    if (pendingCount > 0)
                      Padding(
                        padding: const EdgeInsets.only(left: 2),
                        child: Badge(
                          label: Text('$pendingCount'),
                          child: const Icon(Icons.pending_outlined, size: 16),
                        ),
                      ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  String _formatTime(DateTime time) {
    final local = time.toLocal();
    final now = DateTime.now();
    final sameDay = local.year == now.year &&
        local.month == now.month &&
        local.day == now.day;
    final hh = local.hour.toString().padLeft(2, '0');
    final mm = local.minute.toString().padLeft(2, '0');
    return sameDay ? '$hh:$mm' : '${local.day}.${local.month}. $hh:$mm';
  }
}

/// Small badge shown on entries that still have a queued change.
class PendingSyncBadge extends StatelessWidget {
  const PendingSyncBadge({super.key, required this.scoreId});

  final int scoreId;

  @override
  Widget build(BuildContext context) {
    final offline = OfflineScope.of(context);
    if (offline == null) return const SizedBox.shrink();

    return StreamBuilder<List<PendingOperation>>(
      stream: offline.watchMyPending(),
      builder: (context, snapshot) {
        final hasPending = (snapshot.data ?? const <PendingOperation>[])
            .any((operation) => operation.scoreId == scoreId);
        if (!hasPending) return const SizedBox.shrink();
        return const Chip(
          visualDensity: VisualDensity.compact,
          label: Text('Waiting to sync'),
          backgroundColor: Color(0x33FFA726),
        );
      },
    );
  }
}