<p align="center">
  <img src="https://github.com/thomasporro/glow_container/raw/main/example/screenshots/social_preview.png" width="600" alt="GlowContainer: animated glowing borders for Flutter">
</p>

# Glow Container


<p align="center">
    <a href="https://pub.dev/packages/glow_container"><img src="https://img.shields.io/pub/v/glow_container.svg?color=blue" alt="Pub package"></a>
    <a href="https://pub.dev/packages/glow_container/score"><img src="https://img.shields.io/pub/points/glow_container" alt="Pub points"></a>
    <a href="https://opensource.org/license/BSD-3-Clause"><img src="https://img.shields.io/badge/License-BSD_3--Clause-orange.svg" alt="License: BSD-3-Clause"></a>
    <a href="https://codecov.io/gh/thomasporro/glow_container"><img src="https://codecov.io/gh/thomasporro/glow_container/graph/badge.svg" alt="Coverage"></a>
</p>


A Flutter container widget with an animated glow and rotating gradient border. Customizable colors, radius, speed and inner or outer glow for cards and buttons.

<div align="center">
  <img src="https://github.com/thomasporro/glow_container/raw/main/example/screenshots/glow_container.gif" alt="Glow Container Example">
</div>

## Features

- Rotating gradient glow with any number of colors, including translucent ones
- Glow outside the container, on its border, inside it, or any combination
- Adjustable glow radius, rotation speed and fade transition, and a switch to pause the rotation
- Respects the system's reduced motion setting: the glow stays, but stops rotating
- Rounded corners, also per corner, that the glow follows
- Every `Container` parameter: size, padding, margin, alignment, constraints, decoration, transform and more
- Depends only on `package:flutter/widgets.dart`, so it works with Material, Cupertino or neither

## Requirements

- Dart 3.13 or newer
- Flutter 3.47 or newer

```yaml
dependencies:
  glow_container: ^2.1.0
```

## Usage

Wrap your content in a `GlowContainer`. Here is a page with one:

```dart
import 'package:material_ui/material_ui.dart';
import 'package:glow_container/glow_container.dart';

class ExampleWidget extends StatelessWidget {
  const ExampleWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: GlowContainer(
          glowRadius: 20,
          gradientColors: [Colors.blue, Colors.purple, Colors.pink],
          rotationDuration: Duration(seconds: 3),
          glowLocation: GlowLocation.both,
          containerOptions: ContainerOptions(
            width: 200,
            height: 200,
            borderRadius: BorderRadius.circular(15),
            backgroundColor: Colors.black,
            borderSide: BorderSide(
              width: 1.0,
              color: Colors.black,
            ),
          ),
          transitionDuration: Duration(milliseconds: 300),
          showAnimatedBorder: true,
          child: Center(
            child: Text(
              'Glowing Container',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ),
      ),
    );
  }
}
```

This code is in [example_widget.dart](./example/lib/example_widget.dart).

The example uses `package:material_ui` for `Scaffold`, `Colors` and `Text`. `GlowContainer` itself needs only `package:flutter/widgets.dart`.

### Parameters

| Parameter | Default | Description |
| --- | --- | --- |
| `gradientColors` | required | Colors of the glow. They loop around the box; with one color the glow does not rotate. |
| `child` | required | The content, laid out like a `Container` child. Can be `null`. |
| `glowRadius` | `4.0` | How far the glow spreads. `0` draws no glow. |
| `glowLocation` | `GlowLocation.both` | Which parts glow: outside, border, inside. See [Glow location](#glow-location). |
| `showAnimatedBorder` | `true` | Show the glow. When set to `false`, it fades out to the plain `borderSide`. |
| `enableRotationAnimation` | `true` | Rotate the gradient. When `false`, the glow stays but stops moving. It also stops while the system asks for reduced motion. |
| `rotationDuration` | 2 seconds | Time for one full turn of the gradient. |
| `transitionDuration` | 300 ms | Length of the fade when `showAnimatedBorder` changes. |
| `containerOptions` | `ContainerOptions()` | Size, decoration and layout of the box. See [Container parameters](#container-parameters). |

### Glow location

`glowLocation` chooses which parts are drawn with the gradient. Combine them freely:

- `outer`: a glow outside the box, painted behind the container.
- `border`: a gradient border, painted over `ContainerOptions.backgroundColor`. When off, the border uses `ContainerOptions.borderSide`.
- `inner`: a glow inside the box, painted over the child.

```dart
GlowContainer(
  glowLocation: const GlowLocation(outer: true, inner: true),
  // ...
)
```

Presets: `GlowLocation.both` (default, outer + border), `outerOnly`, `borderOnly`, `innerOnly` and `all`.

A `borderSide` with `BorderStyle.none` (such as `BorderSide.none`) draws no border.

### Margin

`ContainerOptions.margin` is applied outside the glow's box, like `Container.margin`: the glow and the border follow the visible box, not the margin. Directional margins (`EdgeInsetsDirectional`, or a mix with `EdgeInsets`) follow the ambient `Directionality`.

### Container parameters

`ContainerOptions` takes the same parameters as `Container`: `width`, `height`, `padding`, `margin`, `alignment`, `constraints`, `clipBehavior`, `foregroundDecoration`, `transform` and `transformAlignment`. `backgroundColor` is `Container.color`.

Instead of a `decoration`, set its parts: `borderRadius` (any `BorderRadiusGeometry`, per corner), `borderSide`, `gradient`, `image`, `boxShadow` and `backgroundBlendMode`. The glow follows `borderRadius` and `borderSide`. `transform` is applied to the glow too, but not to the margin.

```dart
GlowContainer(
  gradientColors: [Colors.blue, Colors.purple, Colors.pink],
  glowLocation: GlowLocation.all,
  containerOptions: ContainerOptions(
    width: 200,
    height: 200,
    // Or per corner, e.g. BorderRadiusDirectional.only(topStart: ...).
    borderRadius: BorderRadius.circular(12),
    borderSide: BorderSide(width: 4),
    gradient: LinearGradient(colors: [Colors.teal, Colors.indigo]),
    boxShadow: [BoxShadow(color: Colors.black54, blurRadius: 8)],
    // Not rounded by borderRadius, like in a Container: give it its own.
    foregroundDecoration: BoxDecoration(
      color: Colors.white24,
      borderRadius: BorderRadius.circular(12),
    ),
    // The glow rotates with the box.
    transform: Matrix4.rotationZ(0.2),
    transformAlignment: Alignment.center,
  ),
  child: Text('Glowing Container'),
)
```

Paint order, from back to front: outer glow, `boxShadow`, background (`backgroundColor`, `gradient`, `image`), child, `foregroundDecoration`, inner glow, gradient border.

### Translucent colors

The alpha of `gradientColors` and of `ContainerOptions.borderSide.color` is kept, so translucent colors are drawn translucent, also during the border transition.

### Accessibility

The glow stops rotating while the system asks for reduced motion ("Reduce Motion" on iOS, "Remove animations" on Android), even with `enableRotationAnimation: true`. It stays visible and still fades in and out, though "Remove animations" makes the fade nearly instant. The setting is read from the system, so overriding `MediaQueryData.disableAnimations` has no effect: use `enableRotationAnimation: false` to stop the rotation yourself.

The glow is only decoration: screen readers skip it and it does not block taps on the child. Some things are up to your app:

- **Do not use the glow as the only signal.** If it means "selected" or "error", say it with text, an icon or `Semantics` too.
- **Keep text readable.** The inner glow is painted over the child, so add `padding` or lower `glowRadius` if it reaches the text.
- **Let people pause it.** The rotation never ends, so consider a switch in your app that sets `enableRotationAnimation`.
- **Avoid flashing.** A very short `rotationDuration` with strongly contrasting colors can flicker. Stay below three flashes per second.

## Example app

The [example app](./example) is a playground for every option, the one in the GIF above:

- **General**: glow location, palette, number of colors, glow radius and opacity.
- **Border**: width, radius, color and per-corner radius.
- **Container**: size, constraints, padding, margin, alignment, clip, background color, gradient, image, blend mode, shadow, foreground decoration, rotation and scale.
- **Animation**: rotation and transition speed, and pausing the rotation.
- The app bar previews the widget right to left and on a dark background.

```sh
cd example
flutter run
```

The package on pub.dev leaves out the example's platform folders. To run the example from a downloaded copy, run `flutter create .` in `example` first.

## Migrating from 1.x

- Upgrade to Dart 3.13 and Flutter 3.47.
- `AnimatedBorderPainter` is no longer exported. Use `GlowContainer`.
- `ContainerOptions.borderRadius` takes a `BorderRadiusGeometry`: replace `borderRadius: 15` with `borderRadius: BorderRadius.circular(15)`.
- `GlowLocation` is a class, not an enum. `both`, `outerOnly` and `borderOnly` still work. Replace `switch` statements and `shouldPaintBorder`/`shouldPaintGlow` with the `outer`, `border` and `inner` fields.
- Colors with an alpha below 1 were drawn opaque in 1.x and are now drawn translucent. Use opaque colors to keep the old look.

See the [CHANGELOG](./CHANGELOG.md) for the full list of changes.

## Contributing

Contributions are welcome! If you'd like to contribute to this project, please feel free to submit a pull request or open an [issue](https://github.com/thomasporro/glow_container/issues).
