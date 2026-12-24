import 'dart:math';
import 'dart:ui' show AccessibilityFeatures;

import 'package:flutter/widgets.dart';
import 'package:glow_container/src/animated_border_painter.dart';
import 'package:glow_container/src/options/container_options.dart';
import 'package:glow_container/src/properties/glow_location.dart';

/// A highly customizable Flutter widget that enhances a rectangular container
/// with an animated glowing border effect.
///
/// The [GlowContainer] combines custom painting and animation techniques to
/// create a dynamic, glowing border around a rectangular container. The glow
/// effect is achieved through a rotating gradient that follows the rectangular
/// container's borders, which can be customized in terms of colors, radius, and
/// animation timing.
///
/// Features:
/// * Rectangular container with animated gradient border and customizable
/// rotation speed
/// * Adjustable glow radius for controlling the spread of the effect around the
///  rectangle
/// * Multiple gradient colors support for rich visual effects along the
/// rectangular border
/// * Smooth transitions with configurable duration
/// * Optional border animation that can be toggled on/off
/// * Extensive container styling through [ContainerOptions] for the rectangular
/// shape
///
/// The border animation creates a continuous rotation effect along the
/// rectangular path using the provided [gradientColors], while the glow effect
/// is controlled by [glowRadius]. The widget ensures smooth state transitions
/// and proper resource cleanup.
class GlowContainer extends StatefulWidget {
  /// Create a widget that combines animation, painter in order to create a glow
  /// effect around a container.
  GlowContainer({
    required this.gradientColors,
    required this.child,
    this.glowRadius = 4.0,
    this.showAnimatedBorder = true,
    this.enableRotationAnimation = true,
    this.rotationDuration = const Duration(seconds: 2),
    this.transitionDuration = const Duration(milliseconds: 300),
    this.containerOptions = const ContainerOptions(),
    this.glowLocation = GlowLocation.both,
    super.key,
  }) : assert(
         gradientColors.isNotEmpty,
         'gradientColors must have at least 1 color',
       ),
       assert(glowRadius >= 0, 'glowRadius must be greater than or equal to 0'),
       assert(
         rotationDuration > Duration.zero,
         'rotationDuration must be greater than 0',
       ),
       assert(
         transitionDuration > Duration.zero,
         'transitionDuration must be greater than 0',
       );

  /// The list of colors used to create the glowing effect
  ///
  /// The first color is repeated at the end of the gradient, so the colors
  /// loop seamlessly around the border. With a single color the gradient does
  /// not rotate.
  final List<Color> gradientColors;

  /// Whether the animated border should be shown
  ///
  /// This variable is used to control whether to render the animated border or
  /// the static border described by [ContainerOptions.borderSide].
  final bool showAnimatedBorder;

  /// Whether the gradient rotation animation should play
  ///
  /// When set to false, the gradient stops rotating but the border and glow are
  /// still rendered with the [gradientColors].
  ///
  /// The gradient also stops rotating, whatever this value is, while the
  /// platform asks for reduced motion ("Reduce Motion" on iOS, "Remove
  /// animations" on Android).
  ///
  /// Default: true
  final bool enableRotationAnimation;

  /// The glow radius
  ///
  /// This will effect the size of the glow. By design the glow will be rendered
  /// outside of the widget borders.
  ///
  /// This value must be greater than or equal to 0. If [glowRadius] is 0, the
  /// glow will not be rendered.
  final double glowRadius;

  /// The duration of one rotation animation of the [gradientColors] along the
  /// container borders
  final Duration rotationDuration;

  /// The duration for the transition animation between the animated border and
  /// the static color.
  final Duration transitionDuration;

  /// The [child] contained by the container.
  ///
  /// If null, and if the [ContainerOptions.constraints] are unbounded or also
  /// null, the container will expand to fill all available space in its
  /// parent, unless the parent provides unbounded constraints, in which case
  /// the container will attempt to be as small as possible.
  final Widget? child;

  /// The options for the container
  final ContainerOptions containerOptions;

  /// The location of the glow in the container
  ///
  /// See [GlowLocation] for more information
  final GlowLocation glowLocation;

  @override
  State<GlowContainer> createState() => _GlowContainerState();
}

class _GlowContainerState extends State<GlowContainer>
    with TickerProviderStateMixin, WidgetsBindingObserver {
  // The rotation controller
  late AnimationController _rotationController;
  late Animation<double> _angleAnimation;

  // The transition controller: 0 shows the animated border, 1 the static one
  late AnimationController _transitionController;

  // iOS only sets reduceMotion, which MediaQuery does not expose.
  bool get _reduceMotion {
    final AccessibilityFeatures features =
        WidgetsBinding.instance.platformDispatcher.accessibilityFeatures;
    return features.disableAnimations || features.reduceMotion;
  }

  bool get _shouldRotate =>
      widget.showAnimatedBorder &&
      widget.gradientColors.length > 1 &&
      widget.enableRotationAnimation &&
      !_reduceMotion;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    _rotationController = AnimationController(
      vsync: this,
      duration: widget.rotationDuration,
    );

    _angleAnimation = Tween<double>(
      begin: 0,
      end: 2 * pi,
    ).animate(_rotationController);

    _transitionController = AnimationController(
      vsync: this,
      duration: widget.transitionDuration,
    );

    if (_shouldRotate) {
      _rotationController.repeat();
    }

    // If the widget's showAnimatedBorder is false, start on the static border
    if (!widget.showAnimatedBorder) {
      _transitionController.value = 1;
    }
  }

  @override
  void didUpdateWidget(covariant GlowContainer oldWidget) {
    super.didUpdateWidget(oldWidget);
    // A changed rotation duration needs `repeat()` again, even while the
    // controller is already animating.
    final bool shouldBeRotating = _shouldRotate;

    // The transition animation should start when this conditions are met:
    // 1. The Widget's showAnimatedBorder has changed its value to `true` or
    // `false`
    //
    // The direction of the transition it's controlled by the Widget's
    // showAnimatedBorder value
    final bool shouldStartTransitionAnimation =
        oldWidget.showAnimatedBorder != widget.showAnimatedBorder;

    if (oldWidget.rotationDuration != widget.rotationDuration) {
      _rotationController.duration = widget.rotationDuration;
    }

    if (oldWidget.transitionDuration != widget.transitionDuration) {
      _transitionController.duration = widget.transitionDuration;
    }

    // Updating the rotation animation
    if (!shouldBeRotating && _rotationController.isAnimating) {
      if (!shouldStartTransitionAnimation) {
        _rotationController.stop();
      }
    }
    if (shouldBeRotating &&
        (!_rotationController.isAnimating ||
            oldWidget.rotationDuration != widget.rotationDuration)) {
      _rotationController.repeat();
    }

    // Updating the transition animation
    if (shouldStartTransitionAnimation) {
      if (widget.showAnimatedBorder) {
        _transitionController.reverse();
      } else {
        _transitionController.forward().whenComplete(() {
          _rotationController.stop();
        });
      }
    }
  }

  @override
  void didChangeAccessibilityFeatures() {
    if (!_shouldRotate) {
      _rotationController.stop();
    } else if (!_rotationController.isAnimating) {
      _rotationController.repeat();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _rotationController.dispose();
    _transitionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ContainerOptions options = widget.containerOptions;

    // The first color is repeated at the end so the gradient loops seamlessly.
    final List<Color> colors = <Color>[
      ...widget.gradientColors,
      widget.gradientColors.first,
    ];

    // The painters listen to the controllers and repaint on their own, so the
    // rotation never rebuilds this widget.
    AnimatedBorderPainter painterFor(GlowLocation location) =>
        AnimatedBorderPainter(
          rotation: _angleAnimation,
          fade: _transitionController,
          borderRadius: options.borderRadius.resolve(
            Directionality.maybeOf(context),
          ),
          glowLocation: location,
          glowRadius: widget.glowRadius,
          colors: colors,
          borderSide: options.borderSide,
        );

    final BorderSide borderSide = options.borderSide;

    // Keeps the per-frame glow repaint from repainting the widgets around it.
    Widget current = RepaintBoundary(
      // The outer glow goes behind the box. The gradient border goes over
      // its background, like a Container border (Container pads the child by
      // the border width). The inner glow goes over the child.
      child: CustomPaint(
        painter: widget.glowLocation.outer
            ? painterFor(GlowLocation.outerOnly)
            : null,
        foregroundPainter:
            widget.glowLocation.border || widget.glowLocation.inner
            ? painterFor(
                GlowLocation(
                  border: widget.glowLocation.border,
                  inner: widget.glowLocation.inner,
                ),
              )
            : null,
        // Only the static border color follows the transition, so only the
        // short show/hide fade rebuilds the container.
        // Own layer, so the per-frame glow repaint reuses the box and child
        // instead of painting them again.
        child: RepaintBoundary(
          child: AnimatedBuilder(
            animation: _transitionController,
            builder: (BuildContext context, Widget? child) => Container(
              padding: options.padding,
              width: options.width,
              height: options.height,
              alignment: options.alignment,
              clipBehavior: options.clipBehavior,
              constraints: options.constraints,
              foregroundDecoration: options.foregroundDecoration,
              decoration: BoxDecoration(
                border: Border.all(
                  width: borderSide.width,
                  color: !widget.glowLocation.border
                      ? borderSide.color
                      : borderSide.color.withValues(
                          alpha:
                              borderSide.color.a * _transitionController.value,
                        ),
                  strokeAlign: borderSide.strokeAlign,
                  style: borderSide.style,
                ),
                borderRadius: options.borderRadius,
                color: options.backgroundColor,
                gradient: options.gradient,
                image: options.image,
                boxShadow: options.boxShadow,
                backgroundBlendMode: options.backgroundBlendMode,
              ),
              child: child,
            ),
            child: widget.child,
          ),
        ),
      ),
    );

    // Transform outside the painter so the glow moves with the box, and
    // inside the margin, like Container.
    if (options.transform != null) {
      current = Transform(
        transform: options.transform!,
        alignment: options.transformAlignment,
        child: current,
      );
    }

    // The margin wraps the painter, so the painter only ever sees the
    // visible box. Same as Container(margin:), which is a Padding too.
    return Padding(padding: options.margin ?? EdgeInsets.zero, child: current);
  }
}
