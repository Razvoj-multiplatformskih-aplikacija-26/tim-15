import 'package:scoreboard_shared/scoreboard_shared.dart';
import 'package:test/test.dart';

void main() {
  group('pluralize', () {
    test('selects the one form', () {
      expect(
        pluralize(1, one: 'igrica', few: 'igrice', many: 'igrica'),
        'igrica',
      );
      expect(
        pluralize(101, one: 'igrica', few: 'igrice', many: 'igrica'),
        'igrica',
      );
      expect(
        pluralize(21, one: 'igrica', few: 'igrice', many: 'igrica'),
        'igrica',
      );
    });

    test('selects the few form', () {
      expect(
        pluralize(2, one: 'igrica', few: 'igrice', many: 'igrica'),
        'igrice',
      );
      expect(
        pluralize(24, one: 'igrica', few: 'igrice', many: 'igrica'),
        'igrice',
      );
      expect(
        pluralize(102, one: 'igrica', few: 'igrice', many: 'igrica'),
        'igrice',
      );
    });

    test('selects the many form', () {
      expect(
        pluralize(5, one: 'igrica', few: 'igrice', many: 'igrica'),
        'igrica',
      );
      expect(
        pluralize(11, one: 'igrica', few: 'igrice', many: 'igrica'),
        'igrica',
      );
      expect(
        pluralize(112, one: 'igrica', few: 'igrice', many: 'igrica'),
        'igrica',
      );
      expect(
        pluralize(0, one: 'igrica', few: 'igrice', many: 'igrica'),
        'igrica',
      );
    });
  });

  group('Serbian dates', () {
    test('formatDate uses the Serbian month names', () {
      expect(formatDate(DateTime(2025, 1, 5)), '5. januar 2025.');
      expect(formatDate(DateTime(2024, 12, 29)), '29. decembar 2024.');
    });

    test('formatTime zero-pads hours and minutes', () {
      expect(formatTime(DateTime(2025, 3, 1, 9, 5)), '09:05');
      expect(formatTime(DateTime(2025, 3, 1, 21, 42)), '21:42');
    });

    test('formatDateAndTime combines both', () {
      expect(formatDateAndTime(DateTime(2025, 7, 4, 8, 3)),
          '4. jul 2025. u 08:03');
    });

    test('capitalize handles empty strings', () {
      expect(capitalize('scoreboard'), 'Scoreboard');
      expect(capitalize(''), '');
    });
  });

  group('formatScore', () {
    test('groups thousands with dots', () {
      expect(formatScore(0), '0');
      expect(formatScore(999), '999');
      expect(formatScore(1000), '1.000');
      expect(formatScore(15000), '15.000');
      expect(formatScore(1234567), '1.234.567');
    });

    test('keeps the sign of negative values', () {
      expect(formatScore(-5), '-5');
      expect(formatScore(-15000), '-15.000');
    });
  });

  group('rankOf', () {
    test('ties share the better rank', () {
      expect(rankOf(100, [120, 100, 90]), 2);
      expect(rankOf(120, [120, 100]), 1);
      expect(rankOf(90, [120, 100]), 3);
      expect(rankOf(50, <int>[]), 1);
    });
  });

  group('cssColor', () {
    test('converts ARGB tokens to CSS hex colors', () {
      expect(DesignTokens.cssColor(DesignTokens.primaryLight), '#6C3FEF');
      expect(DesignTokens.cssColor(0xFF000000), '#000000');
      expect(DesignTokens.cssColor(0xFFFFFFFF), '#FFFFFF');
    });
  });
}
