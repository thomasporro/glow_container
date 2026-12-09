import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:glow_container/src/properties/glow_location.dart';

/// A custom painter used to draw a rotating gradient border around a
/// rectangular container.
class AnimatedBorderPainter extends CustomPainter {
  /// The constructor for the [AnimatedBorderPainter] class.
  ///
  /// Inside it uses the provided [rotation], [fade], [borderRadius],
  /// [borderSide], [glowRadius], and [colors] to draw a rotating gradient
  /// border around a
  /// rectangular container. In the specific it uses [SweepGradient] to create a
  /// gradient along the border of the container, and uses [MaskFilter.blur] to
  /// apply a blur effect to the gradient to create a glowing effect.
  ///
  /// The painter listens to [rotation] and [fade] and repaints on its own, so
  /// the widget using it does not have to rebuild on every frame.
  AnimatedBorderPainter({
    required this.colors,
    this.rotation = kAlwaysDismissedAnimation,
    this.fade = kAlwaysDismissedAnimation,
    this.borderRadius = BorderRadius.zero,
    this.glowRadius = 2.0,
    this.borderSide,
    this.glowLocation = GlowLocation.both,
  }) : assert(
         colors.length > 1,
         'AnimatedBorderPainter requires at least two colors to create a gradient',
       ),
       assert(
         glowRadius >= 0,
         'AnimatedBorderPainter glowRadius must be greater than or equal to 0',
       ),
       assert(
         <Radius>[
           borderRadius.topLeft,
           borderRadius.topRight,
           borderRadius.bottomLeft,
           borderRadius.bottomRight,
         ].every((Radius r) => r.x >= 0 && r.y >= 0),
         'AnimatedBorderPainter borderRadius must not be negative',
       ),
       _hiddenBorderSide = borderSide ?? const BorderSide(),
       super(repaint: Listenable.merge(<Listenable>[rotation, fade]));

  /// The radius of each corner of the border.
  ///
  /// Defaults to [BorderRadius.zero].
  final BorderRadius borderRadius;

  /// The angle of the gradient, in radians.
  ///
  /// Is it uses to determine the position of the colors along the border and
  /// the glowing effect.
  final Animation<double> rotation;

  /// How far the gradient has faded out: 0 fully visible, 1 hidden.
  final Animation<double> fade;

  /// The current angle of the gradient, read from [rotation].
  double get angle => rotation.value;

  /// The radius of the glowing effect.
  ///
  /// Defaults to 2.
  final double glowRadius;

  /// The colors of the gradient.
  ///
  /// The length of the list should be at least 2.
  ///
  /// The gradient is created using [SweepGradient] and is rotated by the
  /// provided [rotation] to create a rotating gradient.
  final List<Color> colors;

  /// The [colors] as painted right now: their alpha is scaled by [fade], so
  /// translucent colors stay translucent.
  List<Color> get gradientColors => <Color>[
    for (final Color c in colors) c.withValues(alpha: c.a * (1 - fade.value)),
  ];

  /// The border side used to correct render the border.
  final BorderSide? borderSide;

  /// The correct computed border side.
  final BorderSide _hiddenBorderSide;

  /// The glow location.
  ///
  /// It allows the user to decide where the effect is located.
  final GlowLocation glowLocation;

  @override
  void paint(Canvas canvas, Size size) {
    // Fully faded out: everything would be transparent, skip the blur work.
    if (fade.value >= 1) {
      return;
    }

    // The painter is exactly the size of the visible box: the widget applies
    // the margin outside of it.
    final Rect rect = Offset.zero & size;

    final RRect borderRect = borderRadius.toRRect(rect);

    final Shader shader = SweepGradient(
      colors: gradientColors,
      transform: GradientRotation(angle),
    ).createShader(rect);

    final Paint gradientPaint = Paint()..shader = shader;

    // The inner glow mirrors BlurStyle.outer: a ring lying just outside the
    // box is blurred and clipped to the inside, so the glow starts at half
    // strength on the edge and fades inward like the outer glow fades
    // outward. 3 sigma wide is enough for the blur to reach ~0. Drawn before
    // the border so the border stays crisp on top of it.
    if (glowLocation.inner && glowRadius > 0.0) {
      final RRect innerRect = borderRect.deflate(_hiddenBorderSide.strokeInset);
      final Paint innerPaint = Paint()
        ..shader = shader
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, glowRadius);
      canvas
        ..save()
        ..clipRRect(innerRect)
        ..drawDRRect(innerRect.inflate(glowRadius * 3), innerRect, innerPaint)
        ..restore();
    }

    if (glowLocation.border && _hiddenBorderSide.style != BorderStyle.none) {
      if (_hiddenBorderSide.width == 0.0) {
        gradientPaint
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.0;
        canvas.drawRRect(borderRect, gradientPaint);
      } else {
        gradientPaint.style = PaintingStyle.fill;
        final RRect inner = borderRect.deflate(_hiddenBorderSide.strokeInset);
        final RRect outer = borderRect.inflate(_hiddenBorderSide.strokeOutset);
        canvas.drawDRRect(outer, inner, gradientPaint);
      }
    }

    if (!glowLocation.outer || glowRadius == 0.0) {
      return;
    }

    final RRect glowRrect = borderRect.inflate(_hiddenBorderSide.strokeOutset);

    gradientPaint
      ..style = PaintingStyle.fill
      ..maskFilter = MaskFilter.blur(BlurStyle.outer, glowRadius);

    canvas.drawRRect(glowRrect, gradientPaint);
  }

  @override
  bool shouldRepaint(covariant AnimatedBorderPainter oldDelegate) =>
      oldDelegate.borderRadius != borderRadius ||
      oldDelegate.rotation != rotation ||
      oldDelegate.fade != fade ||
      oldDelegate.glowRadius != glowRadius ||
      !listEquals(oldDelegate.colors, colors) ||
      oldDelegate.borderSide != borderSide ||
      oldDelegate.glowLocation != glowLocation;
}
