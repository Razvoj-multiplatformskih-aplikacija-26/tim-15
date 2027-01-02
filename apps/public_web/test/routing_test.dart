import 'package:public_web/public_web.dart';
import 'package:test/test.dart';

const _empty = SiteData(games: [], unavailable: false);

void main() {
  group('normalize', () {
    test('removes the trailing slash except for the root', () {
      expect(SiteRouter.normalize('/'), '/');
      expect(SiteRouter.normalize('/games/'), '/games');
      expect(SiteRouter.normalize('/privacy/'), '/privacy');
      expect(SiteRouter.normalize(''), '/');
    });
  });

  group('pageFor', () {
    test('maps the known paths', () {
      expect(SiteRouter.pageFor('/', _empty), isA<HomePage>());
      expect(SiteRouter.pageFor('/games', _empty), isA<GamesPage>());
      expect(SiteRouter.pageFor('/privacy', _empty), isA<PrivacyPage>());
      expect(
        SiteRouter.pageFor('/account-deletion', _empty),
        isA<AccountDeletionPage>(),
      );
    });

    test('maps game detail paths', () {
      final data = SiteData(
        games: SiteData.fallbackGames(),
        unavailable: false,
      );
      expect(SiteRouter.pageFor('/games/1', data), isA<GameDetailPage>());
      expect(SiteRouter.pageFor('/games/1/', data), isA<GameDetailPage>());
    });

    test('unknown paths have no page and are answered with 404', () {
      expect(SiteRouter.pageFor('/nope', _empty), isNull);
      expect(SiteRouter.pageFor('/games/nope', _empty), isNull);
      expect(SiteRouter.pageFor('/games/99999', _empty), isNull);

      expect(SiteRouter.pageFor('/games/', _empty), isA<GamesPage>());
    });
  });

  group('SiteData fallback', () {
    test('stays readable when the API is unreachable', () async {

      final api = SiteApi(
        'http://127.0.0.1:1',
        timeout: const Duration(milliseconds: 300),
      );
      final data = await SiteData.load(api);
      expect(data.unavailable, isTrue);
      expect(data.games, isNotEmpty);
      expect(data.gameById(1)?.game.name, 'Tetris');
    });
  });
}
