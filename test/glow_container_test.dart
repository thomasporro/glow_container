import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glow_container/glow_container.dart';

const Color _halfRed = Color(0x80FF0000);
const Color _halfBlue = Color(0x800000FF);
const double _half = 0x80 / 0xFF;

Widget _app({
  List<Color> gradientColors = const <Color>[_halfRed, _halfBlue],
  BorderSide borderSide = const BorderSide(),
  GlowLocation glowLocation = GlowLocation.both,
  bool showAnimatedBorder = true,
}) => Directionality(
  textDirection: TextDirection.ltr,
  child: Center(
    child: GlowContainer(
      gradientColors: gradientColors,
      glowLocation: glowLocation,
      showAnimatedBorder: showAnimatedBorder,
      containerOptions: ContainerOptions(
        width: 100,
        height: 100,
        borderSide: borderSide,
      ),
      child: const SizedBox(),
    ),
  ),
);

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
}
