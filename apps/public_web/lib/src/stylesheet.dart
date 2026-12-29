import 'package:scoreboard_shared/scoreboard_shared.dart';

String buildStylesheet() {
  final lightVars = _paletteVars(false);
  final darkVars = _paletteVars(true);
  return '''
:root {
$lightVars
}

@media (prefers-color-scheme: dark) {
  :root:not([data-theme='light']) {
$darkVars
  }
}

:root[data-theme='dark'] {
$darkVars
}

:root[data-theme='light'] {
$lightVars
}

* {
  box-sizing: border-box;
}

html {
  color-scheme: light dark;
}

body {
  margin: 0;
  font-family: 'Inter', 'Segoe UI', system-ui, sans-serif;
  background: var(--surface);
  color: var(--on-surface);
  line-height: 1.5;
}

a {
  color: var(--primary);
}

a:hover {
  color: var(--on-primary-container);
}


a:focus-visible,
button:focus-visible {
  outline: 3px solid var(--primary);
  outline-offset: 2px;
  border-radius: 4px;
}

.skip-link {
  position: absolute;
  left: -9999px;
  top: 0;
  background: var(--primary);
  color: var(--on-primary);
  padding: 10px 16px;
  z-index: 10;
  border-radius: 0 0 8px 0;
}

.skip-link:focus {
  left: 0;
}

.container {
  max-width: 960px;
  margin: 0 auto;
  padding: 0 20px;
}

header.site-header {
  background: var(--surface-container);
  border-bottom: 1px solid var(--outline-variant);
}

.header-row {
  display: flex;
  align-items: center;
  gap: 24px;
  flex-wrap: wrap;
  padding: 14px 0;
}

.brand {
  font-weight: 800;
  font-size: 1.2rem;
  letter-spacing: 0.5px;
  text-decoration: none;
  color: var(--on-surface);
}

nav.site-nav ul {
  display: flex;
  gap: 4px;
  list-style: none;
  margin: 0;
  padding: 0;
  flex-wrap: wrap;
}

nav.site-nav a {
  display: inline-block;
  padding: 10px 14px;
  min-height: 44px;
  text-decoration: none;
  color: var(--on-surface-variant);
  border-radius: 10px;
  font-weight: 600;
}

nav.site-nav a:hover {
  background: var(--surface-container-high);
  color: var(--on-surface);
}

nav.site-nav a[aria-current='page'] {
  background: var(--primary-container);
  color: var(--on-primary-container);
}

.theme-toggle {
  margin-left: auto;
  min-height: 44px;
  min-width: 44px;
  padding: 8px 14px;
  border: 1px solid var(--outline);
  border-radius: 12px;
  background: var(--surface-container-lowest);
  color: var(--on-surface);
  font: inherit;
  font-weight: 600;
  cursor: pointer;
}

main {
  padding: 32px 0 56px;
}

h1 {
  font-size: 2rem;
  margin: 0 0 8px;
}

.lede {
  color: var(--on-surface-variant);
  max-width: 60ch;
}

.banner {
  border: 1px solid var(--outline);
  background: var(--tertiary-container);
  color: var(--on-tertiary-container);
  border-radius: 12px;
  padding: 12px 16px;
  margin: 16px 0;
}

.game-grid {
  display: grid;
  grid-template-columns: repeat(auto-fill, minmax(260px, 1fr));
  gap: 16px;
  margin-top: 24px;
  padding: 0;
  list-style: none;
}

.game-card {
  display: block;
  background: var(--surface-container-low);
  border: 1px solid var(--outline-variant);
  border-radius: 16px;
  padding: 18px;
  text-decoration: none;
  color: var(--on-surface);
}

.game-card:hover {
  border-color: var(--primary);
}

.game-card h2,
.game-card h3 {
  margin: 0 0 6px;
  font-size: 1.15rem;
}

.game-card .genre {
  color: var(--on-surface-variant);
  font-size: 0.9rem;
}

.game-card .top {
  margin-top: 12px;
  font-size: 0.95rem;
}

table.leaderboard {
  width: 100%;
  border-collapse: collapse;
  margin-top: 16px;
  background: var(--surface-container-low);
  border-radius: 16px;
  overflow: hidden;
}

table.leaderboard caption {
  text-align: left;
  font-weight: 700;
  padding: 12px 16px;
}

table.leaderboard th,
table.leaderboard td {
  text-align: left;
  padding: 10px 16px;
  border-top: 1px solid var(--outline-variant);
}

table.leaderboard th {
  background: var(--surface-container);
  font-weight: 700;
}

table.leaderboard td.score {
  font-variant-numeric: tabular-nums;
  text-align: right;
}

table.leaderboard th.score {
  text-align: right;
}

.meta-list {
  display: flex;
  gap: 24px;
  flex-wrap: wrap;
  padding: 0;
  margin: 16px 0 0;
  list-style: none;
}

.meta-list dt {
  font-weight: 700;
  font-size: 0.85rem;
  color: var(--on-surface-variant);
}

.meta-list dd {
  margin: 0;
  font-size: 1.05rem;
}

.prose {
  max-width: 70ch;
}

.prose h2 {
  margin-top: 32px;
}

.not-found {
  text-align: center;
  padding: 48px 0;
}

.not-found .code {
  font-size: 4rem;
  font-weight: 800;
  color: var(--primary);
  margin: 0;
}

footer.site-footer {
  border-top: 1px solid var(--outline-variant);
  background: var(--surface-container);
  padding: 20px 0;
  margin-top: 32px;
}

footer.site-footer ul {
  display: flex;
  gap: 20px;
  list-style: none;
  margin: 0;
  padding: 0;
  flex-wrap: wrap;
}

footer.site-footer a {
  color: var(--on-surface-variant);
  display: inline-block;
  padding: 6px 2px;
}

.empty-note {
  color: var(--on-surface-variant);
  font-style: italic;
}
''';
}

String _paletteVars(bool dark) {
  String v(String name, int token) => '  --$name: ${DesignTokens.cssColor(token)};';
  final buffer = <String>[
    v('primary', dark ? DesignTokens.primaryDark : DesignTokens.primaryLight),
    v('on-primary', dark ? DesignTokens.onPrimaryDark : DesignTokens.onPrimaryLight),
    v('primary-container', dark ? DesignTokens.primaryContainerDark : DesignTokens.primaryContainerLight),
    v('on-primary-container', dark ? DesignTokens.onPrimaryContainerDark : DesignTokens.onPrimaryContainerLight),
    v('tertiary-container', dark ? DesignTokens.tertiaryContainerDark : DesignTokens.tertiaryContainerLight),
    v('on-tertiary-container', dark ? DesignTokens.onTertiaryContainerDark : DesignTokens.onTertiaryContainerLight),
    v('surface', dark ? DesignTokens.surfaceDark : DesignTokens.surfaceLight),
    v('on-surface', dark ? DesignTokens.onSurfaceDark : DesignTokens.onSurfaceLight),
    v('surface-container', dark ? DesignTokens.surfaceContainerDark : DesignTokens.surfaceContainerLight),
    v('surface-container-low', dark ? DesignTokens.surfaceContainerLowDark : DesignTokens.surfaceContainerLowLight),
    v('surface-container-high', dark ? DesignTokens.surfaceContainerHighDark : DesignTokens.surfaceContainerHighLight),
    v('surface-container-lowest', dark ? DesignTokens.surfaceContainerLowestDark : DesignTokens.surfaceContainerLowestLight),
    v('on-surface-variant', dark ? DesignTokens.onSurfaceVariantDark : DesignTokens.onSurfaceVariantLight),
    v('outline', dark ? DesignTokens.outlineDark : DesignTokens.outlineLight),
    v('outline-variant', dark ? DesignTokens.outlineVariantDark : DesignTokens.outlineVariantLight),
  ];
  return buffer.join('\n');
}
