import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../widgets/sync_status_chip.dart';
import '../local/offline_scope.dart';

class HomeShell extends StatelessWidget {
  const HomeShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Scoreboard'),
        actions: [
          Builder(
            builder: (context) {
              final state = context.watch<AuthBloc>().state;
              if (state is! AuthLoggedIn) return const SizedBox.shrink();
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: Row(
                  children: [
                    Text(
                      state.user.username,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    IconButton(
                      tooltip: 'Sign out',
                      icon: const Icon(Icons.logout),
                      onPressed: () =>
                          context.read<AuthBloc>().add(const AuthLogout()),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          const SyncStatusChip(),
          const _RefreshNotice(),
          Expanded(child: shell),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: shell.currentIndex,
        onDestinationSelected: (index) {
          if (index == 1) {
            context.read<MyEntriesBloc>().add(const MyEntriesLoad());
          }
          shell.goBranch(index, initialLocation: index == shell.currentIndex);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.sports_esports_outlined),
            selectedIcon: Icon(Icons.sports_esports),
            label: 'Games',
          ),
          NavigationDestination(
            icon: Icon(Icons.emoji_events_outlined),
            selectedIcon: Icon(Icons.emoji_events),
            label: 'My submisisons',
          ),
        ],
      ),
    );
  }
}

class _RefreshNotice extends StatelessWidget {
  const _RefreshNotice();

  @override
  Widget build(BuildContext context) {
    final offline = OfflineScope.of(context);
    if (offline == null) return const SizedBox.shrink();
    return StreamBuilder<SyncStatus>(
      stream: offline.watchSyncStatus(),
      builder: (context, snapshot) {
        final status = snapshot.data;
        if (status?.refreshError == null) return const SizedBox.shrink();
        return MaterialBanner(
          content: Text(status!.refreshError!),
          actions: [
            TextButton(
              onPressed: status.syncing ? null : offline.retrySync,
              child: const Text('Retry'),
            ),
          ],
        );
      },
    );
  }
}
