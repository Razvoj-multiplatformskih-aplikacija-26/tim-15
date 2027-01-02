import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../widgets/delete_account_dialog.dart';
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

              if (state is! AuthLoggedIn &&
                  state is! AuthDeleteLoading &&
                  state is! AuthDeleteError) {
                return const SizedBox.shrink();
              }
              final username =
                  state is AuthLoggedIn ? state.user.username : '';
              return Row(
                children: [
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: Text(
                      username,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ),
                  PopupMenuButton<String>(
                    key: const Key('account-menu'),
                    tooltip: 'Account',
                    icon: const Icon(Icons.account_circle_outlined),
                    onSelected: (value) {
                      if (value == 'sign-out') {
                        context.read<AuthBloc>().add(const AuthLogout());
                      } else if (value == 'delete-account') {
                        showDeleteAccountDialog(context);
                      }
                    },
                    itemBuilder: (context) => const [
                      PopupMenuItem(
                        value: 'sign-out',
                        child: ListTile(
                          leading: Icon(Icons.logout),
                          title: Text('Sign out'),
                          contentPadding: EdgeInsets.zero,
                        ),
                      ),
                      PopupMenuItem(
                        value: 'delete-account',
                        child: ListTile(
                          leading: Icon(Icons.delete_outline),
                          title: Text('Delete account'),
                          contentPadding: EdgeInsets.zero,
                        ),
                      ),
                    ],
                  ),
                ],
              );
            },
          ),
        ],
      ),
      body: BlocListener<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is AuthDeleteError) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(SnackBar(content: Text(state.message)));
          }
        },
        child: Column(
          children: [
            const SyncStatusChip(),
            const _RefreshNotice(),
            Expanded(child: shell),
          ],
        ),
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
