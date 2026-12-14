import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'local/offline_repository.dart';
import 'local/offline_scope.dart';
import 'router.dart';
import 'theme/theme.dart';

class ScoreboardApp extends StatelessWidget {
  const ScoreboardApp({
    super.key,
    required this.auth,
    required this.repository,
  });

  final AuthBloc auth;
  final Repository repository;

  static const locale =
      Locale.fromSubtags(languageCode: 'sr', scriptCode: 'Latn');

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: auth,
      child: Builder(builder: (context) {
        final app = MaterialApp.router(
          title: 'Scoreboard',
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: ThemeMode.system,
          locale: locale,
          supportedLocales: const [locale],
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          routerConfig: createRouter(repository, auth: auth),
        );
        if (repository is OfflineRepository) {
          return OfflineScope(
            offline: repository as OfflineRepository,
            child: app,
          );
        }
        return app;
      }),
    );
  }
}
