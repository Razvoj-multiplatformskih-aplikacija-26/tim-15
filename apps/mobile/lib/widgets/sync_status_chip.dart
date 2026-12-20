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

        return StreamBuilder<List<PendingOperation>>(
          stream: offline.watchMyPending(),
          builder: (context, pendingSnapshot) {
            final pendingCount = pendingSnapshot.data?.length ?? 0;

            return Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Icon(online ? Icons.cloud_done : Icons.cloud_off, size: 18),
                Text(online ? ' Connected' : ' Offline'),
                Text(
                  lastSyncedAt == null
                      ? ' · Never synced'
                      : ' · Sync: ${_formatTime(lastSyncedAt)}',
                ),
                if (pendingCount > 0) Text(' · Pending: $pendingCount'),
              ],
            );
          },
        );
      },
    );
  }

  String _formatTime(DateTime time) {
    final local = time.toLocal();
    final now = DateTime.now();
    final sameDay =
        local.year == now.year &&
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
        final hasPending = (snapshot.data ?? const <PendingOperation>[]).any(
          (operation) => operation.scoreId == scoreId,
        );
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
