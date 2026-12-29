import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:scoreboard_system/main.dart' as app;

const String serverUrl = String.fromEnvironment(
  'SERVER_URL',
  defaultValue: 'http://10.0.2.2:8080',
);

Future<void> waitFor(
  WidgetTester tester,
  Finder finder, {
  required String description,
  Duration timeout = const Duration(seconds: 30),
}) async {
  final deadline = DateTime.now().add(timeout);
  while (DateTime.now().isBefore(deadline)) {
    if (finder.evaluate().isNotEmpty) return;
    await tester.pump(const Duration(milliseconds: 250));
  }
  fail('Timed out after $timeout waiting for $description');
}

Future<void> waitForAbsent(
  WidgetTester tester,
  Finder finder, {
  required String description,
  Duration timeout = const Duration(seconds: 30),
}) async {
  final deadline = DateTime.now().add(timeout);
  while (DateTime.now().isBefore(deadline)) {
    if (finder.evaluate().isEmpty) return;
    await tester.pump(const Duration(milliseconds: 250));
  }
  fail('Timed out after $timeout waiting for $description to disappear');
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('main user journey: sign in, submit, see and withdraw',
      (tester) async {
    await app.startApp(serverUrlOverride: serverUrl);

    await waitFor(tester, find.text('Sign in to continue'),
        description: 'the login screen');

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'filip');
    await tester.enterText(fields.at(1), 'filip123');
    await tester.tap(find.text('Sign in'));

    await waitFor(tester, find.byType(TextField),
        description: 'the games screen with its search field');

    await tester.enterText(find.byType(TextField), 'Tetris');
    await waitFor(tester, find.text('Tetris'),
        description: 'the Tetris search result');
    await tester.tap(find.text('Tetris').first);
    await tester.pump();

    await waitFor(tester, find.text('Leaderboard'),
        description: 'the Tetris leaderboard');
    await waitFor(tester, find.text('lena'),
        description: 'a seeded leaderboard entry');

    await tester.tap(find.text('Add Submission'));
    await waitFor(tester, find.text('Add a result - Tetris'),
        description: 'the submission form');
    final valueField = find.byType(TextFormField);
    await tester.enterText(valueField, '12345');
    await tester.tap(find.text('Save Result'));

    await waitFor(tester,
        find.text('Result is submitted for approval.'),
        description: 'the submission confirmation');

    await tester.tap(find.text('My submisisons'));
    await waitFor(tester, find.text('Withdraw your score'),
        description: 'the pending submission in My submissions');
    expect(find.textContaining('12345'), findsWidgets);

    await tester.tap(find.text('Withdraw your score'));
    await waitFor(tester, find.text('Withdraw Score'),
        description: 'the withdrawal confirmation dialog');
    await tester.tap(find.text('Yes'));

    await waitFor(tester, find.text('The score has been withdrawn.'),
        description: 'the withdrawal confirmation');
    await waitForAbsent(tester, find.text('Withdraw your score'),
        description: 'the withdrawn submission');
  });
}
