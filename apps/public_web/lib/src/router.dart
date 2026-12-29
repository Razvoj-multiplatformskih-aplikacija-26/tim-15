import 'package:jaspr/jaspr.dart';

import 'pages.dart';
import 'site.dart';

abstract final class SiteRouter {
  static final _gameDetail = RegExp(r'^/games/(\d+)$');

  static String normalize(String path) {
    var normalized = path.isEmpty ? '/' : path;
    if (normalized.length > 1 && normalized.endsWith('/')) {
      normalized = normalized.substring(0, normalized.length - 1);
    }
    return normalized;
  }

  static Component? pageFor(String rawPath, SiteData data) {
    final path = normalize(rawPath);
    switch (path) {
      case '/':
        return HomePage(data: data);
      case '/games':
        return GamesPage(data: data);
      case '/privacy':
        return const PrivacyPage();
      case '/account-deletion':
        return const AccountDeletionPage();
    }
    final detail = _gameDetail.firstMatch(path);
    if (detail != null) {
      final id = int.parse(detail.group(1)!);
      final entry = data.gameById(id);
      if (entry != null) {
        return GameDetailPage(entry: entry, data: data);
      }
    }
    return null;
  }
}
