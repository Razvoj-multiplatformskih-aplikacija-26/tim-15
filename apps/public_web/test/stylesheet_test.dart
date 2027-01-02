import 'package:public_web/public_web.dart';
import 'package:test/test.dart';

void main() {
  test('stylesheet is generated from the shared design tokens', () {
    final css = buildStylesheet();

    expect(css, contains('--primary: #6C3FEF'));
    expect(css, contains('--primary: #CFBCFF'));
    expect(css, contains('#E8DEFF'));
    expect(css, contains('--surface: #F8F7FC'));
    expect(css, contains('--surface: #141218'));
  });

  test('stylesheet supports both theme mechanisms', () {
    final css = buildStylesheet();
    expect(css, contains("@media (prefers-color-scheme: dark)"));
    expect(css, contains(":root[data-theme='dark']"));
    expect(css, contains(":root[data-theme='light']"));
  });

  test('stylesheet contains accessibility support', () {
    final css = buildStylesheet();

    expect(css, contains('a:focus-visible'));
    expect(css, contains('button:focus-visible'));
    expect(css, contains('.skip-link'));

    expect(css, contains('min-height: 44px'));
  });
}
