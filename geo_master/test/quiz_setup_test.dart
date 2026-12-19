import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geo_master/enums/app_language.dart';
import 'package:geo_master/enums/continent.dart';
import 'package:geo_master/l10n/app_strings.dart';
import 'package:geo_master/models/country.dart';
import 'package:geo_master/models/quiz_setup.dart';
import 'package:geo_master/models/us_state.dart';
import 'package:geo_master/pages/countries_map_page.dart';
import 'package:geo_master/pages/home_page.dart';
import 'package:geo_master/services/auth_service.dart';
import 'package:geo_master/services/country_service.dart';
import 'package:geo_master/services/quiz_choices.dart';
import 'package:geo_master/services/score_service.dart';
import 'package:geo_master/services/us_states_service.dart';
import 'package:geo_master/widgets/answer_choices.dart';
import 'package:geo_master/widgets/choice_quiz.dart';
import 'package:geo_master/widgets/small_country_dot_painter.dart';
import 'package:geo_master/widgets/topic_card.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  final json =
      jsonDecode(File('../data/countries_data.json').readAsStringSync())
          as List;
  final countries = [for (final row in json) Country.fromJson(row)];
  final saved = <Object?>[];

  Future<http.Response> server(http.Request request) async {
    final path = request.url.path;
    if (path.endsWith('/sign-in/email')) {
      return http.Response(
        '{"user":{"id":"u","email":"a@b.c"},"token":"t"}',
        200,
      );
    }
    if (path.contains('/token')) return http.Response('{"token":"x"}', 200);
    if (path.endsWith('/score_history')) saved.add(request.body);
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

  setUp(() {
    saved.clear();
    CountryService.memory = countries;
    USStatesService.memory = <USState>[];
  });

  test('every country has the continent of the UN geoscheme', () {
    int playable(Continent c) =>
        countries.where(QuizSetup(continent: c).includes).length;
    expect(countries.where((c) => c.continent == null), isEmpty);
    expect(
      {for (final c in Continent.values) c: playable(c)},
      {
        Continent.africa: 54,
        Continent.antarctica: 0,
        Continent.asia: 48, // with Palestine
        Continent.europe: 44, // with Vatican City
        Continent.northAmerica: 23,
        Continent.oceania: 14,
        Continent.southAmerica: 12,
      },
    );
    Continent? of(String code) =>
        countries.firstWhere((c) => c.cca2 == code).continent;
    expect(
      [of('RU'), of('TR'), of('CY'), of('EG'), of('MX')],
      [
        Continent.europe,
        Continent.asia,
        Continent.asia,
        Continent.africa,
        Continent.northAmerica,
      ],
    );
  });

  test('the continent survives the cache, and a missing one is no error', () {
    final france = countries.firstWhere((c) => c.cca2 == 'FR');
    final stored = jsonDecode(jsonEncode(france.toJson()));
    expect(Country.fromJson(stored).continent, Continent.europe);
    for (final continent in [null, 'atlantis']) {
      expect(
        Country.fromJson({...stored, 'continent': continent}).continent,
        isNull,
      );
    }
    expect(Country.fromJson(stored..remove('continent')).continent, isNull);
  });

  test('every language names every continent', () {
    for (final lang in AppLanguage.values) {
      final l10n = AppStrings.of(lang);
      expect(l10n.continents.keys, unorderedEquals(Continent.values));
      expect(l10n.allQuestions, contains('{count}'));
    }
  });

  test('every continent has enough countries for its wrong answers', () {
    for (final continent in Continent.values) {
      final pool = countries
          .where(QuizSetup(continent: continent).includes)
          .toList();
      for (final answer in pool) {
        for (var seed = 0; seed < 20; seed++) {
          expect(buildChoices(answer, pool, Random(seed)), hasLength(8));
        }
      }
    }
  });

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await settle(tester);
    await tester.tap(finder);
    await settle(tester);
  }

  Future<void> openHome(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: HomePage(
          currentLanguage: AppLanguage.english,
          onLanguageChanged: (_) {},
          currentTheme: true,
          onThemeChanged: (_) {},
          l10n: AppStrings.of(AppLanguage.english),
        ),
      ),
    );
    await settle(tester);
  }

  testWidgets('Play starts the standard game', (tester) async {
    await openHome(tester);
    await tap(tester, find.text('Flags of the World'));
    await tap(tester, find.text('Play'));
    final quiz = tester.widget<ChoiceQuiz>(find.byType(ChoiceQuiz));
    expect(quiz.setup.isStandard, isTrue);
    expect(find.text('1 / 20'), findsOneWidget);
  });

  testWidgets('every game has question counts', (tester) async {
    USStatesService.memory = [
      for (final row
          in jsonDecode(File('../data/us_states_data.json').readAsStringSync())
              as List)
        USState.fromJson({
          ...row,
          'population': (row['population'] as num).toDouble(),
        }),
    ];
    await openHome(tester);
    final cards = tester.widgetList<TopicCard>(find.byType(TopicCard)).toList();
    for (final card in cards) {
      await tap(tester, find.text(card.game.title));
      await tap(tester, find.widgetWithText(ChoiceChip, '10'));
      expect(
        find.textContaining('Practice game'),
        card.game.hasScore ? findsOneWidget : findsNothing,
      );
      await tap(tester, find.text('Play'));
      expect(
        find.textContaining(RegExp(r'/ 10$')),
        findsOneWidget,
        reason: card.game.title,
      );
      await tap(tester, find.byType(BackButton));
    }
  });

  for (final (width, columns) in [(360.0, 2), (800.0, 3), (1400.0, 3)]) {
    testWidgets('the home page has $columns cards a row at $width', (
      tester,
    ) async {
      tester.view.physicalSize = Size(width, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await openHome(tester);
      final rows = <double, int>{};
      for (final card in find.byType(TopicCard).evaluate()) {
        final box = card.renderObject! as RenderBox;
        rows.update(
          box.localToGlobal(Offset.zero).dy,
          (n) => n + 1,
          ifAbsent: () => 1,
        );
      }
      expect(rows.values.first, columns);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('the sheet tells which games are saved', (tester) async {
    await openHome(tester);
    await tap(tester, find.text('World Capitals'));
    final standard = find.textContaining('Standard game');
    final practice = find.textContaining('Practice game');
    bool isSelected(String label) => tester
        .widget<ChoiceChip>(find.widgetWithText(ChoiceChip, label))
        .selected;

    expect(standard, findsOneWidget);
    expect(isSelected('Whole world') && isSelected('20'), isTrue);
    expect(find.text('Antarctica'), findsNothing);
    await tap(tester, find.text('10'));
    expect(practice, findsOneWidget);
    await tap(tester, find.text('20'));
    expect(standard, findsOneWidget);

    await tap(tester, find.text('South America'));
    expect(practice, findsOneWidget);
    expect(find.widgetWithText(ChoiceChip, '20'), findsNothing);
    expect(isSelected('All (12)'), isTrue);
    // 20 is still what the player wants, where there are enough countries.
    await tap(tester, find.text('Africa'));
    expect(isSelected('20'), isTrue);

    await tap(tester, find.text('South America'));
    await tap(tester, find.text('Play'));
    expect(find.text('1 / 12'), findsOneWidget);
    expect(find.text('South America'), findsOneWidget);
    final labels = tester
        .widget<AnswerChoices>(find.byType(AnswerChoices))
        .labels;
    final capitals = countries
        .where((c) => c.continent == Continent.southAmerica)
        .map((c) => c.capital.join(', '));
    expect(capitals, containsAll(labels));
  });

  testWidgets('the world is still playable without continents', (tester) async {
    CountryService.memory = [
      for (final row in json) Country.fromJson({...row, 'continent': null}),
    ];
    await openHome(tester);
    await tap(tester, find.text('Flags of the World'));
    expect(find.text('Africa'), findsNothing);
    await tap(tester, find.text('Play'));
    expect(find.text('1 / 20'), findsOneWidget);
  });

  for (final signedIn in [true, false]) {
    testWidgets(
      'a practice game shows the result only (signed in: $signedIn)',
      (tester) async {
        await (signedIn ? signIn() : AuthService.signOut());
        await openHome(tester);
        await tap(tester, find.text('Flags of the World'));
        await tap(tester, find.text('South America'));
        await tap(tester, find.text('10'));
        await tap(tester, find.text('Play'));
        for (var i = 1; i <= 10; i++) {
          tester
              .widget<AnswerChoices>(find.byType(AnswerChoices))
              .onSelected(0);
          await settle(tester);
          await tap(tester, find.text(i == 10 ? 'See Results' : 'Next →'));
        }
        expect(find.textContaining('out of 10'), findsOneWidget);
        expect(find.textContaining('not saved'), findsOneWidget);
        expect(find.text('Continue'), findsNothing);
        expect(find.text('Save your score?'), findsNothing);
        await tap(tester, find.text('Back to Home'));
        expect(find.byType(HomePage), findsOneWidget);
        expect(saved, isEmpty);
      },
    );
  }

  testWidgets('a continent map leaves the other countries out', (tester) async {
    // An earlier test may have left without waiting for the map.
    rootBundle.clear();
    await tester.runAsync(() => rootBundle.loadString('assets/world_map.svg'));
    await tester.pumpWidget(
      const MaterialApp(
        home: CountriesMapPage(
          language: AppLanguage.english,
          setup: QuizSetup(continent: Continent.oceania),
        ),
      ),
    );
    await tester.runAsync(pumpEventQueue);
    await settle(tester);
    expect(find.text('Oceania'), findsOneWidget);

    for (final (answer, score) in [('France', 0), ('USA', 0), ('Fiji', 1)]) {
      await tester.enterText(find.byType(TextField), answer);
      await settle(tester);
      expect(find.text('Score: $score / 14'), findsOneWidget, reason: answer);
    }

    final svg =
        (tester.widget<SvgPicture>(find.byType(SvgPicture)).bytesLoader
                as SvgStringLoader)
            .provideSvg(null);
    String fillOf(String code) =>
        RegExp('id="$code" fill="(#\\w+)"').firstMatch(svg)![1]!;
    expect({
      for (final c in ['FR', 'US', 'GL']) fillOf(c),
    }, hasLength(1));
    expect({
      for (final c in ['AU', 'FR', 'FJ']) fillOf(c),
    }, hasLength(3));
    final dots = tester
        .widgetList<CustomPaint>(find.byType(CustomPaint))
        .map((paint) => paint.painter)
        .whereType<SmallCountryDotPainter>()
        .single;
    expect(dots.dotPositions, contains('FJ'));
    expect(dots.dotPositions, isNot(contains('MT')));
  });
}
