import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geo_master/enums/app_language.dart';
import 'package:geo_master/l10n/app_strings.dart';
import 'package:geo_master/pages/auth_page.dart';
import 'package:geo_master/pages/profile_page.dart';
import 'package:geo_master/pages/reset_password_page.dart';
import 'package:geo_master/services/auth_service.dart';
import 'package:geo_master/services/score_service.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  final l10n = AppStrings.of(AppLanguage.english);
  final requests = <http.Request>[];
  final failures = <String, http.Response>{};

  Future<http.Response> server(http.Request request) async {
    final endpoint = request.url.path.split('/').last;
    requests.add(request);
    if (failures[endpoint] case final failure?) {
      return http.Response(failure.body, failure.statusCode, request: request);
    }
    return switch (endpoint) {
      'email' => http.Response(
        '{"user":{"id":"u","email":"a@b.c","name":"Marie"},"token":"t"}',
        200,
      ),
      'token' || 'anonymous' => http.Response('{"token":"x"}', 200),
      'delete_my_account' => http.Response('', 204, request: request),
      'list-accounts' ||
      'best_scores' ||
      'score_history' => http.Response('[]', 200, request: request),
      _ => http.Response('{"status":true}', 200),
    };
  }

  Future<void> signIn() => AuthService.signInWithEmail('a@b.c', 'password');

  Iterable<Map<String, dynamic>> sentTo(String endpoint) => requests
      .where((r) => r.url.path.endsWith('/$endpoint'))
      .map((r) => jsonDecode(r.body) as Map<String, dynamic>);

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    // The static HTTP clients are created on first use, so do it in the zone.
    await http.runWithClient(() async {
      await signIn();
      await ScoreService.fetchBestScores();
    }, () => MockClient(server));
  });

  setUp(() async {
    failures.clear();
    await signIn();
    requests.clear();
  });

  /// Opens [page] above a home page, like in the app.
  Future<void> open(WidgetTester tester, Widget page) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => page),
              ),
              child: const Text('home'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('home'));
    await tester.pumpAndSettle();
  }

  test('reads the reset link', () {
    String? read(String url) => AuthService.resetTokenFrom(Uri.parse(url));
    expect(read('https://geo.test/?token=abc'), 'abc');
    expect(read('https://geo.test/?error=INVALID_TOKEN'), '');
    expect(read('https://geo.test/?error=access_denied'), isNull);
    expect(read('https://geo.test/'), isNull);
  });

  testWidgets('the password can be shown', (tester) async {
    await open(tester, const AuthPage());
    bool hidden() =>
        tester.widget<TextField>(find.byType(TextField).last).obscureText;
    expect(hidden(), isTrue);
    await tester.tap(find.byTooltip(l10n.showPassword));
    await tester.pump();
    expect(hidden(), isFalse);
    await tester.tap(find.byTooltip(l10n.hidePassword));
    await tester.pump();
    expect(hidden(), isTrue);
  });

  testWidgets('asks for a reset link with the email already typed', (
    tester,
  ) async {
    await open(tester, const AuthPage());
    await tester.enterText(find.byType(TextField).first, ' a@b.c ');
    await tester.tap(find.text(l10n.forgotPassword));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.sendLink));
    await tester.pumpAndSettle();
    expect(sentTo('request-password-reset').single['email'], 'a@b.c');
    expect(find.text(l10n.linkSent), findsOneWidget);
  });

  testWidgets('chooses a new password, then signs in', (tester) async {
    await AuthService.signOut();
    await open(tester, const ResetPasswordPage(token: 'abc'));
    await tester.enterText(find.byType(TextField), 'new password');
    await tester.tap(find.text(l10n.save));
    await tester.pumpAndSettle();
    expect(sentTo('reset-password').single, {
      'token': 'abc',
      'newPassword': 'new password',
    });
    expect(find.byType(AuthPage), findsOneWidget);
    expect(find.text(l10n.passwordChanged), findsOneWidget);
  });

  testWidgets('a refused link leads to a new one', (tester) async {
    failures['reset-password'] = http.Response(
      '{"code":"INVALID_TOKEN","message":"Invalid token"}',
      400,
    );
    await open(tester, const ResetPasswordPage(token: 'abc'));
    await tester.enterText(find.byType(TextField), 'new password');
    await tester.tap(find.text(l10n.save));
    await tester.pumpAndSettle();
    expect(find.text(l10n.linkExpired), findsOneWidget);
    expect(find.text(l10n.sendLink), findsOneWidget);
  });

  testWidgets('a link that already expired asks for a new one', (tester) async {
    await open(tester, const ResetPasswordPage(token: ''));
    expect(find.text(l10n.linkExpired), findsOneWidget);
    expect(find.text(l10n.sendLink), findsOneWidget);
  });

  testWidgets('changes the name, trimmed', (tester) async {
    await open(tester, const ProfilePage());
    expect(find.text('Marie'), findsOneWidget);
    await tester.tap(find.byTooltip(l10n.changeName));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), '   ');
    await tester.tap(find.text(l10n.save));
    await tester.pumpAndSettle();
    expect(find.text(l10n.nameEmpty), findsOneWidget);
    expect(sentTo('update-user'), isEmpty);

    await tester.enterText(find.byType(TextField), ' Léa ');
    await tester.tap(find.text(l10n.save));
    await tester.pumpAndSettle();
    expect(sentTo('update-user').single, {'name': 'Léa'});
    expect(find.text('Léa'), findsOneWidget);
  });

  test('cuts a name that is too long', () async {
    await AuthService.updateName('é' * 100);
    expect(AuthService.currentUser!.name, 'é' * AuthService.maxNameLength);
  });

  testWidgets('deletes the account only once confirmed', (tester) async {
    await open(tester, const ProfilePage());
    Future<void> askToDelete() async {
      await tester.scrollUntilVisible(
        find.text(l10n.deleteAccount),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text(l10n.deleteAccount));
      await tester.pumpAndSettle();
    }

    await askToDelete();
    await tester.tap(find.text(l10n.cancel));
    await tester.pumpAndSettle();
    expect(sentTo('delete_my_account'), isEmpty);

    // Nothing is claimed while the server has not deleted it.
    failures['delete_my_account'] = http.Response('{"message":"no"}', 500);
    await askToDelete();
    await tester.tap(find.widgetWithText(FilledButton, l10n.deleteAccount));
    await tester.pumpAndSettle();
    expect(find.text(l10n.genericError), findsOneWidget);
    expect(AuthService.isLoggedIn, isTrue);

    failures.clear();
    await tester.tap(find.widgetWithText(FilledButton, l10n.deleteAccount));
    await tester.pumpAndSettle();
    expect(sentTo('delete_my_account').last, isEmpty);
    expect(AuthService.isLoggedIn, isFalse);
    expect(find.byType(ProfilePage), findsNothing);
    expect(find.text(l10n.accountDeleted), findsOneWidget);
  });
}
