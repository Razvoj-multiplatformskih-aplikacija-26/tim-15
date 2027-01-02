import 'dart:convert';

import 'package:jaspr/jaspr.dart';
import 'package:scoreboard_shared/scoreboard_shared.dart';

import 'package:jaspr/dom.dart' show RawText;

import 'components/layout.dart';
import 'site.dart';

Component _unavailableBanner() => Component.element(
      tag: 'p',
      classes: 'banner',
      attributes: {'role': 'status'},
      children: [
        Component.text(
          'The Scoreboard API is currently unreachable, so a recent snapshot '
          'of the data is shown instead. Please try again later.',
        ),
      ],
    );

Component _gameCard(GameEntry entry) => Component.element(
      tag: 'li',
      children: [
        Component.element(
          tag: 'a',
          classes: 'game-card',
          attributes: {'href': '/games/${entry.game.id}'},
          children: [
            Component.element(
              tag: 'h2',
              children: [Component.text(entry.game.name)],
            ),
            Component.element(
              tag: 'p',
              classes: 'genre',
              children: [
                Component.text(
                  '${entry.game.genre} - top ${entry.capacity} of max '
                  '${formatScore(entry.maxScore)}',
                ),
              ],
            ),
            if (entry.leaderboard.isNotEmpty)
              Component.element(
                tag: 'p',
                classes: 'top',
                children: [
                  Component.text('Leader: '),
                  Component.element(
                    tag: 'strong',
                    children: [
                      Component.text(
                        '${entry.leaderboard.first.player} '
                        '(${formatScore(entry.leaderboard.first.value)})',
                      ),
                    ],
                  ),
                ],
              )
            else
              Component.element(
                tag: 'p',
                classes: ['top', 'empty-note'].join(' '),
                children: [Component.text('No approved results yet')],
              ),
          ],
        ),
      ],
    );

Component _leaderboardTable(GameEntry entry) => Component.element(
      tag: 'table',
      classes: 'leaderboard',
      children: [
        Component.element(
          tag: 'caption',
          children: [Component.text('${entry.game.name} leaderboard')],
        ),
        Component.element(
          tag: 'thead',
          children: [
            Component.element(
              tag: 'tr',
              children: [
                Component.element(
                  tag: 'th',
                  attributes: {'scope': 'col'},
                  children: [Component.text('#')],
                ),
                Component.element(
                  tag: 'th',
                  attributes: {'scope': 'col'},
                  children: [Component.text('Player')],
                ),
                Component.element(
                  tag: 'th',
                  classes: 'score',
                  attributes: {'scope': 'col'},
                  children: [Component.text('Score')],
                ),
              ],
            ),
          ],
        ),
        if (entry.leaderboard.isEmpty)
          Component.element(
            tag: 'tbody',
            children: [
              Component.element(
                tag: 'tr',
                children: [
                  Component.element(
                    tag: 'td',
                    attributes: {'colspan': '3'},
                    children: [
                      Component.element(
                        tag: 'p',
                        classes: 'empty-note',
                        children: [
                          Component.text(
                            'No approved results on this board yet.',
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ],
          )
        else
          Component.element(
            tag: 'tbody',
            children: [
              for (final row in entry.leaderboard)
                Component.element(
                  tag: 'tr',
                  children: [
                    Component.element(
                      tag: 'td',
                      children: [Component.text('${row.rank}')],
                    ),
                    Component.element(
                      tag: 'td',
                      children: [Component.text(row.player)],
                    ),
                    Component.element(
                      tag: 'td',
                      classes: 'score',
                      children: [Component.text(formatScore(row.value))],
                    ),
                  ],
                ),
            ],
          ),
      ],
    );

class HomePage extends StatelessComponent {
  const HomePage({required this.data, super.key});

  final SiteData data;

  @override
  Component build(BuildContext context) => SiteLayout(
        title: 'Scoreboard - games and leaderboards',
        description:
            'Browse the games of the Scoreboard Management System and see '
            'the top players of every leaderboard without signing in.',
        currentPath: '/',
        content: Component.fragment([
          if (data.unavailable) _unavailableBanner(),
          Component.element(
            tag: 'h1',
            children: [Component.text('Games and leaderboards')],
          ),
          Component.element(
            tag: 'p',
            classes: 'lede',
            children: [
              Component.text(
                'Every game has its own leaderboard. Results are submitted '
                'by players and confirmed by administrators - no account '
                'needed to look around.',
              ),
            ],
          ),
          Component.element(
            tag: 'p',
            children: [
              Component.text(
                '${pluralize(data.games.length, one: 'game', few: 'games', many: 'games')} '
                'and ${pluralize(data.approvedCount, one: 'approved result', few: 'approved results', many: 'approved results')} '
                'so far.',
              ),
            ],
          ),
          Component.element(
            tag: 'ul',
            classes: 'game-grid',
            children: [for (final entry in data.games) _gameCard(entry)],
          ),
        ]),
      );
}

class GamesPage extends StatelessComponent {
  const GamesPage({required this.data, super.key});

  final SiteData data;

  @override
  Component build(BuildContext context) => SiteLayout(
        title: 'Games - Scoreboard',
        description:
            'All games tracked by the Scoreboard Management System with '
            'their board settings and leaders.',
        currentPath: '/games',
        content: Component.fragment([
          if (data.unavailable) _unavailableBanner(),
          Component.element(
            tag: 'h1',
            children: [Component.text('All games')],
          ),
          Component.element(
            tag: 'ul',
            classes: 'game-grid',
            children: [for (final entry in data.games) _gameCard(entry)],
          ),
        ]),
      );
}

class GameDetailPage extends StatelessComponent {
  const GameDetailPage({required this.entry, required this.data, super.key});

  final GameEntry entry;
  final SiteData data;

  @override
  Component build(BuildContext context) {
    final game = entry.game;
    final jsonLd = jsonEncode({
      '@context': 'https://schema.org',
      '@type': 'VideoGameList',
      'name': '${game.name} leaderboard',
      'position': entry.leaderboard
          .map(
            (row) => {
              '@type': 'ListItem',
              'position': row.rank,
              'name': row.player,
            },
          )
          .toList(),
    });
    return SiteLayout(
      title: '${game.name} leaderboard - Scoreboard',
      description:
          'The ${game.name} leaderboard: top ${entry.capacity} results of '
          'the ${game.genre} game ${game.name}.',
      currentPath: '/games/${game.id}',
      content: Component.fragment([
        Document.head(
          children: [
            Component.element(
              tag: 'script',
              attributes: {'type': 'application/ld+json'},
              children: [RawText(jsonLd)],
            ),
          ],
        ),
        if (data.unavailable) _unavailableBanner(),
        Component.element(
          tag: 'p',
          children: [
            Component.element(
              tag: 'a',
              attributes: {'href': '/games'},
              children: [Component.text('All games')],
            ),
          ],
        ),
        Component.element(
          tag: 'h1',
          children: [Component.text(game.name)],
        ),
        Component.element(
          tag: 'dl',
          classes: 'meta-list',
          children: [
            Component.element(
              tag: 'div',
              children: [
                Component.element(
                  tag: 'dt',
                  children: [Component.text('Genre')],
                ),
                Component.element(
                  tag: 'dd',
                  children: [Component.text(game.genre)],
                ),
              ],
            ),
            Component.element(
              tag: 'div',
              children: [
                Component.element(
                  tag: 'dt',
                  children: [Component.text('Released')],
                ),
                Component.element(
                  tag: 'dd',
                  children: [
                    Component.text(
                      game.releaseDate == null
                          ? '-'
                          : formatDate(game.releaseDate!),
                    ),
                  ],
                ),
              ],
            ),
            Component.element(
              tag: 'div',
              children: [
                Component.element(
                  tag: 'dt',
                  children: [Component.text('Maximum score')],
                ),
                Component.element(
                  tag: 'dd',
                  children: [Component.text(formatScore(entry.maxScore))],
                ),
              ],
            ),
            Component.element(
              tag: 'div',
              children: [
                Component.element(
                  tag: 'dt',
                  children: [Component.text('Ranked places')],
                ),
                Component.element(
                  tag: 'dd',
                  children: [Component.text('${entry.capacity}')],
                ),
              ],
            ),
          ],
        ),
        _leaderboardTable(entry),
      ]),
    );
  }
}

class PrivacyPage extends StatelessComponent {
  const PrivacyPage({super.key});

  @override
  Component build(BuildContext context) => SiteLayout(
        title: 'Privacy policy - Scoreboard',
        description:
            'What personal data the Scoreboard Management System stores, '
            'why it is stored and how long it is kept.',
        currentPath: '/privacy',
        content: Component.element(
          tag: 'div',
          classes: 'prose',
          children: [
            Component.element(
              tag: 'h1',
              children: [Component.text('Privacy policy')],
            ),
            Component.element(
              tag: 'p',
              classes: 'lede',
              children: [
                Component.text(
                  'This website and the Scoreboard mobile application are '
                  'demonstration software for a scoreboard management '
                  'system. This page explains what happens to your data.',
                ),
              ],
            ),
            Component.element(
              tag: 'h2',
              children: [Component.text('What we store')],
            ),
            Component.element(
              tag: 'ul',
              children: [
                Component.element(
                  tag: 'li',
                  children: [
                    Component.text(
                      'Account: a username and a bcrypt password hash. '
                      'Passwords are never stored in plain text.',
                    ),
                  ],
                ),
                Component.element(
                  tag: 'li',
                  children: [
                    Component.text(
                      'Submissions: the game, the result value, the state '
                      'of the submission (pending, approved, rejected or '
                      'archived) and timestamps.',
                    ),
                  ],
                ),
                Component.element(
                  tag: 'li',
                  children: [
                    Component.text(
                      'Sessions: an opaque, randomly generated token that '
                      'keeps you signed in. It expires automatically.',
                    ),
                  ],
                ),
              ],
            ),
            Component.element(
              tag: 'h2',
              children: [Component.text('Why we store it')],
            ),
            Component.element(
              tag: 'p',
              children: [
                Component.text(
                  'Only to operate the leaderboards: to know who submitted '
                  'a result, to prevent duplicate or invalid submissions '
                  'and to let administrators confirm or reject them.',
                ),
              ],
            ),
            Component.element(
              tag: 'h2',
              children: [Component.text('Cookies and local storage')],
            ),
            Component.element(
              tag: 'p',
              children: [
                Component.text(
                  'The public website does not use cookies and does not '
                  'track visitors. Your chosen color theme is stored in '
                  'your browser\'s local storage and never leaves your '
                  'device.',
                ),
              ],
            ),
            Component.element(
              tag: 'h2',
              children: [Component.text('Deleting your data')],
            ),
            Component.element(
              tag: 'p',
              children: [
                Component.text(
                  'You can delete your account and all of its personal '
                  'data at any time from the mobile application. See the ',
                ),
                Component.element(
                  tag: 'a',
                  attributes: {'href': '/account-deletion'},
                  children: [Component.text('account deletion guide')],
                ),
                Component.text(' for details.'),
              ],
            ),
          ],
        ),
      );
}

class AccountDeletionPage extends StatelessComponent {
  const AccountDeletionPage({super.key});

  @override
  Component build(BuildContext context) => SiteLayout(
        title: 'Account deletion - Scoreboard',
        description:
            'How to permanently delete your Scoreboard account, what '
            'happens to your data and how to verify the deletion.',
        currentPath: '/account-deletion',
        content: Component.element(
          tag: 'div',
          classes: 'prose',
          children: [
            Component.element(
              tag: 'h1',
              children: [Component.text('Delete your account')],
            ),
            Component.element(
              tag: 'p',
              classes: 'lede',
              children: [
                Component.text(
                  'You can permanently delete your account at any time. '
                  'The deletion is immediate and irreversible.',
                ),
              ],
            ),
            Component.element(
              tag: 'h2',
              children: [Component.text('How to delete your account')],
            ),
            Component.element(
              tag: 'ol',
              children: [
                for (final step in const [
                  'Open the Scoreboard mobile application and sign in.',
                  'Open the account menu in the top right corner.',
                  'Choose "Delete account".',
                  'Read the explanation, tick the confirmation box and '
                      'press "Delete account" once more.',
                ])
                  Component.element(
                    tag: 'li',
                    children: [Component.text(step)],
                  ),
              ],
            ),
            Component.element(
              tag: 'h2',
              children: [Component.text('What happens to your data')],
            ),
            Component.element(
              tag: 'ul',
              children: [
                Component.element(
                  tag: 'li',
                  children: [
                    Component.text(
                      'Your account, username and password hash are '
                      'deleted from the server.',
                    ),
                  ],
                ),
                Component.element(
                  tag: 'li',
                  children: [
                    Component.text(
                      'All session tokens of your account are revoked, so '
                      'every signed-in device is logged out immediately.',
                    ),
                  ],
                ),
                Component.element(
                  tag: 'li',
                  children: [
                    Component.text(
                      'Your submissions are anonymized and archived: they '
                      'no longer show your username and leave all '
                      'leaderboards.',
                    ),
                  ],
                ),
                Component.element(
                  tag: 'li',
                  children: [
                    Component.text(
                      'Signing in with the deleted credentials is '
                      'permanently rejected.',
                    ),
                  ],
                ),
              ],
            ),
            Component.element(
              tag: 'h2',
              children: [Component.text('How to verify the deletion')],
            ),
            Component.element(
              tag: 'ol',
              children: [
                for (final step in const [
                  'Try to sign in with the old credentials - the server '
                      'rejects them with "Wrong username or password".',
                  'Call GET /api/auth/me with an old session token - the '
                      'server answers 401 Unauthorized.',
                ])
                  Component.element(
                    tag: 'li',
                    children: [Component.text(step)],
                  ),
              ],
            ),
          ],
        ),
      );
}

class NotFoundPage extends StatelessComponent {
  const NotFoundPage({required this.requestedPath, super.key});

  final String requestedPath;

  @override
  Component build(BuildContext context) => SiteLayout(
        title: 'Page not found - Scoreboard',
        description: 'The requested page does not exist.',
        currentPath: requestedPath,
        content: Component.element(
          tag: 'div',
          classes: 'not-found',
          children: [
            Component.element(
              tag: 'p',
              classes: 'code',
              children: [Component.text('404')],
            ),
            Component.element(
              tag: 'h1',
              children: [Component.text('Page not found')],
            ),
            Component.element(
              tag: 'p',
              children: [
                Component.text(
                  'The page you were looking for does not exist or was '
                  'moved.',
                ),
              ],
            ),
            Component.element(
              tag: 'p',
              children: [
                Component.element(
                  tag: 'a',
                  attributes: {'href': '/'},
                  children: [Component.text('Back to the home page')],
                ),
              ],
            ),
          ],
        ),
      );
}
