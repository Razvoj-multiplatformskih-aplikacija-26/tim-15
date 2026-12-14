import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'connection_monitor.dart';
import 'router.dart';
import 'theme/theme.dart';

class BackofficeApp extends StatelessWidget {
  const BackofficeApp({
    super.key,
    required this.auth,
    required this.repository,
    this.connectivity,
  });

  final AuthBloc auth;
  final Repository repository;

  /// Optional connectivity monitor; when disconnected, a banner informs the
  /// administrator that the backoffice requires a server connection.
  final BackofficeConnectivity? connectivity;

  static const locale =
      Locale.fromSubtags(languageCode: 'sr', scriptCode: 'Latn');

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: auth,
      child: MaterialApp.router(
        title: 'Scoreboard Backoffice',
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
        themeMode: ThemeMode.system,
        locale: locale,
        supportedLocales: const [locale],
        builder: (context, child) {
          final monitor = connectivity;
          if (monitor == null) {
            return child ?? const SizedBox.shrink();
          }
          return StreamBuilder<bool>(
            stream: monitor.stream,
            initialData: monitor.isOnline,
            builder: (context, snapshot) {
              final online = snapshot.data ?? true;
              return Column(
                children: [
                  if (!online)
                    Material(
                      color: Theme.of(context).colorScheme.error,
                      child: SafeArea(
                        bottom: false,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 8),
                          child: Row(
                            mainAxisAlignment:
                                MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.wifi_off,
                                color: Theme.of(context)
                                    .colorScheme
                                    .onError,
                                size: 18,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'You are disconnected. The backoffice '
                                'requires a server connection.',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyMedium
                                    ?.copyWith(
                                      color: Theme.of(context)
                                          .colorScheme
                                          .onError,
                                    ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    Expanded(child: child ?? const SizedBox.shrink()),
                ],
              );
            },
          );
        },
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        routerConfig: createRouter(repository, auth: auth),
      ),
    );
  }
}
