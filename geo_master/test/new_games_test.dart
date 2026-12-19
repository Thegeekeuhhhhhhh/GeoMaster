import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geo_master/enums/app_language.dart';
import 'package:geo_master/enums/continent.dart';
import 'package:geo_master/enums/game_mode.dart';
import 'package:geo_master/l10n/app_strings.dart';
import 'package:geo_master/models/country.dart';
import 'package:geo_master/models/quiz_setup.dart';
import 'package:geo_master/pages/border_journey_page.dart';
import 'package:geo_master/pages/country_tries_page.dart';
import 'package:geo_master/pages/flashcards_page.dart';
import 'package:geo_master/pages/higher_lower_page.dart';
import 'package:geo_master/pages/mystery_country_page.dart';
import 'package:geo_master/services/border_routes.dart';
import 'package:geo_master/services/country_facts.dart';
import 'package:geo_master/services/country_service.dart';
import 'package:geo_master/services/flashcards.dart';
import 'package:geo_master/widgets/country_field.dart';
import 'package:geo_master/widgets/round_game.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  const lang = AppLanguage.english;
  final l10n = AppStrings.of(lang);
  final countries = [
    for (final json
        in jsonDecode(File('../data/countries_data.json').readAsStringSync())
            as List)
      Country.fromJson(json),
  ];
  final playable = countries.where((c) => c.isPlayable).toList();
  Country byCode(String cca2) => countries.firstWhere((c) => c.cca2 == cca2);
  Country named(String name) =>
      playable.firstWhere((c) => c.countryName == name);
  final factsJson = File(CountryFacts.asset).readAsStringSync();

  setUp(() {
    CountryService.memory = countries;
    SharedPreferences.setMockInitialValues({});
  });

  Future<void> open(WidgetTester tester, Widget page) async {
    tester.view.physicalSize = const Size(900, 3000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    rootBundle.clear();
    // Large assets are decoded in an isolate, which needs real time.
    await tester.runAsync(() async {
      await rootBundle.loadString(CountryFacts.asset);
      await rootBundle.loadString('assets/world_map.svg');
    });
    await tester.pumpWidget(MaterialApp(home: page));
    await tester.runAsync(pumpEventQueue);
    await tester.pumpAndSettle();
  }

  void guess(WidgetTester tester, Country country) => tester
      .widget<CountryField>(find.byType(CountryField))
      .onSubmitted(country);

  Future<void> tap(WidgetTester tester, String text) async {
    await tester.tap(find.text(text));
    await tester.pumpAndSettle();
  }

  group('facts', () {
    test('are known for every country, in every language', () {
      for (final language in AppLanguage.values) {
        final facts = CountryFacts(factsJson, language);
        for (final c in playable) {
          expect(facts.languagesOf(c), isNotEmpty, reason: c.cca2);
          expect(facts.currenciesOf(c), isNotEmpty, reason: c.cca2);
          expect(facts.kilometersBetween(c, c), 0);
        }
      }
    });

    test('distances and directions are right', () {
      final facts = CountryFacts(factsJson, lang);
      final (france, spain) = (byCode('FR'), byCode('ES'));
      expect(
        facts.kilometersBetween(france, spain),
        inInclusiveRange(600, 900),
      );
      expect(facts.directionFrom(france, spain), 5); // south-west
      expect(facts.directionFrom(spain, france), 1); // north-east
      // Across the date line, and not around the world.
      final (fiji, samoa) = (byCode('FJ'), byCode('WS'));
      expect(facts.kilometersBetween(fiji, samoa), lessThan(1500));
      expect(facts.directionFrom(fiji, samoa), inInclusiveRange(1, 2));
      for (final language in AppLanguage.values) {
        expect(AppStrings.of(language).directions.split(','), hasLength(8));
      }
    });
  });

  testWidgets('the country field suggests, then refuses unknown names', (
    tester,
  ) async {
    final chosen = <String>[];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CountryField(
            countries: playable,
            language: lang,
            onSubmitted: (c) => chosen.add(c.cca2),
          ),
        ),
      ),
    );
    Future<void> type(String text) async {
      await tester.enterText(find.byType(TextField), text);
      await tester.pumpAndSettle();
      await tester.testTextInput.receiveAction(TextInputAction.unspecified);
      await tester.pumpAndSettle();
      // The next country can be typed without another click.
      expect(tester.testTextInput.hasAnyClients, isTrue);
    }

    await type('Niger'); // not Nigeria
    await type('franc');
    await type('USA');
    expect(chosen, ['NE', 'FR', 'US']);
    await type('Atlantis');
    expect(find.text(l10n.unknownCountry), findsOneWidget);
    expect(chosen, hasLength(3));

    await tester.enterText(find.byType(TextField), 'guinea');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Papua New Guinea'));
    await tester.pumpAndSettle();
    expect(chosen.last, 'PG');

    await tester.enterText(find.byType(TextField), 'moroc');
    await tester.tap(find.byIcon(Icons.check));
    await tester.pumpAndSettle();
    expect(chosen.last, 'MA');
  });

  testWidgets('higher or lower ends on the first mistake', (tester) async {
    await open(
      tester,
      const HigherLowerPage(
        language: lang,
        setup: QuizSetup(questionCount: 50, standardCount: 50),
      ),
    );
    List<Country> pair() => [
      for (final flag in tester.widgetList<CountryFlag>(
        find.byType(CountryFlag),
      ))
        flag.country,
    ];
    Country most() {
      final people = find.text(l10n.morePeople).evaluate().isNotEmpty;
      num value(Country c) => people ? c.population : c.area;
      final [a, b] = pair();
      expect(
        max(value(a), value(b)) / min(value(a), value(b)),
        greaterThan(1.19),
      );
      return value(a) > value(b) ? a : b;
    }

    for (var i = 1; i <= 5; i++) {
      await tap(tester, most().countryName);
      expect(find.text('Score: $i'), findsOneWidget);
      await tap(tester, l10n.next);
    }
    await tap(tester, pair().firstWhere((c) => c != most()).countryName);
    expect(find.text(l10n.next), findsNothing);
    await tap(tester, l10n.seeResults);
    expect(find.text('You scored 5 out of 50'), findsOneWidget);
  });

  group('mystery country', () {
    testWidgets('each clue costs a point', (tester) async {
      await open(
        tester,
        const MysteryCountryPage(
          language: lang,
          setup: QuizSetup(questionCount: 5, standardCount: 5),
        ),
      );
      expect(find.text(l10n.continent), findsOneWidget);
      expect(find.text(l10n.languages), findsNothing);
      for (var i = 0; i < 5; i++) {
        await tap(tester, l10n.nextClue);
      }
      final secrets = playable.where(
        (c) => find.text(c.capital.join(', ')).evaluate().isNotEmpty,
      );
      final secret = secrets.single;
      // A wrong guess gives the last clue.
      guess(tester, playable.firstWhere((c) => c != secret));
      await tester.pumpAndSettle();
      expect(find.textContaining('It is not'), findsOneWidget);
      expect(find.byType(CountryFlag), findsOneWidget);
      guess(tester, secret);
      await tester.pumpAndSettle();
      expect(find.text('Score: 1'), findsOneWidget);
      await tap(tester, l10n.next);
      expect(find.text('2 / 5'), findsOneWidget);
      expect(find.text(l10n.languages), findsNothing);
    });

    test('the country of the day changes, and all of them come', () {
      final start = DateTime(2026, 12, 19);
      Country of(int day) => MysteryCountryPage.countryOfTheDay(
        [...playable]..shuffle(),
        DateTime(start.year, start.month, start.day + day),
      );
      expect(of(0), of(0));
      expect({for (var day = 0; day < 195; day++) of(day)}, hasLength(195));
    });
  });

  group('7 tries', () {
    test('compares lists and numbers', () {
      const compare = CountryTriesPage.compareSets;
      expect(compare(['a', 'b'], ['b', 'a']), Match.exact);
      expect(compare(['a'], ['b', 'a']), Match.partial);
      expect(compare(['a'], ['b']), Match.none);
      expect(CountryTriesPage.compareNumbers(1, 2), Match.higher);
      expect(CountryTriesPage.compareNumbers(2, 1), Match.lower);
      expect(CountryTriesPage.compareNumbers(2, 2), Match.exact);
    });

    testWidgets('the 7th wrong try ends the round', (tester) async {
      await open(
        tester,
        const CountryTriesPage(
          language: lang,
          setup: QuizSetup(
            continent: Continent.southAmerica,
            questionCount: 5,
            standardCount: 5,
          ),
        ),
      );
      final pool = playable.where((c) => c.continent == Continent.southAmerica);
      var tries = 0;
      for (final country in pool) {
        guess(tester, country);
        await tester.pumpAndSettle();
        tries++;
        if (find.text(l10n.next).evaluate().isNotEmpty) break;
        // The same one again costs nothing.
        guess(tester, country);
        await tester.pumpAndSettle();
        expect(find.text(l10n.alreadyTried), findsOneWidget);
        expect(find.text('Tries left: ${7 - tries}'), findsOneWidget);
      }
      final found = find.textContaining('Correct!').evaluate().isNotEmpty;
      expect(tries, found ? lessThanOrEqualTo(7) : 7);
      expect(find.text('Score: ${found ? 8 - tries : 0}'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await expectLater(tester, meetsGuideline(textContrastGuideline));
    });
  });

  group('border journey', () {
    final routes = BorderRoutes(playable);

    test('finds the shortest routes', () {
      final from = routes.from(byCode('PT'));
      expect(from[byCode('PL')]!.map((c) => c.cca2), [
        'PT',
        'ES',
        'FR',
        'DE',
        'PL',
      ]);
      expect(from, isNot(contains(byCode('JP'))));
      expect(from, isNot(contains(byCode('BR'))));
      const points = BorderJourneyPage.pointsFor;
      expect(points(steps: 4, shortest: 4), 3);
      expect(points(steps: 6, shortest: 4), 2);
      expect(points(steps: 7, shortest: 4), 1);
    });

    testWidgets('a mistake is a step, then the shortest route arrives', (
      tester,
    ) async {
      await open(
        tester,
        const BorderJourneyPage(
          language: lang,
          setup: QuizSetup(questionCount: 5, standardCount: 5),
        ),
      );
      final goal = tester
          .widget<Text>(find.textContaining(RegExp('^From ')))
          .data!;
      final match = RegExp(r'^From (.*) to (.*)$').firstMatch(goal)!;
      final route = routes.from(named(match[1]!))[named(match[2]!)]!;
      expect(route.length, inInclusiveRange(4, 8));

      guess(tester, byCode('NZ'));
      await tester.pumpAndSettle();
      expect(find.textContaining('have no common border'), findsOneWidget);
      for (final country in route.skip(1)) {
        guess(tester, country);
        await tester.pumpAndSettle();
      }
      expect(find.text('Steps: ${route.length}'), findsOneWidget);
      expect(find.text('Score: 2'), findsOneWidget);
      await tap(tester, l10n.next);
      await tap(tester, l10n.dontKnow);
      expect(find.textContaining(l10n.shortestRoute), findsOneWidget);
      expect(find.text('Score: 2'), findsOneWidget);
    });
  });

  group('flashcards', () {
    test('come back later and later, and a missed one the same day', () async {
      final cards = await Flashcards.load('flagCards');
      final random = Random(1);
      List<String> pick(int today, [int count = 2]) =>
          cards.pick(['a', 'b', 'c'], count, today: today, random: random);

      await cards.answer('a', known: true, today: 100);
      await cards.answer('b', known: false, today: 100);
      expect(pick(100, 1), ['b']); // to review
      expect(pick(100), ['b', 'c']); // then a new one
      expect(pick(101), unorderedEquals(['a', 'b']));
      await cards.answer('a', known: true, today: 101);
      await cards.answer('b', known: true, today: 101);
      expect(pick(103), ['b', 'c']); // a: 3 days later
      expect(pick(104), ['b', 'a']);

      final again = await Flashcards.load('flagCards');
      expect(again.pick(['a', 'b'], 1, today: 102, random: random), ['b']);
      expect(
        (await Flashcards.load(
          'mapCards',
        )).pick(['a'], 1, today: 100, random: random),
        ['a'],
      );
    });

    test('an unreadable progress starts again', () async {
      for (final json in ['{', '[]', '{"a":1}']) {
        SharedPreferences.setMockInitialValues({'flashcards_x': json});
        final cards = await Flashcards.load('x');
        expect(cards.pick(['a'], 1, today: 1, random: Random()), [
          'a',
        ], reason: json);
      }
    });

    for (final deck in [
      GameMode.flagCards,
      GameMode.capitalCards,
      GameMode.mapCards,
    ]) {
      testWidgets('${deck.name}: a missed card comes back', (tester) async {
        await open(
          tester,
          FlashcardsPage(
            language: lang,
            setup: QuizSetup(mode: deck, questionCount: 2),
          ),
        );
        await tap(tester, l10n.showAnswer);
        await tap(tester, l10n.notYet);
        expect(find.text('0 / 2'), findsOneWidget);
        for (var i = 0; i < 2; i++) {
          await tap(tester, l10n.showAnswer);
          await tap(tester, l10n.knewIt);
        }
        expect(find.text(l10n.cardsDone), findsOneWidget);
        expect(find.text('Known the first time: 1 of 2'), findsOneWidget);
      });
    }
  });
}
