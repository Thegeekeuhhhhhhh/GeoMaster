import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geo_master/enums/app_language.dart';
import 'package:geo_master/l10n/app_strings.dart';
import 'package:geo_master/pages/auth_page.dart';
import 'package:geo_master/pages/profile_page.dart';
import 'package:geo_master/services/auth_service.dart';
import 'package:geo_master/services/score_service.dart';
import 'package:geo_master/services/settings_service.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  http.Response? signInError;

  Future<http.Response> server(http.Request request) async {
    final path = request.url.path;
    if (path.endsWith('/sign-in/email')) {
      return signInError ??
          http.Response('{"user":{"id":"u","email":"a@b.c"},"token":"t"}', 200);
    }
    if (path.contains('/token')) return http.Response('{"token":"x"}', 200);
    if (path.endsWith('/score_history')) {
      return http.Response(
        '[{"quiz_type":"countries","score":1,"total":2,'
        '"played_at":"2026-12-17T12:00:00"}]',
        200,
        request: request,
      );
    }
    return http.Response('[]', 200, request: request);
  }

  Future<void> signIn() => AuthService.signInWithEmail('a@b.c', 'password');

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    // The static HTTP clients are created on first use, so do it in the zone.
    await http.runWithClient(() async {
      await signIn();
      await ScoreService.fetchBestScores();
    }, () => MockClient(server));
  });

  tearDown(() {
    signInError = null;
    SettingsService.language = AppLanguage.english;
  });

  test('no text is left to translate', () {
    final source = File('lib/l10n/app_strings.dart').readAsStringSync();
    expect(source, isNot(contains('TODO')));
  });

  test('every language keeps the provider name', () {
    for (final lang in AppLanguage.values) {
      expect(AppStrings.of(lang).continueWith, contains('{name}'));
    }
  });

  Widget app(Widget page) => MaterialApp(
    locale: Locale(SettingsService.language.localeCode),
    supportedLocales: [
      for (final lang in AppLanguage.values) Locale(lang.localeCode),
    ],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    home: page,
  );

  const dates = {
    AppLanguage.english: 'Dec 17, 2026',
    AppLanguage.french: '17 déc. 2026',
    AppLanguage.japanese: '2026年12月17日',
  };
  for (final MapEntry(key: lang, value: date) in dates.entries) {
    testWidgets('the profile follows the language (${lang.name})', (
      tester,
    ) async {
      SettingsService.language = lang;
      final l10n = AppStrings.of(lang);
      await signIn();
      await tester.pumpWidget(app(const ProfilePage()));
      await tester.pumpAndSettle();
      expect(find.text(l10n.myProfile), findsOneWidget);
      expect(find.text(l10n.mapGuessTitle), findsOneWidget);
      expect(find.text(date), findsOneWidget);
    });
  }

  final l10n = AppStrings.of(AppLanguage.french);
  final errors = {
    'INVALID_EMAIL_OR_PASSWORD': l10n.wrongCredentials,
    'USER_ALREADY_EXISTS': l10n.accountExists,
    'USER_ALREADY_EXISTS_USE_ANOTHER_EMAIL': l10n.accountExists,
    'PASSWORD_TOO_SHORT': l10n.passwordTooShort,
    'SOMETHING_NEW': l10n.signInFailed,
    null: l10n.signInFailed,
  };
  for (final MapEntry(key: code, value: message) in errors.entries) {
    testWidgets('the server error $code is translated', (tester) async {
      SettingsService.language = AppLanguage.french;
      signInError = http.Response(
        jsonEncode({'code': code, 'message': 'Some English text'}),
        400,
      );
      await tester.pumpWidget(app(const AuthPage()));
      await tester.tap(find.text(l10n.signIn));
      await tester.pumpAndSettle();
      expect(find.text(message), findsOneWidget);
      expect(find.text('Some English text'), findsNothing);
    });
  }
}
