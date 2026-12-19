import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geo_master/enums/app_language.dart';
import 'package:geo_master/l10n/app_strings.dart';
import 'package:geo_master/pages/home_page.dart';
import 'package:geo_master/pages/profile_page.dart';
import 'package:geo_master/services/auth_service.dart';
import 'package:geo_master/services/country_service.dart';
import 'package:geo_master/services/score_service.dart';
import 'package:geo_master/services/us_states_service.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  final l10n = AppStrings.of(AppLanguage.english);
  // Small: postgrest decodes a big answer in an isolate, which a widget test
  // can't wait for.
  String firstRows(String table) {
    final rows =
        jsonDecode(File('../data/$table.json').readAsStringSync()) as List;
    return jsonEncode([
      for (final row in rows.take(4))
        {
          ...row,
          // The web app reads every number as a double.
          if (row['population'] is num)
            'population': (row['population'] as num).toDouble(),
        },
    ]);
  }

  final files = {
    for (final table in ['countries_data', 'us_states_data'])
      table: firstRows(table),
  };

  var online = true;
  var emptyTables = false;
  var downloads = 0;

  Future<http.Response> server(http.Request request) async {
    if (!online) throw http.ClientException('Failed to fetch');
    final path = request.url.path;
    if (path.endsWith('/sign-in/email')) {
      return http.Response('{"user":{"id":"u","email":"a@b.c"}}', 200);
    }
    if (path.contains('/token')) return http.Response('{"token":"x"}', 200);
    final file = files[request.url.pathSegments.last];
    if (file != null) downloads++;
    return http.Response(
      file == null || emptyTables ? '[]' : file,
      200,
      request: request,
      headers: {'content-type': 'application/json; charset=utf-8'},
    );
  }

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    // The static HTTP clients are created on first use, so do it in the zone.
    await http.runWithClient(() async {
      await AuthService.signInWithEmail('a@b.c', 'password');
      await ScoreService.fetchBestScores();
    }, () => MockClient(server));
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    online = true;
    emptyTables = false;
    downloads = 0;
  });

  // Long enough for the automatic retries of the Data API client.
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(seconds: 1));
    }
  }

  Future<void> launch(WidgetTester tester) async {
    CountryService.memory = null;
    USStatesService.memory = null;
    downloads = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: HomePage(
          key: UniqueKey(),
          currentLanguage: AppLanguage.english,
          onLanguageChanged: (_) {},
          currentTheme: true,
          onThemeChanged: (_) {},
          l10n: l10n,
        ),
      ),
    );
    await settle(tester);
  }

  void expectError() {
    expect(find.text(l10n.genericError), findsOneWidget);
    expect(find.textContaining('Exception'), findsNothing);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  }

  Future<void> expireCache() async {
    final prefs = await SharedPreferences.getInstance();
    for (final key in prefs.getKeys().where((k) => k.endsWith('timestamp'))) {
      await prefs.setInt(key, 0);
    }
  }

  testWidgets('home retries until the quizzes can be played', (tester) async {
    online = false;
    await launch(tester);
    expectError();
    expect(find.text(l10n.flagsTitle), findsNothing);

    await tester.tap(find.text(l10n.retry));
    await settle(tester);
    expectError();

    online = true;
    await tester.tap(find.text(l10n.retry));
    await settle(tester);
    expect(find.text(l10n.genericError), findsNothing);

    await tester.tap(find.text(l10n.flagsTitle));
    await settle(tester);
    await tester.tap(find.text(l10n.play));
    await settle(tester);
    expect(find.textContaining('1 / '), findsOneWidget);
  });

  testWidgets('empty tables are an error, not a quiz without questions', (
    tester,
  ) async {
    emptyTables = true;
    await launch(tester);
    expectError();
  });

  testWidgets('an expired cache is used offline, then refreshed', (
    tester,
  ) async {
    await launch(tester);
    expect(downloads, 2);

    await launch(tester);
    expect(downloads, 0, reason: 'the cache is recent');

    await expireCache();
    online = false;
    await launch(tester);
    expect(find.text(l10n.flagsTitle), findsOneWidget);
    expect(CountryService.memory, isNotEmpty);
    expect(USStatesService.memory, isNotEmpty);

    online = true;
    await launch(tester);
    expect(downloads, 2);
  });

  for (final bad in ['{not json', '[{"countryName":"Old format"}]', '[]']) {
    testWidgets('an unreadable cache is downloaded again: $bad', (
      tester,
    ) async {
      await launch(tester);
      final prefs = await SharedPreferences.getInstance();
      for (final key in prefs.getKeys().where((k) => k.contains('cache'))) {
        if (!key.endsWith('timestamp')) await prefs.setString(key, bad);
      }
      await launch(tester);
      expect(downloads, 2);
      expect(find.text(l10n.flagsTitle), findsOneWidget);
    });
  }

  testWidgets('the profile shows an error and can retry', (tester) async {
    online = false;
    await tester.pumpWidget(const MaterialApp(home: ProfilePage()));
    await settle(tester);
    expectError();

    online = true;
    await tester.tap(find.text(l10n.retry));
    await settle(tester);
    expect(find.text(l10n.genericError), findsNothing);
    expect(find.text(l10n.noScores), findsOneWidget);
  });

  testWidgets('the profile can be closed while it loads', (tester) async {
    online = false;
    await tester.pumpWidget(const MaterialApp(home: ProfilePage()));
    await tester.pumpWidget(const SizedBox());
    await settle(tester);
    expect(tester.takeException(), isNull);
  });
}
