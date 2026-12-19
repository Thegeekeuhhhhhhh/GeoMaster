import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geo_master/enums/app_language.dart';
import 'package:geo_master/l10n/app_strings.dart';
import 'package:geo_master/pages/auth_page.dart';
import 'package:geo_master/services/auth_service.dart';
import 'package:geo_master/services/score_service.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  const sessionKey = 'neon_auth_session_token';
  final l10n = AppStrings.of(AppLanguage.english);
  // Whether the server still knows the session of the player.
  var sessionIsValid = true;
  var offline = false;
  final dataTokens = <String?>[];

  Future<http.Response> server(http.Request request) async {
    if (offline) throw http.ClientException('offline');
    final path = request.url.path;
    const player = '"user":{"id":"u","email":"a@b.c"}';
    if (path.endsWith('/sign-in/email')) {
      return jsonDecode(request.body)['password'] == 'right password'
          ? http.Response('{$player,"token":"session"}', 200)
          : http.Response('{"code":"INVALID_EMAIL_OR_PASSWORD"}', 401);
    }
    if (path.endsWith('/get-session')) {
      return http.Response(
        sessionIsValid ? '{$player,"session":{"token":"session"}}' : 'null',
        200,
      );
    }
    if (path.endsWith('/token/anonymous')) {
      return http.Response('{"token":"guest"}', 200);
    }
    if (path.endsWith('/token')) {
      return sessionIsValid
          ? http.Response('{"token":"player"}', 200)
          : http.Response('{"code":"UNAUTHORIZED"}', 401);
    }
    if (path.endsWith('/best_scores')) {
      dataTokens.add(request.headers['Authorization']);
    }
    return http.Response('[]', 200, request: request);
  }

  Future<String?> savedSession() async =>
      (await SharedPreferences.getInstance()).getString(sessionKey);

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    // The static HTTP clients are created on first use, so do it in the zone.
    await http.runWithClient(() async {
      await AuthService.signInWithEmail('a@b.c', 'right password');
      await ScoreService.fetchBestScores();
    }, () => MockClient(server));
  });

  setUp(() async {
    sessionIsValid = true;
    offline = false;
    await AuthService.signOut();
    dataTokens.clear();
  });

  Future<void> signInOnPage(WidgetTester tester, String password) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute<bool>(builder: (_) => const AuthPage()),
            ),
            child: const Text('Home'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    final fields = find.byType(TextField);
    await tester.enterText(fields.first, ' a@b.c ');
    await tester.enterText(fields.last, password);
    await tester.tap(find.widgetWithText(ElevatedButton, l10n.signIn));
    await tester.pumpAndSettle();
  }

  testWidgets('the right password signs in and closes the page', (
    tester,
  ) async {
    await signInOnPage(tester, 'right password');
    expect(find.byType(AuthPage), findsNothing);
    expect(AuthService.currentUser?.email, 'a@b.c');
    expect(await savedSession(), 'session');
  });

  testWidgets('a wrong password is explained and can be corrected', (
    tester,
  ) async {
    await signInOnPage(tester, 'wrong password');
    expect(find.text(l10n.wrongCredentials), findsOneWidget);
    expect(AuthService.isLoggedIn, isFalse);
    expect(await savedSession(), isNull);

    await tester.enterText(find.byType(TextField).last, 'right password');
    await tester.tap(find.widgetWithText(ElevatedButton, l10n.signIn));
    await tester.pumpAndSettle();
    expect(find.byType(AuthPage), findsNothing);
    expect(AuthService.isLoggedIn, isTrue);
  });

  test('a session that expires during the game signs out', () async {
    await AuthService.signInWithEmail('a@b.c', 'right password');
    final nextState = AuthService.authStateStream.first;
    sessionIsValid = false;
    await ScoreService.fetchBestScores();
    expect(await nextState, isNull);
    expect(AuthService.isLoggedIn, isFalse);
    expect(await savedSession(), isNull);
    expect(dataTokens, ['Bearer guest']);
  });

  test('the next launch restores the session', () async {
    SharedPreferences.setMockInitialValues({sessionKey: 'session'});
    await AuthService.initialize();
    expect(AuthService.currentUser?.id, 'u');
  });

  test('the next launch forgets an expired session', () async {
    SharedPreferences.setMockInitialValues({sessionKey: 'session'});
    sessionIsValid = false;
    await AuthService.initialize();
    expect(AuthService.isLoggedIn, isFalse);
    expect(await savedSession(), isNull);
  });

  test('a launch offline keeps the session for later', () async {
    SharedPreferences.setMockInitialValues({sessionKey: 'session'});
    offline = true;
    await AuthService.initialize();
    expect(AuthService.isLoggedIn, isFalse);
    expect(await savedSession(), 'session');
  });
}
