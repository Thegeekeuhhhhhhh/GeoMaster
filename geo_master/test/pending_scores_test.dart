import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geo_master/enums/app_language.dart';
import 'package:geo_master/main.dart';
import 'package:geo_master/services/auth_service.dart';
import 'package:geo_master/services/score_service.dart';
import 'package:geo_master/services/settings_service.dart';
import 'package:geo_master/widgets/auth_gate.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  final sent = <Map<String, dynamic>>[];
  http.Response? saveError;

  final offline = http.Response('{"message":"down"}', 503);
  final alreadySaved = http.Response(
    '{"code":"23505","message":"duplicate key value"}',
    409,
  );

  Future<http.Response> server(http.Request request) async {
    final path = request.url.path;
    if (path.endsWith('/sign-in/email')) {
      // The user id is the email, to sign in as different players.
      final email = jsonDecode(request.body)['email'];
      return http.Response(
        '{"user":{"id":"$email","email":"$email"},"token":"t"}',
        200,
      );
    }
    if (path.contains('/token')) return http.Response('{"token":"x"}', 200);
    if (path.endsWith('/score_history') && request.method == 'POST') {
      sent.add(jsonDecode(request.body) as Map<String, dynamic>);
      final error = saveError;
      if (error != null) {
        return http.Response(error.body, error.statusCode, request: request);
      }
    }
    return http.Response('[]', 200, request: request);
  }

  Future<void> signIn(String id) => AuthService.signInWithEmail(id, 'password');

  Future<String> keep([Duration time = const Duration(seconds: 42)]) =>
      ScoreService.keepScore(
        quizType: 'flags',
        score: 3,
        total: 10,
        time: time,
      );

  Future<List<String>> kept() async => [
    for (final key in (await SharedPreferences.getInstance()).getKeys())
      if (key.startsWith('pending_score_')) key,
  ];

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    // The static HTTP clients are created on first use, so do it in the zone.
    await http.runWithClient(() async {
      await signIn('a');
      await ScoreService.fetchBestScores();
    }, () => MockClient(server));
  });

  setUp(() async {
    await AuthService.signOut();
    SharedPreferences.setMockInitialValues({});
    sent.clear();
    saveError = null;
  });

  tearDown(() => SettingsService.language = AppLanguage.english);

  test('a failed save is sent again with the same id, then deleted', () async {
    await signIn('a');
    final id = await keep();
    saveError = offline;
    expect(await ScoreService.sendPendingScores(), isFalse);
    expect(await kept(), hasLength(1));

    saveError = null;
    expect(await ScoreService.sendPendingScores(), isTrue);
    expect(await kept(), isEmpty);
    expect([for (final score in sent) score['client_id']], [id, id]);
    expect(id, matches(RegExp(r'^[0-9a-f]{32}$')));
  });

  test('a time the database would refuse is not sent', () async {
    await signIn('a');
    for (final time in const [
      Duration.zero,
      Duration(milliseconds: 1),
      Duration(days: 1),
      Duration(days: 1, milliseconds: 1),
    ]) {
      await keep(time);
      expect(await ScoreService.sendPendingScores(), isTrue);
    }
    expect(
      [for (final score in sent) score['duration_ms']],
      [null, 1, 86400000, null],
    );
  });

  test('a score kept by the version without a timer is sent', () async {
    await signIn('a');
    await keep();
    final prefs = await SharedPreferences.getInstance();
    final key = (await kept()).single;
    final old = jsonDecode(prefs.getString(key)!) as Map..remove('duration_ms');
    await prefs.setString(key, jsonEncode(old));
    expect(await ScoreService.sendPendingScores(), isTrue);
    expect(sent.single['score'], 3);
    expect(sent.single['duration_ms'], isNull);
  });

  test('a score the server already has counts as saved', () async {
    await signIn('a');
    await keep();
    saveError = alreadySaved;
    expect(await ScoreService.sendPendingScores(), isTrue);
    expect(await kept(), isEmpty);
  });

  test('the failed save of a player is never sent for another', () async {
    await signIn('a');
    await keep();
    saveError = offline;
    await ScoreService.sendPendingScores();
    saveError = null;
    sent.clear();

    await AuthService.signOut();
    await ScoreService.sendPendingScores();
    await signIn('b');
    await ScoreService.sendPendingScores();
    expect(sent, isEmpty);

    await signIn('a');
    await ScoreService.sendPendingScores();
    expect(sent.single['user_id'], 'a');
  });

  test('a guest score belongs to the first player who signs in', () async {
    await keep();
    await ScoreService.sendPendingScores();
    expect(sent, isEmpty);

    saveError = offline;
    await signIn('a');
    await ScoreService.sendPendingScores();
    saveError = null;
    await signIn('b');
    await ScoreService.sendPendingScores();
    expect([for (final score in sent) score['user_id']], ['a']);
  });

  test('an old guest score is dropped', () async {
    SharedPreferences.setMockInitialValues({
      'pending_score_1': jsonEncode({
        'user_id': null,
        'quiz_type': 'flags',
        'score': 3,
        'total': 10,
        'kept_at': DateTime.now()
            .subtract(const Duration(hours: 2))
            .millisecondsSinceEpoch,
      }),
    });
    await signIn('a');
    expect(await ScoreService.sendPendingScores(), isTrue);
    expect(sent, isEmpty);
    expect(await kept(), isEmpty);
  });

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> tap(WidgetTester tester, String text) async {
    await tester.tap(find.text(text));
    await settle(tester);
  }

  Future<void> finishQuiz(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute<void>(
                  builder: (_) => Scaffold(
                    body: Builder(
                      builder: (context) => TextButton(
                        onPressed: () => saveScoreWithAuthGate(
                          context: context,
                          quizType: 'flags',
                          score: 3,
                          total: 10,
                          time: const Duration(seconds: 42),
                        ),
                        child: const Text('Finish'),
                      ),
                    ),
                  ),
                ),
              ),
              child: const Text('Home'),
            ),
          ),
        ),
      ),
    );
    await tap(tester, 'Home');
    await tap(tester, 'Finish');
    await tap(tester, 'Continue');
  }

  final notSaved = find.textContaining('Your score is not saved yet');

  testWidgets('a failed save closes the quiz and can be retried', (
    tester,
  ) async {
    await signIn('a');
    saveError = offline;
    await finishQuiz(tester);
    expect(find.text('Home'), findsOneWidget);
    expect(notSaved, findsOneWidget);

    await tap(tester, 'Retry');
    expect(notSaved, findsOneWidget);
    expect(sent, hasLength(2));

    saveError = null;
    await tap(tester, 'Retry');
    expect(notSaved, findsNothing);
    expect(await kept(), isEmpty);
  });

  testWidgets('a guest score is only kept while signing in', (tester) async {
    await finishQuiz(tester);
    expect(await kept(), isEmpty);
    await tap(tester, 'Sign In / Sign Up');
    expect(await kept(), hasLength(1));
    await tester.tap(find.byType(BackButton));
    await settle(tester);
    expect(await kept(), isEmpty);
  });

  testWidgets('the app sends the kept score when it starts signed in', (
    tester,
  ) async {
    await keep(); // Then the browser leaves for the sign-in and comes back.
    await signIn('a');
    await tester.pumpWidget(const GeoMasterApp());
    await settle(tester);
    expect(sent.single['user_id'], 'a');
    expect(await kept(), isEmpty);
    expect(notSaved, findsNothing);
  });

  testWidgets('the app tells when the kept score is still not saved', (
    tester,
  ) async {
    await signIn('a');
    await keep();
    saveError = offline;
    await tester.pumpWidget(const GeoMasterApp());
    await settle(tester);
    expect(notSaved, findsOneWidget);
  });

  testWidgets('the message fits on a phone with large text', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await signIn('a');
    await keep();
    saveError = offline;
    for (final lang in AppLanguage.values) {
      SettingsService.language = lang;
      final messenger = GlobalKey<ScaffoldMessengerState>();
      await tester.pumpWidget(
        MaterialApp(
          key: UniqueKey(),
          scaffoldMessengerKey: messenger,
          home: const Scaffold(),
        ),
      );
      await savePendingScores(messenger.currentState!);
      await settle(tester);
      expect(tester.takeException(), isNull, reason: lang.name);
      expect(find.byType(MaterialBanner), findsOneWidget);
    }
  });
}
