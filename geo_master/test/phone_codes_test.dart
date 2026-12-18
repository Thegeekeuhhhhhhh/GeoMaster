import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geo_master/enums/app_language.dart';
import 'package:geo_master/models/country.dart';
import 'package:geo_master/pages/phone_codes_quiz_page.dart';
import 'package:geo_master/services/country_service.dart';
import 'package:geo_master/widgets/map_quiz.dart';
import 'package:geo_master/widgets/world_map.dart';
import 'package:geo_master/widgets/zoomable_map.dart';

void main() {
  final all = [
    for (final json
        in jsonDecode(File('../data/countries_data.json').readAsStringSync())
            as List)
      Country.fromJson(json),
  ];
  final playable = all.where((c) => c.isPlayable).toList();
  Country byCode(String cca2) => all.firstWhere((c) => c.cca2 == cca2);
  final raw = File('assets/world_map.svg').readAsStringSync();
  final map = WorldMap(raw, playable, const ColorScheme.light());

  setUp(() => CountryService.memory = all);

  group('calling codes', () {
    test('are short, and shared by the expected countries only', () {
      final countries = <String, Set<String>>{};
      for (final c in playable) {
        expect(
          c.callingCode,
          matches(r'^\+(1 \d{3}|\d{1,3})$'),
          reason: c.cca2,
        );
        expect(c.answersCallingCode(c.callingCode), isTrue, reason: c.cca2);
        countries.putIfAbsent(c.callingCode, () => {}).add(c.cca2);
      }
      countries.removeWhere((_, sharing) => sharing.length == 1);
      expect(countries, {
        '+1': {'US', 'CA'},
        '+7': {'RU', 'KZ'},
        '+39': {'IT', 'VA'},
      });
    });

    test('of a country are right for it, not for the others', () {
      expect(byCode('FR').callingCode, '+33');
      expect(byCode('DO').callingCode, '+1 809');
      List<String> right(String code) => [
        for (final c in playable)
          if (c.answersCallingCode(code)) c.cca2,
      ];
      expect(right('+33'), ['FR']);
      expect(right('+1 246'), ['BB']);
      // The Caribbean numbers also start with +1.
      expect(
        right('+1'),
        unorderedEquals([
          ...['US', 'CA', 'AG', 'BB', 'BS', 'DM', 'DO'],
          ...['GD', 'JM', 'KN', 'LC', 'TT', 'VC'],
        ]),
      );
      for (final c in playable) {
        if (c.iddRoot == '+1') continue;
        expect(right(c.callingCode).toSet(), {
          for (final other in playable)
            if (other.callingCode == c.callingCode) other.cca2,
        }, reason: c.cca2);
      }
    });
  });

  group('a click', () {
    test('finds each of the 195 countries', () {
      for (final c in playable) {
        expect(map.at(map.anchor(c.cca2)!, 16), c.cca2);
      }
    });

    test('finds a dot from a finger away, unless on another country', () {
      // The whole map on a phone.
      const scale = 0.35;
      final capeVerde = map.dots['CV']!;
      expect(map.at(capeVerde + const Offset(0, 20) / scale, scale), 'CV');
      expect(map.at(capeVerde + const Offset(0, 30) / scale, scale), isNull);

      final vatican = map.dots['VA']!;
      expect(map.at(vatican + const Offset(5, 0) / scale, scale), 'VA');
      // Near Rome, but a finger covers it: the country clicked wins.
      expect(map.at(vatican + const Offset(1, -2), 10), 'IT');
      expect(map.at(const Offset(5, 600), scale), isNull);
    });
  });

  group('the quiz', () {
    const page = PhoneCodesQuizPage(language: AppLanguage.english);

    Future<void> open(
      WidgetTester tester, [
      Brightness brightness = Brightness.light,
    ]) async {
      // Large assets are decoded in an isolate, which needs real time.
      rootBundle.clear();
      await tester.runAsync(() => rootBundle.loadString(WorldMap.asset));
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(brightness: brightness),
          home: page,
        ),
      );
      await tester.runAsync(pumpEventQueue);
      await tester.pumpAndSettle();
    }

    String code(WidgetTester tester) =>
        tester.widget<Text>(find.textContaining(RegExp(r'^\+'))).data!;
    Country wrong(WidgetTester tester) => [
      'JP',
      'BR',
    ].map(byCode).firstWhere((c) => !c.answersCallingCode(code(tester)));
    Country right(WidgetTester tester) =>
        playable.firstWhere((c) => c.callingCode == code(tester));
    MapTransform transform(WidgetTester tester) =>
        tester.widget<ZoomableMap>(find.byType(ZoomableMap)).transform!;
    Offset onScreen(WidgetTester tester, Country c) =>
        tester.getTopLeft(find.byType(ZoomableMap)) +
        MatrixUtils.transformPoint(
          transform(tester).value,
          map.anchor(c.cca2)!,
        );
    String svg(WidgetTester tester) =>
        (tester.widget<SvgPicture>(find.byType(SvgPicture)).bytesLoader
                as SvgStringLoader)
            .provideSvg(null);
    Matcher shows(Country c, Color color) =>
        contains('id="${c.cca2}" fill="${color.svgHex}"');

    testWidgets('colors a wrong click, then the right country', (tester) async {
      await open(tester);
      final (clicked, answer) = (wrong(tester), right(tester));
      await tester.tapAt(onScreen(tester, clicked));
      await tester.pumpAndSettle();

      expect(
        find.textContaining(RegExp('^Wrong.*${answer.countryName}')),
        findsOneWidget,
      );
      expect(
        find.textContaining('Your answer: ${clicked.countryName}'),
        findsOneWidget,
      );
      expect(svg(tester), shows(clicked, wrongColor));
      expect(svg(tester), shows(answer, guessedColor));
      expect(find.text('Score: 0'), findsOneWidget);

      // Only one answer per question.
      await tester.tapAt(onScreen(tester, answer));
      await tester.pumpAndSettle();
      expect(find.text('Score: 0'), findsOneWidget);

      await tester.tap(find.text('Next →'));
      await tester.pumpAndSettle();
      expect(find.text('2 / 20'), findsOneWidget);
      expect(svg(tester), isNot(contains(wrongColor.svgHex)));
      expect(svg(tester), isNot(contains(guessedColor.svgHex)));
    });

    testWidgets('a drag or a pinch is not a click', (tester) async {
      await open(tester);
      final center = onScreen(tester, byCode('CD'));
      await tester.dragFrom(center, const Offset(60, 0));
      await tester.pumpAndSettle();
      final one = await tester.startGesture(center);
      final two = await tester.startGesture(center + const Offset(60, 0));
      await two.moveBy(const Offset(40, 0));
      await two.moveBy(const Offset(40, 0));
      await one.up();
      await two.up();
      await tester.pumpAndSettle();
      expect(find.text('Next →'), findsNothing);
      expect(
        transform(tester).value.getMaxScaleOnAxis(),
        greaterThan(transform(tester).fit),
      );
      await tester.tapAt(onScreen(tester, byCode('CD')));
      await tester.pumpAndSettle();
      expect(find.text('Next →'), findsOneWidget);
    });

    testWidgets('can be played with the keyboard alone', (tester) async {
      await open(tester);
      tester
          .widget<TextField>(find.byType(TextField))
          .focusNode!
          .requestFocus();
      for (var i = 1; i <= 3; i++) {
        await tester.enterText(find.byType(TextField), 'Atlantis');
        await tester.testTextInput.receiveAction(TextInputAction.done);
        await tester.pumpAndSettle();
        expect(find.text('No country found with this name.'), findsOneWidget);

        final answer = right(tester);
        tester.testTextInput.enterText(answer.countryName);
        await tester.testTextInput.receiveAction(TextInputAction.done);
        await tester.pumpAndSettle();
        expect(find.textContaining('Correct!'), findsOneWidget);
        expect(find.text('Score: $i'), findsOneWidget);
        expect(svg(tester), shows(answer, guessedColor));

        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pumpAndSettle();
        expect(find.text('${i + 1} / 20'), findsOneWidget);
      }
    });

    testWidgets('shows the right country when it was out of sight', (
      tester,
    ) async {
      await open(tester);
      for (var i = 0; i < 4; i++) {
        await tester.tap(find.byIcon(Icons.zoom_in));
      }
      await tester.pumpAndSettle();
      final frame = tester.getRect(find.byType(ZoomableMap));
      while (frame.contains(onScreen(tester, right(tester)))) {
        await tester.dragFrom(frame.center, Offset(frame.width / 3, 0));
        await tester.pumpAndSettle();
      }
      final answer = right(tester);
      await tester.enterText(find.byType(TextField), wrong(tester).countryName);
      await tester.tap(find.byTooltip('Submit the answer'));
      await tester.pumpAndSettle();
      expect(
        tester
            .getRect(find.byType(ZoomableMap))
            .contains(onScreen(tester, answer)),
        isTrue,
      );
    });

    for (final brightness in Brightness.values) {
      testWidgets('meets the guidelines once answered (${brightness.name})', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        await open(tester, brightness);
        await tester.tapAt(onScreen(tester, wrong(tester)));
        await tester.pumpAndSettle();
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        handle.dispose();
      });
    }

    for (final size in const [Size(360, 740), Size(740, 360)]) {
      testWidgets('fits a phone of $size with text at 200%', (tester) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        tester.platformDispatcher.textScaleFactorTestValue = 2;
        addTearDown(tester.view.reset);
        addTearDown(tester.platformDispatcher.clearAllTestValues);
        await open(tester);
        expect(tester.takeException(), isNull);
        await tester.enterText(
          find.byType(TextField),
          wrong(tester).countryName,
        );
        await tester.testTextInput.receiveAction(TextInputAction.done);
        await tester.pumpAndSettle();
        expect(find.textContaining('Your answer:'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  });
}
