# Glow Container


<p align="center">
    <a href="https://pub.dev/packages/glow_container"><img src="https://img.shields.io/pub/v/glow_container.svg?color=blue" alt="Pub package"></a>
    <a href="https://opensource.org/license/BSD-3-Clause"><img src="https://img.shields.io/badge/License-BSD_3--Clause-orange.svg" alt="License: BSD-3-Clause"></a>
</p>


A Flutter package that offers a highly customizable container widget with a captivating, dynamic glowing effect. This package enhances the visual appeal of your app's UI rectangular containers by adding an animated, luminous border to containers. Perfect for creating eye-catching buttons, cards, or any widget that needs an extra touch of elegance and interactivity.

<div align="center">
  <img src="https://github.com/thomasporro/glow_container/raw/main/example/screenshots/glow_container.gif" alt="Glow Container Example">
</div>

## Features

- Customizable glow colors
- Adjustable glow radius and spread
- Support for rectangular container shapes
- Animated glow effect with controllable duration
- Easy integration with existing Flutter widgets
- Support for gradient glow effects, outside the container, on its border, inside it, or any combination
- Customizable border properties (width, color, radius)
- Depends only on `package:flutter/widgets.dart`, so it works with Material, Cupertino or neither

## Requirements

- Dart 3.13 or newer
- Flutter 3.47 or newer

```yaml
dependencies:
  glow_container: ^2.0.0
```

## Usage

In this package you can create a glow container, here is an example of a page with the widget:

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

The following code is contained in the [ExampleWidget](./example/lib/example_widget.dart) file.

The example uses `package:material_ui` for `Scaffold`, `Colors` and `Text`. `GlowContainer` itself needs only `package:flutter/widgets.dart`.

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

The example app has controls for per-corner radius (Border tab), gradient, shadow, foreground, rotation and scale (Container tab).

### Translucent colors

The alpha of `gradientColors` and of `ContainerOptions.borderSide.color` is kept, so translucent colors are drawn translucent, also during the border transition.

## Migrating from 1.x

- Upgrade to Dart 3.13 and Flutter 3.47.
- `AnimatedBorderPainter` is no longer exported. Use `GlowContainer`.
- `ContainerOptions.borderRadius` takes a `BorderRadiusGeometry`: replace `borderRadius: 15` with `borderRadius: BorderRadius.circular(15)`.
- `GlowLocation` is a class, not an enum. `both`, `outerOnly` and `borderOnly` still work. Replace `switch` statements and `shouldPaintBorder`/`shouldPaintGlow` with the `outer`, `border` and `inner` fields.
- Colors with an alpha below 1 were drawn opaque in 1.x and are now drawn translucent. Use opaque colors to keep the old look.

See the [CHANGELOG](./CHANGELOG.md) for the full list of changes.

## Contributing

Contributions are welcome! If you'd like to contribute to this project, please feel free to submit a pull request or open an [issue](https://github.com/thomasporro/glow_container/issues).
