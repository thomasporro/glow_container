import 'package:flutter/widgets.dart';

/// Options for customizing the appearance and behavior of a rectangular
/// container used in the [GlowContainer].
class ContainerOptions {
  /// Creates options for customizing the appearance and behavior of a
  /// rectangular container used in the [GlowContainer].
  const ContainerOptions({
    this.width,
    this.height,
    this.borderRadius = BorderRadius.zero,
    this.padding,
    this.margin,
    this.clipBehavior = Clip.none,
    this.alignment,
    this.backgroundColor,
    this.constraints,
    this.borderSide = const BorderSide(),
    this.gradient,
    this.image,
    this.boxShadow,
    this.backgroundBlendMode,
    this.foregroundDecoration,
    this.transform,
    this.transformAlignment,
  });

  /// The width of the container.
  ///
  /// If null, the container default behavior will be used
  final double? width;

  /// The height of the container.
  ///
  /// If null, the container default behavior will be used
  final double? height;

  /// The border radius of the container. The glow follows it.
  ///
  /// Each corner can have its own radius, e.g. `BorderRadius.circular(8)` or
  /// `BorderRadiusDirectional.only(topStart: Radius.circular(16))`. Radii
  /// must not be negative. Defaults to [BorderRadius.zero].
  final BorderRadiusGeometry borderRadius;

  /// The padding of the container.
  ///
  /// If null, the container default behavior will be used
  final EdgeInsetsGeometry? padding;

  /// The margin of the container.
  ///
  /// If null, the container default behavior will be used
  final EdgeInsetsGeometry? margin;

  /// The clip behavior of the container.
  ///
  /// The default value is [Clip.none]
  final Clip clipBehavior;

  /// The alignment of the container.
  ///
  /// If null, the container default behavior will be used
  final AlignmentGeometry? alignment;

  /// The background color of the container.
  ///
  /// If null, the container default behavior will be used
  final Color? backgroundColor;

  /// The constraints of the container.
  ///
  /// If null, the container default behavior will be used
  final BoxConstraints? constraints;

  /// The characteristics of the border of the container.
  final BorderSide borderSide;

  /// A gradient painted as the background of the container.
  ///
  /// Painted over [backgroundColor], like [BoxDecoration.gradient].
  final Gradient? gradient;

  /// An image painted as the background of the container, over
  /// [backgroundColor] and [gradient], like [BoxDecoration.image].
  final DecorationImage? image;

  /// Shadows cast by the container, like [BoxDecoration.boxShadow].
  ///
  /// Shadows are painted over the outer glow.
  final List<BoxShadow>? boxShadow;

  /// The blend mode used to paint [backgroundColor] or [gradient] over what
  /// is behind the container, like [BoxDecoration.backgroundBlendMode].
  final BlendMode? backgroundBlendMode;

  /// A decoration painted over the child, like [Container.foregroundDecoration].
  ///
  /// The gradient border and the inner glow are painted over it.
  /// Like in a [Container], it is not rounded by [borderRadius]: give it its
  /// own, e.g. `BoxDecoration(borderRadius: ...)`, or its corners stick out.
  final Decoration? foregroundDecoration;

  /// A transform applied to the container, its glow and its border, like
  /// [Container.transform]. The [margin] is not transformed.
  final Matrix4? transform;

  /// The origin of [transform], relative to the size of the container, like
  /// [Container.transformAlignment].
  final AlignmentGeometry? transformAlignment;
}
