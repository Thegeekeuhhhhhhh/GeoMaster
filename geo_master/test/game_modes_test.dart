import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geo_master/enums/app_language.dart';
import 'package:geo_master/enums/game_mode.dart';
import 'package:geo_master/l10n/app_strings.dart';
import 'package:geo_master/models/country.dart';
import 'package:geo_master/models/quiz_setup.dart';
import 'package:geo_master/models/us_state.dart';
import 'package:geo_master/pages/capitals_quiz_page.dart';
import 'package:geo_master/pages/flags_quiz_page.dart';
import 'package:geo_master/pages/home_page.dart';
import 'package:geo_master/pages/locate_countries_page.dart';
import 'package:geo_master/pages/locate_states_page.dart';
import 'package:geo_master/pages/us_capitals_quiz_page.dart';
import 'package:geo_master/services/country_service.dart';
import 'package:geo_master/services/us_states_service.dart';
import 'package:geo_master/widgets/choice_quiz.dart';
import 'package:geo_master/widgets/quiz_map.dart';
import 'package:geo_master/widgets/us_map.dart';
import 'package:geo_master/widgets/world_map.dart';
import 'package:geo_master/widgets/zoomable_map.dart';

void main() {
  const lang = AppLanguage.english;
  const typing = QuizSetup(mode: GameMode.type);
  List<dynamic> load(String table) =>
      jsonDecode(File('../data/$table.json').readAsStringSync()) as List;
  final countries = [
    for (final json in load('countries_data')) Country.fromJson(json),
  ];
  final playable = countries.where((c) => c.isPlayable).toList();
  final usMap = UsMap(File(UsMap.asset).readAsStringSync(), Brightness.light);
  final worldMap = WorldMap(
    File(WorldMap.asset).readAsStringSync(),
    playable,
    const ColorScheme.light(),
  );

  setUpAll(() {
    CountryService.memory = countries;
    USStatesService.memory = [
      for (final json in load('us_states_data'))
        USState.fromJson({
          ...json,
          'population': (json['population'] as num).toDouble(),
        }),
    ];
  });

  Future<ChoiceQuiz> open(WidgetTester tester, Widget page) async {
    await tester.pumpWidget(MaterialApp(home: page));
    await tester.pump();
    return tester.widget<ChoiceQuiz>(find.byType(ChoiceQuiz));
  }

  testWidgets('every answer shown can be typed', (tester) async {
    for (final language in AppLanguage.values) {
      for (final page in [
        FlagsQuizPage(language: language, setup: typing),
        CapitalsQuizPage(language: language, setup: typing),
        USCapitalsQuizPage(language: language, setup: typing),
      ]) {
        final quiz = await open(tester, page);
        expect(quiz.quizType, endsWith('_typed'));
        for (final question in quiz.questions) {
          expect(quiz.typed!.known, containsAll(question.accepted));
          // South Africa and Palestine show several capitals: one is enough.
          for (final name in question.labels[question.correctIndex].split(
            RegExp(r', (?!D\.C\.)'),
          )) {
            expect(question.accepted, contains(Country.normalize(name)));
          }
        }
      }
    }
  });

  testWidgets('an answer has several spellings', (tester) async {
    Future<Set<String>> accepted(Widget page, String name) async {
      final quiz = await open(tester, page);
      return quiz.questions
          .firstWhere((q) => (q.prompt as NamePrompt).name == name)
          .accepted;
    }

    const world = CapitalsQuizPage(language: lang, setup: typing);
    expect(await accepted(world, 'United States'), contains('washington'));
    expect(await accepted(world, 'Grenada'), contains('saintgeorges'));
    expect(await accepted(world, 'France'), {'paris', 'париж', 'パリ'});
    const states = USCapitalsQuizPage(language: lang, setup: typing);
    expect(await accepted(states, 'Minnesota'), {'stpaul', 'saintpaul'});

    final flags = await open(
      tester,
      const FlagsQuizPage(language: lang, setup: typing),
    );
    final romania = flags.questions.firstWhere(
      (q) => q.labels[q.correctIndex] == 'Romania',
    );
    expect(romania.accepted, containsAll(['romania', 'chad']));
    expect(romania.accepted, isNot(contains('moldova')));
  });

  testWidgets('a typed answer: typing mistake, wrong, unknown, right', (
    tester,
  ) async {
    await open(
      tester,
      const USCapitalsQuizPage(
        language: lang,
        setup: QuizSetup(mode: GameMode.type, questionCount: 10),
      ),
    );
    Future<void> answer(String text) async {
      await tester.enterText(find.byType(TextField), text);
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();
    }

    String capital() {
      final name = tester.widget<NamePrompt>(find.byType(NamePrompt)).name;
      return USStatesService.memory!.firstWhere((s) => s.name == name).capital;
    }

    await answer('Bostonn');
    expect(find.textContaining('No capital found'), findsOneWidget);
    expect(find.text('Next →'), findsNothing);

    await answer(capital() == 'Boston' ? 'Albany' : 'boston');
    expect(find.text('Wrong. The answer was: ${capital()}'), findsOneWidget);
    expect(find.text('Score: 0'), findsOneWidget);
    await tester.tap(find.text('Next →'));
    await tester.pump();

    await tester.tap(find.text("I don't know"));
    await tester.pump();
    expect(find.text('Wrong. The answer was: ${capital()}'), findsOneWidget);
    await tester.tap(find.text('Next →'));
    await tester.pump();

    await answer(' ${capital().toUpperCase()} ');
    expect(find.text('Correct!'), findsOneWidget);
    expect(find.text('Score: 1'), findsOneWidget);
  });

  test('each state on the map can be clicked and colored', () {
    final states = LocateStatesPage.askedStates();
    expect(states, hasLength(51));
    for (final state in states) {
      expect(usMap.at(usMap.anchor(state.id)!, 16), state.id);
      final colored = usMap.colored(usMap.svg, state.id, Colors.red);
      expect(colored, isNot(usMap.svg), reason: state.id);
    }
  });

  for (final (name, page, map, asset, wrong)
      in <(String, Widget, QuizMap, String, String)>[
        (
          'countries',
          const LocateCountriesPage(language: lang),
          worldMap,
          WorldMap.asset,
          'BR',
        ),
        (
          'states',
          const LocateStatesPage(language: lang),
          usMap,
          UsMap.asset,
          'TX',
        ),
      ]) {
    testWidgets('$name: click the place asked', (tester) async {
      rootBundle.clear();
      await tester.runAsync(() => rootBundle.loadString(asset));
      await tester.pumpWidget(MaterialApp(home: page));
      await tester.runAsync(pumpEventQueue);
      await tester.pumpAndSettle();
      expect(find.byType(TextField), findsNothing);
      expect(find.text('1 / 20'), findsOneWidget);

      final codes = {
        for (final c in playable)
          if (name == 'countries') c.countryName: c.cca2,
        for (final s in USStatesService.memory!)
          if (name == 'states') s.name: s.id,
      };
      Future<String> click([String? code]) async {
        final asked = tester
            .widgetList<Text>(find.byType(Text))
            .map((text) => codes[text.data])
            .nonNulls
            .first;
        final zoomable = tester.widget<ZoomableMap>(find.byType(ZoomableMap));
        // Zoomed in: a dot can hide a neighbour on the whole map.
        zoomable.transform!.zoomBy(16);
        zoomable.onTap!(map.anchor(code ?? asked)!);
        await tester.pumpAndSettle();
        return asked;
      }

      final asked = await click(wrong);
      expect(find.text('Score: ${asked == wrong ? 1 : 0}'), findsOneWidget);
      await tester.tap(find.text('Next →'));
      await tester.pumpAndSettle();
      await click();
      expect(find.textContaining('Correct!'), findsOneWidget);
    });
  }

  testWidgets('the mode is chosen before playing', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: HomePage(
          currentLanguage: lang,
          onLanguageChanged: (_) {},
          currentTheme: true,
          onThemeChanged: (_) {},
          l10n: AppStrings.of(lang),
        ),
      ),
    );
    await tester.pumpAndSettle();
    Future<void> tap(Finder finder) async {
      await tester.ensureVisible(finder);
      await tester.pumpAndSettle();
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    bool isSelected(String label) => tester
        .widget<ChoiceChip>(find.widgetWithText(ChoiceChip, label))
        .selected;

    await tap(find.text('US States'));
    expect(isSelected('Type the name') && isSelected('All (56)'), isTrue);
    await tap(find.text('Click on the map'));
    // Each mode has its own standard game.
    expect(isSelected('20'), isTrue);
    expect(find.textContaining('Standard game'), findsOneWidget);
    // Without the territories that the map does not show.
    expect(find.text('All (51)'), findsOneWidget);
    await tester.tap(find.text('Play'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(LocateStatesPage), findsOneWidget);
  });
}
