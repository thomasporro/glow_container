import 'package:flutter/widgets.dart';

/// {@template gl_glow_location}
/// Defines which parts of the container are drawn with the gradient.
///
/// * [outer] - A glow outside the container.
/// * [border] - A gradient border. When false, the border uses
///   `ContainerOptions.borderSide`.
/// * [inner] - A glow inside the container, drawn over its content.
///
/// Use a preset such as [GlowLocation.both] or combine the parts freely, for
/// example `GlowLocation(outer: true, inner: true)`.
/// {@endtemplate}
@immutable
class GlowLocation {
  /// Creates a glow location from the parts to draw.
  const GlowLocation({
    this.outer = false,
    this.border = false,
    this.inner = false,
  });

  /// Glow outside the container and gradient border.
  static const GlowLocation both = GlowLocation(outer: true, border: true);

  /// Only the gradient border.
  static const GlowLocation borderOnly = GlowLocation(border: true);

  /// Only the glow outside the container.
  static const GlowLocation outerOnly = GlowLocation(outer: true);

  /// Only the glow inside the container, drawn over its content.
  static const GlowLocation innerOnly = GlowLocation(inner: true);

  /// Glow outside and inside the container, and gradient border.
  static const GlowLocation all = GlowLocation(
    outer: true,
    border: true,
    inner: true,
  );

  /// Whether the glow outside the container is drawn.
  final bool outer;

  /// Whether the border is drawn with the gradient.
  final bool border;

  /// Whether the glow inside the container is drawn, over its content.
  final bool inner;

  @override
  bool operator ==(Object other) =>
      other is GlowLocation &&
      other.outer == outer &&
      other.border == border &&
      other.inner == inner;

  @override
  int get hashCode => Object.hash(outer, border, inner);

  @override
  String toString() =>
      'GlowLocation(outer: $outer, border: $border, inner: $inner)';
}
