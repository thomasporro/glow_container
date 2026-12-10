/// A container with an animated, glowing gradient around its border.
///
/// [GlowContainer] draws a gradient of [GlowContainer.gradientColors] that
/// rotates around a box. The glow can be drawn outside the box, as its
/// border, inside it, or any combination, chosen with [GlowLocation]. The box
/// itself is configured with [ContainerOptions], which takes the same
/// parameters as a `Container`, and the glow follows its size, rounded
/// corners, border and transform.
///
/// ```dart
/// GlowContainer(
///   gradientColors: const [
///     Color(0xFF2196F3),
///     Color(0xFF9C27B0),
///     Color(0xFFE91E63),
///   ],
///   glowRadius: 12,
///   glowLocation: GlowLocation.both,
///   containerOptions: ContainerOptions(
///     width: 200,
///     height: 80,
///     borderRadius: BorderRadius.circular(16),
///     backgroundColor: const Color(0xFF000000),
///   ),
///   child: const Center(child: Text('Glowing')),
/// )
/// ```
///
/// The main options:
///
/// * [GlowContainer.glowRadius] sets how far the glow spreads.
/// * [GlowContainer.rotationDuration] and
///   [GlowContainer.enableRotationAnimation] control the rotation.
/// * [GlowContainer.showAnimatedBorder] fades the glow in and out, over
///   [GlowContainer.transitionDuration].
/// * [GlowLocation] picks the parts to draw: [GlowLocation.outer],
///   [GlowLocation.border] and [GlowLocation.inner].
///
/// The library depends only on `package:flutter/widgets.dart`, so it works
/// with Material, Cupertino or neither.
library;

export 'src/glow_container.dart';
export 'src/options/container_options.dart';
export 'src/properties/glow_location.dart';
