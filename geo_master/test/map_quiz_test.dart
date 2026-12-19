import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geo_master/enums/app_language.dart';
import 'package:geo_master/models/country.dart';
import 'package:geo_master/models/us_state.dart';
import 'package:geo_master/pages/countries_map_page.dart';
import 'package:geo_master/pages/us_states_quiz_page.dart';
import 'package:geo_master/services/country_service.dart';
import 'package:geo_master/services/us_states_service.dart';
import 'package:geo_master/widgets/map_quiz.dart';
import 'package:geo_master/widgets/small_country_dot_painter.dart';
import 'package:path_drawing/path_drawing.dart';

void main() {
  const lang = AppLanguage.english;
  const countries = CountriesMapPage(language: lang);
  const states = USStatesQuizPage(language: lang);

  setUpAll(() {
    List<dynamic> load(String table) =>
        jsonDecode(File('../data/$table.json').readAsStringSync()) as List;
    CountryService.memory = [
      for (final json in load('countries_data')) Country.fromJson(json),
    ];
    USStatesService.memory = [
      for (final json in load('us_states_data'))
        USState.fromJson({
          ...json,
          'population': (json['population'] as num).toDouble(),
        }),
    ];
  });

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await settle(tester);
  }

  Future<void> open(
    WidgetTester tester,
    Widget quiz, [
    Brightness brightness = Brightness.light,
  ]) async {
    // Large assets are decoded in an isolate, which needs real time.
    await tester.runAsync(() async {
      await rootBundle.loadString('assets/world_map.svg');
      await rootBundle.loadString('assets/us_map.svg');
    });
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(brightness: brightness),
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute<void>(builder: (_) => quiz),
            ),
            child: const Text('Home'),
          ),
        ),
      ),
    );
    await tap(tester, find.text('Home'));
    await tester.runAsync(pumpEventQueue);
    await settle(tester);
  }

  String map(WidgetTester tester) =>
      (tester.widget<SvgPicture>(find.byType(SvgPicture)).bytesLoader
              as SvgStringLoader)
          .provideSvg(null);

  Future<void> giveUp(WidgetTester tester) async {
    await tap(tester, find.text('Give Up'));
    await tap(tester, find.widgetWithText(TextButton, 'Give Up').last);
    await tap(tester, find.text('Close'));
  }

  for (final (quiz, answer) in [(countries, 'France'), (states, 'Texas')]) {
    testWidgets('$answer: back asks only once a game is in progress', (
      tester,
    ) async {
      await open(tester, quiz);
      await tap(tester, find.byType(BackButton));
      expect(find.text('Home'), findsOneWidget);

      await tap(tester, find.text('Home'));
      await tester.enterText(find.byType(TextField), answer);
      await settle(tester);
      await tap(tester, find.byType(BackButton));
      await tap(tester, find.text('Keep playing'));
      expect(find.byWidget(quiz), findsOneWidget);

      await tester.binding.handlePopRoute();
      await settle(tester);
      await tap(tester, find.text('Leave'));
      expect(find.text('Home'), findsOneWidget);
    });

    testWidgets('$answer: a cancelled Give Up changes nothing', (tester) async {
      await open(tester, quiz);
      await tap(tester, find.text('Give Up'));
      await tap(tester, find.text('Keep playing'));
      expect(find.text('Missed'), findsNothing);
      expect(map(tester), isNot(contains(missedColor.svgHex)));
      await tester.enterText(find.byType(TextField), answer);
      await settle(tester);
      expect(find.textContaining('Score: 1 /'), findsOneWidget);
    });

    for (final brightness in Brightness.values) {
      testWidgets('$answer: giving up shows what was missed ($brightness)', (
        tester,
      ) async {
        await open(tester, quiz, brightness);
        await tester.enterText(find.byType(TextField), answer);
        await settle(tester);
        await giveUp(tester);

        expect(find.text('Missed'), findsOneWidget);
        expect(find.text('Small country'), findsNothing);
        final svg = map(tester);
        final total = quiz == countries
            ? CountryService.memory!.where((c) => c.isPlayable).length
            // 50 states, and D.C. twice: its shape and its circle.
            : 52;
        int count(Color color) =>
            'fill="${color.svgHex}"'.allMatches(svg).length;
        expect(count(guessedColor), 1);
        expect(count(missedColor), total - 1);

        // Leaving the map still gives the result, and with it the score.
        await tap(tester, find.byType(BackButton));
        expect(find.textContaining('You scored 1 out of'), findsOneWidget);
      });
    }
  }

  testWidgets('the dots of the small countries are explained, then missed', (
    tester,
  ) async {
    await open(tester, countries);
    expect(find.text('Small country'), findsOneWidget);
    await giveUp(tester);
    final dots = tester
        .widgetList<CustomPaint>(find.byType(CustomPaint))
        .map((p) => p.painter)
        .whereType<SmallCountryDotPainter>()
        .single;
    expect(dots.dotPositions, contains('MT'));
    expect(
      (Canvas canvas) => dots.paint(canvas, const Size(800, 600)),
      paints..circle(color: missedColor),
    );
  });

  testWidgets('the dot of Palestine is on the West Bank', (tester) async {
    await open(tester, countries);
    final dots = tester
        .widgetList<CustomPaint>(find.byType(CustomPaint))
        .map((p) => p.painter)
        .whereType<SmallCountryDotPainter>()
        .single;
    final path = RegExp(
      r'd="([^"]*)"\s+title="Palestinian',
    ).firstMatch(File('assets/world_map.svg').readAsStringSync())!.group(1)!;
    expect(parseSvgPathData(path).contains(dots.dotPositions['PS']!), isTrue);
  });

  testWidgets('a given up map fits a small phone with text at 200%', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await open(tester, countries);
    await giveUp(tester);
    expect(find.text('See Results'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
