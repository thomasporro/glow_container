import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glow_container/glow_container.dart';
import 'package:glow_container/src/animated_border_painter.dart';

const Color _halfRed = Color(0x80FF0000);
const Color _halfBlue = Color(0x800000FF);
const double _half = 0x80 / 0xFF;

Widget _app({
  List<Color> gradientColors = const <Color>[_halfRed, _halfBlue],
  BorderSide borderSide = const BorderSide(),
  GlowLocation glowLocation = GlowLocation.both,
  bool showAnimatedBorder = true,
  bool enableRotationAnimation = true,
  Duration rotationDuration = const Duration(seconds: 2),
  Duration transitionDuration = const Duration(milliseconds: 300),
  EdgeInsetsGeometry? margin,
  TextDirection textDirection = TextDirection.ltr,
  Widget child = const SizedBox(),
}) => Directionality(
  textDirection: textDirection,
  child: Center(
    child: GlowContainer(
      gradientColors: gradientColors,
      glowLocation: glowLocation,
      showAnimatedBorder: showAnimatedBorder,
      enableRotationAnimation: enableRotationAnimation,
      rotationDuration: rotationDuration,
      transitionDuration: transitionDuration,
      containerOptions: ContainerOptions(
        width: 100,
        height: 100,
        borderSide: borderSide,
        margin: margin,
      ),
      child: child,
    ),
  ),
);

class _CountingPainter extends CustomPainter {
  int paints = 0;

  @override
  void paint(Canvas canvas, Size size) => paints++;

  @override
  bool shouldRepaint(_CountingPainter oldDelegate) => false;
}

AnimatedBorderPainter _painterOf(WidgetTester tester) =>
    tester
            .widget<CustomPaint>(
              find
                  .descendant(
                    of: find.byType(GlowContainer),
                    matching: find.byType(CustomPaint),
                  )
                  .first,
            )
            .painter!
        as AnimatedBorderPainter;

Color _borderColorOf(WidgetTester tester) {
  final Container container = tester.widget<Container>(
    find.descendant(
      of: find.byType(GlowContainer),
      matching: find.byType(Container),
    ),
  );
  final BoxDecoration decoration = container.decoration! as BoxDecoration;
  return (decoration.border! as Border).top.color;
}

void main() {
  group('color alpha', () {
    testWidgets('translucent gradient colors stay translucent', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(_app());

      for (final Color c in _painterOf(tester).gradientColors) {
        expect(c.a, closeTo(_half, 0.01));
      }
    });

    testWidgets('a transparent outerOnly border stays transparent', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        _app(
          glowLocation: GlowLocation.outerOnly,
          borderSide: const BorderSide(color: Color(0x00000000)),
        ),
      );

      expect(_borderColorOf(tester).a, 0);
    });

    testWidgets('a translucent static border keeps its alpha', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        _app(
          showAnimatedBorder: false,
          borderSide: const BorderSide(color: _halfRed),
        ),
      );

      expect(_borderColorOf(tester).a, closeTo(_half, 0.01));
      for (final Color c in _painterOf(tester).gradientColors) {
        expect(c.a, 0);
      }
    });
  });

  group('accessibility', () {
    testWidgets('screen readers only find the child', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        _app(
          glowLocation: GlowLocation.all,
          child: Semantics(label: 'Save', button: true),
        ),
      );

      expect(
        tester.semantics.simulatedAccessibilityTraversal().map(
          (SemanticsNode node) => node.label,
        ),
        <String>['Save'],
      );
    });

    testWidgets('the glow does not block taps on the child', (
      WidgetTester tester,
    ) async {
      int taps = 0;
      await tester.pumpWidget(
        _app(
          glowLocation: GlowLocation.all,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => taps++,
          ),
        ),
      );

      final Rect box = tester.getRect(find.byType(GestureDetector));
      await tester.tapAt(box.center);
      // Under the inner glow.
      await tester.tapAt(box.topLeft + const Offset(2, 2));
      expect(taps, 2);
    });
  });

  // transientCallbackCount counts running tickers: > 0 means an animation is
  // still playing, 0 means every controller is stopped.
  group('animation state', () {
    const Duration fade = Duration(milliseconds: 300);

    double angleOf(WidgetTester tester) => _painterOf(tester).angle;

    testWidgets(
      'hiding the border keeps rotating during the fade, then stops',
      (WidgetTester tester) async {
        await tester.pumpWidget(_app());
        expect(tester.binding.transientCallbackCount, greaterThan(0));

        await tester.pumpWidget(_app(showAnimatedBorder: false));
        await tester.pump(fade ~/ 2);
        final double midFadeAngle = angleOf(tester);
        await tester.pump(const Duration(milliseconds: 50));
        expect(angleOf(tester), isNot(midFadeAngle));

        await tester.pump(fade);
        expect(tester.binding.transientCallbackCount, 0);
      },
    );

    testWidgets('showing the border again restarts the rotation', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(_app(showAnimatedBorder: false));
      expect(tester.binding.transientCallbackCount, 0);

      await tester.pumpWidget(_app());
      await tester.pump(fade * 2);
      expect(tester.binding.transientCallbackCount, greaterThan(0));
    });

    testWidgets('showing the border mid-fade does not stop the rotation', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(_app());
      await tester.pumpWidget(_app(showAnimatedBorder: false));
      await tester.pump(fade ~/ 2);

      await tester.pumpWidget(_app());
      await tester.pump(fade * 2);
      expect(tester.binding.transientCallbackCount, greaterThan(0));
    });

    testWidgets('a new rotationDuration changes the speed while rotating', (
      WidgetTester tester,
    ) async {
      const Duration step = Duration(milliseconds: 100);
      await tester.pumpWidget(_app());
      final double start = angleOf(tester);
      await tester.pump(step);
      final double slow = angleOf(tester) - start;

      await tester.pumpWidget(
        _app(rotationDuration: const Duration(seconds: 1)),
      );
      final double restart = angleOf(tester);
      await tester.pump(step);
      final double fast = angleOf(tester) - restart;

      expect(fast / slow, closeTo(2, 0.01));
    });

    testWidgets('a new transitionDuration is used by the next fade', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(_app());
      await tester.pumpWidget(
        _app(
          showAnimatedBorder: false,
          transitionDuration: const Duration(seconds: 1),
        ),
      );

      // Past the old 300 ms, the new fade is only half done.
      await tester.pump(const Duration(milliseconds: 500));
      expect(_painterOf(tester).fade.value, closeTo(0.5, 0.01));

      await tester.pump(const Duration(milliseconds: 500));
      expect(_painterOf(tester).fade.value, 1);
    });

    testWidgets('disabling rotation stops the ticker and freezes the angle', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(_app());
      await tester.pumpWidget(_app(enableRotationAnimation: false));
      expect(tester.binding.transientCallbackCount, 0);

      final double angle = angleOf(tester);
      await tester.pump(const Duration(seconds: 1));
      expect(angleOf(tester), angle);
    });

    for (final (String name, FakeAccessibilityFeatures features)
        in const <(String, FakeAccessibilityFeatures)>[
          ('reduceMotion', FakeAccessibilityFeatures(reduceMotion: true)),
          (
            'disableAnimations',
            FakeAccessibilityFeatures(disableAnimations: true),
          ),
        ]) {
      testWidgets('$name keeps the glow visible but still', (
        WidgetTester tester,
      ) async {
        addTearDown(tester.platformDispatcher.clearAllTestValues);
        tester.platformDispatcher.accessibilityFeaturesTestValue = features;

        await tester.pumpWidget(_app());
        expect(tester.binding.transientCallbackCount, 0);
        expect(_painterOf(tester).fade.value, 0);

        // A rebuild must not restart it.
        await tester.pumpWidget(
          _app(rotationDuration: const Duration(seconds: 1)),
        );
        expect(tester.binding.transientCallbackCount, 0);
      });

      testWidgets('toggling $name stops and restarts the rotation', (
        WidgetTester tester,
      ) async {
        addTearDown(tester.platformDispatcher.clearAllTestValues);
        await tester.pumpWidget(_app());
        expect(tester.binding.transientCallbackCount, greaterThan(0));

        tester.platformDispatcher.accessibilityFeaturesTestValue = features;
        await tester.pump();
        expect(tester.binding.transientCallbackCount, 0);

        tester.platformDispatcher.accessibilityFeaturesTestValue =
            const FakeAccessibilityFeatures();
        await tester.pump();
        expect(tester.binding.transientCallbackCount, greaterThan(0));
      });
    }

    testWidgets('reduceMotion keeps the full fade', (
      WidgetTester tester,
    ) async {
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(reduceMotion: true);
      await tester.pumpWidget(_app());

      await tester.pumpWidget(_app(showAnimatedBorder: false));
      await tester.pump(fade ~/ 2);
      expect(_painterOf(tester).fade.value, closeTo(0.5, 0.01));

      await tester.pump(fade ~/ 2);
      expect(_painterOf(tester).fade.value, 1);
    });

    testWidgets('disableAnimations makes the fade nearly instant', (
      WidgetTester tester,
    ) async {
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      await tester.pumpWidget(_app());

      await tester.pumpWidget(_app(showAnimatedBorder: false));
      await tester.pump(const Duration(milliseconds: 20));
      expect(_painterOf(tester).fade.value, 1);
    });

    // The painter listens to the rotation itself: a rebuild would create a new
    // painter, so the same instance means the widget was not rebuilt.
    testWidgets('rotating repaints without rebuilding', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(_app());
      final AnimatedBorderPainter painter = _painterOf(tester);
      final double angle = painter.angle;

      await tester.pump(const Duration(milliseconds: 100));

      expect(_painterOf(tester), same(painter));
      expect(painter.angle, isNot(angle));
    });

    testWidgets('rotating does not repaint the child', (
      WidgetTester tester,
    ) async {
      final _CountingPainter counter = _CountingPainter();
      await tester.pumpWidget(_app(child: CustomPaint(painter: counter)));
      final int paints = counter.paints;

      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump(const Duration(milliseconds: 100));

      expect(counter.paints, paints);
    });

    testWidgets('a single color never starts the rotation', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(_app(gradientColors: const <Color>[_halfRed]));
      expect(tester.binding.transientCallbackCount, 0);
    });
  });

  group('paint order', () {
    CustomPaint paintOf(WidgetTester tester) => tester.widget<CustomPaint>(
      find
          .descendant(
            of: find.byType(GlowContainer),
            matching: find.byType(CustomPaint),
          )
          .first,
    );

    GlowLocation? locationOf(CustomPainter? painter) =>
        (painter as AnimatedBorderPainter?)?.glowLocation;

    // A background color is painted between the two painters, so it can never
    // cover the gradient border.
    testWidgets('both: glow behind the box, gradient border over it', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(_app());

      expect(locationOf(paintOf(tester).painter), GlowLocation.outerOnly);
      expect(
        locationOf(paintOf(tester).foregroundPainter),
        GlowLocation.borderOnly,
      );
    });

    testWidgets('borderOnly: no glow painter', (WidgetTester tester) async {
      await tester.pumpWidget(_app(glowLocation: GlowLocation.borderOnly));

      expect(paintOf(tester).painter, isNull);
      expect(
        locationOf(paintOf(tester).foregroundPainter),
        GlowLocation.borderOnly,
      );
    });

    testWidgets('outerOnly: no border painter', (WidgetTester tester) async {
      await tester.pumpWidget(_app(glowLocation: GlowLocation.outerOnly));

      expect(locationOf(paintOf(tester).painter), GlowLocation.outerOnly);
      expect(paintOf(tester).foregroundPainter, isNull);
    });

    testWidgets('innerOnly: inner glow over the child, static border', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(_app(glowLocation: GlowLocation.innerOnly));

      expect(paintOf(tester).painter, isNull);
      expect(
        locationOf(paintOf(tester).foregroundPainter),
        GlowLocation.innerOnly,
      );
      expect(_borderColorOf(tester), const BorderSide().color);
    });

    testWidgets('all: outer glow behind, border and inner glow over', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(_app(glowLocation: GlowLocation.all));

      expect(locationOf(paintOf(tester).painter), GlowLocation.outerOnly);
      expect(
        locationOf(paintOf(tester).foregroundPainter),
        const GlowLocation(border: true, inner: true),
      );
    });
  });

  test('GlowLocation compares by value', () {
    // Built at runtime, so not canonicalized to the const presets.
    GlowLocation of({bool outer = false, bool border = false}) =>
        GlowLocation(outer: outer, border: border);

    expect(of(outer: true, border: true), GlowLocation.both);
    expect(of(outer: true, border: true).hashCode, GlowLocation.both.hashCode);
    expect(of(outer: true), isNot(GlowLocation.both));
  });

  test('GlowLocation describes its parts', () {
    expect(
      GlowLocation.both.toString(),
      'GlowLocation(outer: true, border: true, inner: false)',
    );
  });

  group('margin', () {
    // A mix of EdgeInsets and EdgeInsetsDirectional: 16 all around, plus 24
    // on the start side.
    final EdgeInsetsGeometry mixed = const EdgeInsets.all(16)
        .add(const EdgeInsetsDirectional.only(start: 24));

    final Finder paint = find.descendant(
      of: find.byType(GlowContainer),
      matching: find.byType(CustomPaint),
    );

    Offset offsetInWidget(WidgetTester tester) =>
        tester.getTopLeft(paint.first) -
        tester.getTopLeft(find.byType(GlowContainer));

    testWidgets('the glow is painted on the visible box, not the margin', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(_app(margin: mixed));

      expect(tester.getSize(paint.first), const Size(100, 100));
      expect(offsetInWidget(tester), const Offset(40, 16));
    });

    testWidgets('a directional margin follows right-to-left layouts', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        _app(margin: mixed, textDirection: TextDirection.rtl),
      );

      expect(tester.getSize(paint.first), const Size(100, 100));
      expect(offsetInWidget(tester), const Offset(16, 16));
    });
  });

  group('container parameters', () {
    Widget app(
      ContainerOptions options, {
      TextDirection textDirection = TextDirection.ltr,
    }) => Directionality(
      textDirection: textDirection,
      child: Align(
        alignment: Alignment.topLeft,
        child: GlowContainer(
          gradientColors: const <Color>[_halfRed, _halfBlue],
          containerOptions: options,
          child: const SizedBox(),
        ),
      ),
    );

    final Finder paint = find.descendant(
      of: find.byType(GlowContainer),
      matching: find.byType(CustomPaint),
    );

    BoxDecoration decorationOf(WidgetTester tester) =>
        tester
                .widget<Container>(
                  find.descendant(
                    of: find.byType(GlowContainer),
                    matching: find.byType(Container),
                  ),
                )
                .decoration!
            as BoxDecoration;

    testWidgets('a directional border radius reaches the painter resolved', (
      WidgetTester tester,
    ) async {
      const BorderRadiusDirectional radius = BorderRadiusDirectional.only(
        topStart: Radius.circular(16),
      );
      await tester.pumpWidget(
        app(
          const ContainerOptions(width: 100, height: 100, borderRadius: radius),
          textDirection: TextDirection.rtl,
        ),
      );

      expect(
        _painterOf(tester).borderRadius,
        const BorderRadius.only(topRight: Radius.circular(16)),
      );
      expect(decorationOf(tester).borderRadius, radius);
    });

    testWidgets('decoration fields are passed to the container', (
      WidgetTester tester,
    ) async {
      const LinearGradient gradient = LinearGradient(
        colors: <Color>[_halfRed, _halfBlue],
      );
      const List<BoxShadow> shadows = <BoxShadow>[BoxShadow(blurRadius: 4)];
      const BoxDecoration foreground = BoxDecoration(color: _halfRed);
      await tester.pumpWidget(
        app(
          const ContainerOptions(
            width: 100,
            height: 100,
            gradient: gradient,
            boxShadow: shadows,
            backgroundBlendMode: BlendMode.multiply,
            foregroundDecoration: foreground,
          ),
        ),
      );

      final BoxDecoration decoration = decorationOf(tester);
      expect(decoration.gradient, gradient);
      expect(decoration.boxShadow, shadows);
      expect(decoration.backgroundBlendMode, BlendMode.multiply);
      expect(
        tester
            .widget<Container>(
              find.descendant(
                of: find.byType(GlowContainer),
                matching: find.byType(Container),
              ),
            )
            .foregroundDecoration,
        foreground,
      );
    });

    testWidgets('the transform moves the glow with the box, not the margin', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        app(
          ContainerOptions(
            width: 100,
            height: 100,
            margin: const EdgeInsets.all(16),
            transform: Matrix4.translationValues(10, 20, 0),
          ),
        ),
      );

      expect(
        tester.getTopLeft(paint.first) -
            tester.getTopLeft(find.byType(GlowContainer)),
        const Offset(26, 36),
      );
    });

    testWidgets('transformAlignment sets the origin of the transform', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        app(
          ContainerOptions(
            width: 100,
            height: 100,
            transform: Matrix4.diagonal3Values(0.5, 0.5, 1),
            transformAlignment: Alignment.center,
          ),
        ),
      );

      // Scaled by half around the center: the corner moves in by a quarter.
      expect(tester.getTopLeft(paint.first), const Offset(25, 25));
    });
  });

  group('painter', () {
    const List<Color> colors = <Color>[_halfRed, _halfBlue];
    const Size size = Size(100, 100);

    AnimatedBorderPainter painter({
      BorderSide? borderSide,
      GlowLocation glowLocation = GlowLocation.borderOnly,
    }) => AnimatedBorderPainter(
      colors: colors,
      borderSide: borderSide,
      glowLocation: glowLocation,
    );

    test('BorderSide.none draws no border', () {
      expect(
        (Canvas canvas) =>
            painter(borderSide: BorderSide.none).paint(canvas, size),
        paintsNothing,
      );
    });

    test('a zero-width solid border is still drawn as a hairline', () {
      expect(
        (Canvas canvas) =>
            painter(borderSide: const BorderSide(width: 0)).paint(canvas, size),
        paints..rrect(strokeWidth: 0),
      );
    });

    // Flutter multiplies a shader by the paint color's alpha, so any color
    // other than opaque would fade the gradient border a second time.
    test('the border gradient is not faded a second time', () {
      expect(
        (Canvas canvas) =>
            painter(borderSide: const BorderSide(width: 2)).paint(canvas, size),
        paints..drrect(color: const Color(0xFF000000)),
      );
    });

    // The inner glow is a ring outside the box, blurred and clipped to it, so
    // only the blur reaches inside (like BlurStyle.outer, mirrored). Nothing
    // solid is drawn inside the box. Then the border goes on top.
    test('inner glow: blurred ring outside the box, then the border', () {
      final RRect inside = RRect.fromRectAndRadius(
        (Offset.zero & size).deflate(2),
        Radius.zero,
      );
      expect(
        (Canvas canvas) => painter(
          borderSide: const BorderSide(width: 2),
          glowLocation: const GlowLocation(border: true, inner: true),
        ).paint(canvas, size),
        paints
          ..clipRRect(rrect: inside)
          ..drrect(outer: inside.inflate(6), inner: inside)
          ..drrect(),
      );
    });

    test('inner glow with glowRadius 0 draws nothing', () {
      expect(
        (Canvas canvas) => AnimatedBorderPainter(
          colors: colors,
          glowRadius: 0,
          glowLocation: GlowLocation.innerOnly,
        ).paint(canvas, size),
        paintsNothing,
      );
    });

    test('each corner keeps its own radius', () {
      const BorderRadius radius = BorderRadius.only(
        topLeft: Radius.circular(16),
        bottomRight: Radius.circular(4),
      );
      expect(
        (Canvas canvas) => AnimatedBorderPainter(
          colors: colors,
          borderRadius: radius,
          borderSide: const BorderSide(width: 0),
          glowLocation: GlowLocation.borderOnly,
        ).paint(canvas, size),
        paints..rrect(rrect: radius.toRRect(Offset.zero & size)),
      );
    });

    test('a fully faded painter draws nothing', () {
      expect(
        (Canvas canvas) => AnimatedBorderPainter(
          colors: colors,
          fade: kAlwaysCompleteAnimation,
          glowLocation: GlowLocation.all,
        ).paint(canvas, size),
        paintsNothing,
      );
    });

    // The widget builds a new colors list on every build.
    test('equal colors in a new list do not repaint', () {
      expect(
        AnimatedBorderPainter(
          colors: List<Color>.of(colors),
          glowLocation: GlowLocation.borderOnly,
        ).shouldRepaint(painter()),
        isFalse,
      );
    });

    test('changing only glowLocation repaints', () {
      expect(
        painter(glowLocation: GlowLocation.outerOnly).shouldRepaint(painter()),
        isTrue,
      );
    });
  });
}
