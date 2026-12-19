import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geo_master/enums/app_language.dart';
import 'package:geo_master/l10n/app_strings.dart';
import 'package:geo_master/pages/auth_page.dart';
import 'package:geo_master/pages/leaderboard_page.dart';
import 'package:geo_master/services/auth_service.dart';
import 'package:geo_master/services/score_service.dart';
import 'package:geo_master/services/settings_service.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  final l10n = AppStrings.of(AppLanguage.english);
  final requests = <http.Request>[];

  /// What the fake server holds and answers.
  String? publicName;
  (int, String)? nameError;
  var boardFails = false;
  var rows = <Map<String, dynamic>>[];

  Map<String, dynamic> row(
    int rank,
    String name, {
    int? ms = 65000,
    bool isMe = false,
  }) => {
    'rank': rank,
    'name': name,
    'score': 18,
    'total': 20,
    'duration_ms': ms,
    'played_on': '2026-12-18',
    'is_me': isMe,
  };

  Future<http.Response> server(http.Request request) async {
    requests.add(request);
    http.Response json(Object? body, [int status = 200]) => http.Response(
      jsonEncode(body),
      status,
      request: request,
      headers: {'content-type': 'application/json; charset=utf-8'},
    );
    switch (request.url.path.split('/').last) {
      case 'email':
        return json({
          'user': {'id': 'u', 'email': 'secret@b.c', 'name': 'secret'},
          'token': 't',
        });
      case 'token' || 'anonymous':
        return json({'token': 'x'});
      case 'leaderboard':
        if (boardFails) return json({'message': 'no'}, 400);
        return json(rows);
      case 'public_names':
        if (request.method == 'GET') {
          return json([
            if (publicName != null) {'name': publicName},
          ]);
        }
        if (nameError case (final status, final code)?) {
          return json({'code': code, 'message': 'no'}, status);
        }
        publicName = request.method == 'DELETE'
            ? null
            : jsonDecode(request.body)['name'] as String;
        return http.Response('', 204, request: request);
      default:
        return json([]);
    }
  }

  Future<void> signIn() =>
      AuthService.signInWithEmail('secret@b.c', 'password');

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    // The static HTTP clients are created on first use, so do it in the zone.
    await http.runWithClient(() async {
      await signIn();
      await ScoreService.fetchBestScores();
    }, () => MockClient(server));
  });

  setUp(() async {
    publicName = null;
    nameError = null;
    boardFails = false;
    rows = [];
    await signIn();
    requests.clear();
  });

  Future<void> open(
    WidgetTester tester, {
    Brightness brightness = Brightness.light,
    double textScale = 1,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF1A73E8),
            brightness: brightness,
          ),
        ),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
        home: const LeaderboardPage(),
      ),
    );
    await tester.pumpAndSettle();
  }

  Iterable<http.Request> nameChanges() => requests.where(
    (r) => r.url.path.endsWith('/public_names') && r.method != 'GET',
  );

  testWidgets('shows the players of each quiz, and which one is me', (
    tester,
  ) async {
    publicName = 'Zoé';
    rows = [row(1, 'Ana'), row(51, 'Zoé', ms: null, isMe: true)];
    await open(tester);
    expect(
      find.bySemanticsLabel(
        'Rank: 1, Ana, Score: 18/20, Time: 1:05, Dec 18, 2026',
      ),
      findsOneWidget,
    );
    expect(
      find.bySemanticsLabel('Rank: 51, Zoé (You), Score: 18/20, Dec 18, 2026'),
      findsOneWidget,
    );

    await tester.ensureVisible(find.text(l10n.capitalsTitle));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.capitalsTitle));
    await tester.pumpAndSettle();
    expect(
      requests
          .where((r) => r.url.path.endsWith('/rpc/leaderboard'))
          .map((r) => jsonDecode(r.body)['quiz']),
      ['flags', 'capitals'],
    );
  });

  testWidgets('says when nobody is there, and tries again after an error', (
    tester,
  ) async {
    boardFails = true;
    await open(tester);
    expect(find.text(l10n.genericError), findsOneWidget);
    boardFails = false;
    await tester.tap(find.text(l10n.retry));
    await tester.pumpAndSettle();
    expect(find.text(l10n.leaderboardEmpty), findsOneWidget);
  });

  testWidgets('a guest can look, but must sign in to join', (tester) async {
    await AuthService.signOut();
    requests.clear();
    rows = [row(1, 'Ana')];
    await open(tester);
    expect(find.text('Ana'), findsOneWidget);
    expect(find.text(l10n.joinLeaderboard), findsNothing);
    expect(
      requests.where((r) => r.url.path.endsWith('/public_names')),
      isEmpty,
    );
    await tester.tap(find.text(l10n.signIn));
    await tester.pumpAndSettle();
    expect(find.byType(AuthPage), findsOneWidget);
  });

  testWidgets('joins with a chosen name, changes it, then leaves', (
    tester,
  ) async {
    await open(tester);
    expect(find.text(l10n.notOnLeaderboard), findsOneWidget);
    await tester.tap(find.text(l10n.joinLeaderboard));
    await tester.pumpAndSettle();

    // The account name can be the start of the email: never suggested.
    expect(find.text('secret'), findsNothing);
    final confirm = find.widgetWithText(FilledButton, l10n.joinLeaderboard);
    await tester.tap(confirm.last);
    await tester.pumpAndSettle();
    expect(find.text(l10n.nameEmpty), findsOneWidget);
    expect(nameChanges(), isEmpty);

    await tester.enterText(find.byType(TextField), '  Zoé   B ');
    await tester.tap(confirm.last);
    await tester.pumpAndSettle();
    expect(jsonDecode(nameChanges().single.body), {'name': 'Zoé B'});
    expect(find.text('Your public name: Zoé B'), findsOneWidget);

    await tester.tap(find.text(l10n.changeName));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Ana');
    await tester.tap(find.text(l10n.save));
    await tester.pumpAndSettle();
    expect(find.text('Your public name: Ana'), findsOneWidget);

    await tester.tap(find.text(l10n.leaveLeaderboard));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.cancel));
    await tester.pumpAndSettle();
    expect(publicName, 'Ana');
    await tester.tap(find.text(l10n.leaveLeaderboard));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, l10n.leaveLeaderboard));
    await tester.pumpAndSettle();
    expect(nameChanges().last.url.queryParameters['user_id'], 'eq.u');
    expect(find.text(l10n.notOnLeaderboard), findsOneWidget);
  });

  for (final (status, code, message) in [
    (409, '23505', l10n.nameTaken),
    (400, '23514', l10n.nameRefused),
    (403, '42501', l10n.genericError),
  ]) {
    testWidgets('explains the refusal $code of a name', (tester) async {
      nameError = (status, code);
      await open(tester);
      await tester.tap(find.text(l10n.joinLeaderboard));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'a@b.c');
      await tester.tap(
        find.widgetWithText(FilledButton, l10n.joinLeaderboard).last,
      );
      await tester.pumpAndSettle();
      expect(find.text(message), findsOneWidget);
      expect(find.byType(AlertDialog), findsOneWidget);
    });
  }

  for (final brightness in Brightness.values) {
    testWidgets('the ranking is accessible (${brightness.name})', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      publicName = 'Zoé';
      rows = [row(1, 'Ana'), row(2, 'Zoé', isMe: true)];
      await open(tester, brightness: brightness);
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      handle.dispose();
    });
  }

  for (final lang in AppLanguage.values) {
    testWidgets('fits a small phone with text at 200% (${lang.name})', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(360, 740);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      SettingsService.language = lang;
      addTearDown(() => SettingsService.language = AppLanguage.english);
      publicName = 'W' * 30;
      rows = [row(51, 'W' * 30, ms: 86399000, isMe: true)];
      await open(tester, textScale: 2);
      expect(tester.takeException(), isNull);
      await tester.tap(find.text(AppStrings.of(lang).changeName));
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
