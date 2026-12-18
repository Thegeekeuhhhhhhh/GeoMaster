import 'dart:ui';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geo_master/enums/app_language.dart';
import 'package:geo_master/l10n/app_strings.dart';
import 'package:geo_master/widgets/small_country_dot_painter.dart';
import 'package:geo_master/widgets/zoomable_map.dart';

void main() {
  const mapSize = Size(1000, 500);
  const dot = Offset(600, 200);
  late MapTransform transform;
  late SmallCountryDotPainter dots;
  late FocusNode answer;

  Widget app(Size frame, {Brightness brightness = Brightness.light}) =>
      MaterialApp(
        theme: ThemeData(brightness: brightness),
        home: Scaffold(
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox.fromSize(
                size: frame,
                child: ZoomableMap(
                  svg:
                      '<svg xmlns="http://www.w3.org/2000/svg" '
                      'viewBox="0 0 1000 500"><path d="M0 0h9v9z"/></svg>',
                  size: mapSize,
                  semanticsLabel: 'Map',
                  l10n: AppStrings.of(AppLanguage.english),
                  marks: (t) {
                    transform = t as MapTransform;
                    return dots = SmallCountryDotPainter(
                      dotPositions: const {'MT': dot},
                      correctCodes: const {'mt'},
                      finished: false,
                      pulse: kAlwaysCompleteAnimation,
                      transform: t,
                    );
                  },
                ),
              ),
              TextField(autofocus: true, focusNode: answer),
            ],
          ),
        ),
      );

  setUp(() => answer = FocusNode());

  Future<void> tapIcon(WidgetTester tester, IconData icon) async {
    await tester.tap(find.byIcon(icon), kind: PointerDeviceKind.mouse);
    await tester.pumpAndSettle();
  }

  Offset onScreen(Offset point) =>
      MatrixUtils.transformPoint(transform.value, point);

  /// Along each axis, the map covers the frame or is centered in it.
  void expectInFrame(Size frame) {
    final map = MatrixUtils.transformRect(
      transform.value,
      Offset.zero & mapSize,
    );
    void axis(double start, double end, double frame) {
      if (end - start <= frame) {
        expect(start, closeTo(frame - end, 0.01));
      } else {
        expect(start, lessThan(0.01));
        expect(end, greaterThan(frame - 0.01));
      }
    }

    axis(map.left, map.right, frame.width);
    axis(map.top, map.bottom, frame.height);
  }

  testWidgets('the buttons zoom around the center, then show the whole map', (
    tester,
  ) async {
    await tester.pumpWidget(app(const Size(400, 400)));
    expect(onScreen(Offset.zero), offsetMoreOrLessEquals(const Offset(0, 100)));

    await tapIcon(tester, Icons.zoom_in);
    await tapIcon(tester, Icons.zoom_in);
    final center = transform.toScene(const Offset(200, 200));
    expect(center, offsetMoreOrLessEquals(const Offset(500, 250)));
    // 0.4 to fit, 4 times bigger. The dot moves with the map, not its size.
    expect(onScreen(dot), offsetMoreOrLessEquals(const Offset(360, 120)));
    expect(
      (Canvas canvas) => dots.paint(canvas, const Size(400, 400)),
      paints..circle(x: 360, y: 120, radius: 5),
    );

    for (var i = 0; i < 6; i++) {
      await tapIcon(tester, Icons.zoom_in);
    }
    expect(transform.value.getMaxScaleOnAxis(), closeTo(0.4 * 16, 0.001));
    // Out of the frame: nothing is drawn over the rest of the page.
    expect(
      (Canvas canvas) => dots.paint(canvas, const Size(400, 400)),
      paintsNothing,
    );

    await tapIcon(tester, Icons.fit_screen);
    expect(onScreen(Offset.zero), offsetMoreOrLessEquals(const Offset(0, 100)));
    await tapIcon(tester, Icons.zoom_out);
    expect(onScreen(Offset.zero), offsetMoreOrLessEquals(const Offset(0, 100)));
    expect(answer.hasFocus, isTrue);
  });

  testWidgets('the wheel, a drag and a pinch never lose the map', (
    tester,
  ) async {
    const frame = Size(400, 400);
    await tester.pumpWidget(app(frame));

    const mouse = Offset(240, 180);
    final underMouse = transform.toScene(mouse);
    await tester.sendEventToBinding(
      const PointerScrollEvent(position: mouse, scrollDelta: Offset(0, -400)),
    );
    await tester.pump();
    expect(transform.value.getMaxScaleOnAxis(), greaterThan(0.8));
    expect(
      (transform.toScene(mouse) - underMouse).distance,
      lessThan(0.01),
      reason: 'the wheel zooms where the mouse is',
    );

    const drags = [
      Offset(3000, 3000),
      Offset(-3000, 0),
      Offset(0, -3000),
      Offset(50, 50),
    ];
    for (final by in drags) {
      await tester.flingFrom(
        const Offset(200, 200),
        by,
        2000,
        deviceKind: PointerDeviceKind.mouse,
      );
      await tester.pumpAndSettle();
      expectInFrame(frame);
    }
    expect(answer.hasFocus, isTrue);

    final before = transform.value.getMaxScaleOnAxis();
    final one = await tester.startGesture(const Offset(180, 200));
    final two = await tester.startGesture(const Offset(220, 200));
    await two.moveBy(const Offset(60, 0));
    await two.moveBy(const Offset(60, 0));
    await tester.pump();
    expect(transform.value.getMaxScaleOnAxis(), greaterThan(before));
    await two.moveBy(const Offset(-155, 0));
    await one.up();
    await two.up();
    await tester.pumpAndSettle();
    expectInFrame(frame);
  });

  testWidgets('opening the phone keyboard keeps the place on the map', (
    tester,
  ) async {
    await tester.pumpWidget(app(const Size(400, 400)));
    for (var i = 0; i < 3; i++) {
      await tapIcon(tester, Icons.zoom_in);
    }
    await tester.dragFrom(const Offset(200, 200), const Offset(90, 70));
    await tester.pumpAndSettle();
    final center = transform.toScene(const Offset(200, 200));
    final scale = transform.value.getMaxScaleOnAxis();

    for (final height in [120.0, 0.0, 120.0]) {
      await tester.pumpWidget(app(Size(400, height)));
      expect(tester.takeException(), isNull);
    }
    expect(
      (transform.toScene(const Offset(200, 60)) - center).distance,
      lessThan(0.01),
    );
    await tester.pumpWidget(app(const Size(400, 400)));
    expect(transform.value.getMaxScaleOnAxis(), closeTo(scale, 0.001));
    expect(
      (transform.toScene(const Offset(200, 200)) - center).distance,
      lessThan(0.01),
    );
  });

  testWidgets('the map can be zoomed with the keyboard alone', (tester) async {
    await tester.pumpWidget(app(const Size(400, 400)));
    answer.unfocus();
    await tester.pump();
    final zoomIn = find.ancestor(
      of: find.byIcon(Icons.zoom_in),
      matching: find.byType(IconButton),
    );
    bool focused() =>
        Focus.of(tester.element(find.byIcon(Icons.zoom_in))).hasPrimaryFocus;
    for (var i = 0; i < 10 && !focused(); i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
    }
    expect(zoomIn, findsOneWidget);
    expect(focused(), isTrue);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(transform.value.getMaxScaleOnAxis(), closeTo(0.8, 0.001));
    expect(focused(), isTrue);
  });

  for (final brightness in Brightness.values) {
    testWidgets('the buttons meet the guidelines (${brightness.name})', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        app(const Size(400, 400), brightness: brightness),
      );
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      expect(find.byTooltip('Zoom in'), findsOneWidget);
      expect(find.byTooltip('Zoom out'), findsOneWidget);
      expect(find.byTooltip('Show the whole map'), findsOneWidget);
      handle.dispose();
    });
  }
}
