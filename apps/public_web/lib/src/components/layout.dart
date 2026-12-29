import 'package:jaspr/dom.dart' show RawText;
import 'package:jaspr/jaspr.dart';

const siteOrigin = 'https://scoreboard.example';

const themeScript = """
(function(){try{var t=localStorage.getItem('scoreboard-theme');if(t==='dark'||t==='light'){document.documentElement.setAttribute('data-theme',t);}}catch(e){}})();
window.sbToggleTheme=function(){var r=document.documentElement,c=r.getAttribute('data-theme');var dark=c!=null?c==='dark':window.matchMedia('(prefers-color-scheme: dark)').matches;var next=dark?'light':'dark';r.setAttribute('data-theme',next);try{localStorage.setItem('scoreboard-theme',next);}catch(e){}};
""";

class SiteLayout extends StatelessComponent {
  const SiteLayout({
    required this.title,
    required this.description,
    required this.currentPath,
    required this.content,
    this.canonicalPath,
    super.key,
  });

  final String title;
  final String description;

  final String currentPath;
  final Component content;

  final String? canonicalPath;

  static const navItems = <({String path, String label})>[
    (path: '/', label: 'Home'),
    (path: '/games', label: 'Games'),
    (path: '/privacy', label: 'Privacy policy'),
    (path: '/account-deletion', label: 'Account deletion'),
  ];

  static bool isActive(String current, String item) =>
      item == '/' ? current == '/' : current == item || current.startsWith('$item/');

  @override
  Component build(BuildContext context) {
    final canonical = canonicalPath ?? currentPath;
    return Component.fragment([
      Document.head(
        title: title,
        meta: {
          'description': description,
          'og:title': title,
          'og:description': description,
          'og:type': 'website',
          'og:site_name': 'Scoreboard',
        },
        children: [
          Component.element(
            tag: 'link',
            attributes: {'rel': 'stylesheet', 'href': '/styles'},
          ),
          Component.element(
            tag: 'link',
            attributes: {'rel': 'canonical', 'href': '$siteOrigin$canonical'},
          ),
          RawText(themeScript),
        ],
      ),
      Component.element(
        tag: 'a',
        classes: 'skip-link',
        attributes: {'href': '#main'},
        children: [Component.text('Skip to main content')],
      ),
      Component.element(
        tag: 'header',
        classes: 'site-header',
        children: [
          Component.element(
            tag: 'div',
            classes: 'container header-row',
            children: [
              Component.element(
                tag: 'a',
                classes: 'brand',
                attributes: {'href': '/'},
                children: [Component.text('Scoreboard')],
              ),
              Component.element(
                tag: 'nav',
                classes: 'site-nav',
                attributes: {'aria-label': 'Main navigation'},
                children: [
                  Component.element(
                    tag: 'ul',
                    children: [
                      for (final item in navItems)
                        Component.element(
                          tag: 'li',
                          children: [
                            Component.element(
                              tag: 'a',
                              attributes: {
                                'href': item.path,
                                if (isActive(currentPath, item.path))
                                  'aria-current': 'page',
                              },
                              children: [Component.text(item.label)],
                            ),
                          ],
                        ),
                    ],
                  ),
                ],
              ),
              Component.element(
                tag: 'button',
                classes: 'theme-toggle',
                attributes: {
                  'type': 'button',
                  'onclick': 'sbToggleTheme()',
                  'aria-label': 'Switch between dark and light theme',
                },
                children: [Component.text('Dark / Light')],
              ),
            ],
          ),
        ],
      ),
      Component.element(
        tag: 'main',
        id: 'main',
        classes: 'container',
        children: [content],
      ),
      Component.element(
        tag: 'footer',
        classes: 'site-footer',
        children: [
          Component.element(
            tag: 'div',
            classes: 'container',
            children: [
              Component.element(
                tag: 'nav',
                attributes: {'aria-label': 'Footer navigation'},
                children: [
                  Component.element(
                    tag: 'ul',
                    children: [
                      for (final item in navItems)
                        Component.element(
                          tag: 'li',
                          children: [
                            Component.element(
                              tag: 'a',
                              attributes: {'href': item.path},
                              children: [Component.text(item.label)],
                            ),
                          ],
                        ),
                    ],
                  ),
                ],
              ),
              Component.element(
                tag: 'p',
                children: [
                  Component.text(
                    'Scoreboard Management System - public results, '
                    'leaderboards and statistics.',
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ]);
  }
}
