import 'package:jaspr/server.dart';
import 'package:jaspr_test/server_test.dart';
import 'package:public_web/public_web.dart';

void main() {
  final fallback = SiteData(
    games: SiteData.fallbackGames(),
    unavailable: false,
  );

  group('server-rendered pages', () {
    testServer('home page lists the games with their leaders', (tester) async {
      tester.pumpComponent(HomePage(data: fallback));
      final response = await tester.request('/');
      expect(response.statusCode, 200);
      final html = response.body;
      expect(html, contains('Games and leaderboards'));
      expect(html, contains('Tetris'));
      expect(html, contains('lena'));
      expect(html, contains('18.000'));
    });

    testServer('every page carries SEO metadata', (tester) async {
      tester.pumpComponent(const PrivacyPage());
      final response = await tester.request('/privacy');
      expect(response.statusCode, 200);
      expect(response.body, contains('<title>Privacy policy - Scoreboard</title>'));
      expect(response.body, contains('name="description"'));
      expect(response.body, contains('og:title'),
          reason: 'Open Graph metadata must be present');
      expect(response.body, contains('rel="canonical"'));
    });

    testServer('navigation marks the current page and offers a skip link',
        (tester) async {
      tester.pumpComponent(GamesPage(data: fallback));
      final response = await tester.request('/games');
      expect(response.statusCode, 200);
      expect(response.body, contains('Skip to main content'));
      expect(response.body, contains('aria-current="page"'));
      expect(response.body, contains('aria-label="Main navigation"'));
    });

    testServer('game detail shows the leaderboard as a table',
        (tester) async {
      final entry = fallback.gameById(1)!;
      tester.pumpComponent(GameDetailPage(entry: entry, data: fallback));
      final response = await tester.request('/games/1');
      expect(response.statusCode, 200);
      expect(response.body, contains('<table'));
      expect(response.body, contains('Tetris leaderboard'));
      expect(response.body, contains('application/ld+json'));
    });

    testServer('the unavailable banner is shown for fallback data',
        (tester) async {
      final unavailable = SiteData(
        games: SiteData.fallbackGames(),
        unavailable: true,
      );
      tester.pumpComponent(HomePage(data: unavailable));
      final response = await tester.request('/');
      expect(response.statusCode, 200);
      expect(response.body, contains('currently unreachable'));
    });
  });

  group('request handling', () {
    setUpAll(Jaspr.initializeApp);

    final offlineApi = SiteApi(
      'http://127.0.0.1:1',
      timeout: const Duration(milliseconds: 300),
    );

    test('unknown paths return a 404 status and the 404 page', () async {
      final handler = createSiteHandler(offlineApi);
      final response =
          await handler(Request('GET', Uri.parse('http://localhost/nope')));
      expect(response.statusCode, 404);
      final body = await response.readAsString();
      expect(body, contains('Page not found'));
      expect(body, contains('404'));
    });

    test('known pages render even when the API is down', () async {
      final handler = createSiteHandler(offlineApi);
      final response =
          await handler(Request('GET', Uri.parse('http://localhost/')));
      expect(response.statusCode, 200);
      final body = await response.readAsString();
      expect(body, contains('currently unreachable'));
      expect(body, contains('Tetris'));
    });

    test('the stylesheet is generated and served', () async {
      final handler = createSiteHandler(offlineApi);
      final response =
          await handler(Request('GET', Uri.parse('http://localhost/styles')));
      expect(response.statusCode, 200);
      expect(response.headers['content-type'], contains('text/css'));
      final body = await response.readAsString();
      expect(body, contains('--primary'));
    });
  });
}
