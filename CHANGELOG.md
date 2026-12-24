# Changelog

## 2.1.0

- The glow stops rotating while the system asks for reduced motion ("Reduce Motion" on iOS, "Remove animations" on Android). It stays visible, and rotates again when the setting is turned off.

## 2.0.0

### Breaking changes

- `GlowLocation` is now a class instead of an enum, so any combination of outer glow, gradient border and inner glow can be used, e.g. `GlowLocation(outer: true, inner: true)`. `GlowLocation.both`, `.outerOnly` and `.borderOnly` still exist as constants. Code that uses `switch` on it, `GlowLocation.values`, `.name`, or the `shouldPaintBorder`/`shouldPaintGlow` getters must change: use the `outer`, `border` and `inner` fields.
- Require Dart 3.13 and Flutter 3.47 or newer.
- `AnimatedBorderPainter` is no longer exported. It was an implementation detail of `GlowContainer`; use `GlowContainer` instead. Code that only uses `GlowContainer` is not affected.
- Translucent colors are now drawn translucent. The alpha of `gradientColors` and of `ContainerOptions.borderSide.color` used to be replaced during the border transition, so they were always drawn fully opaque.
- `ContainerOptions.borderRadius` is now a `BorderRadiusGeometry` instead of a `double`, so each corner can have its own radius and the glow follows it. Replace `borderRadius: 15` with `borderRadius: BorderRadius.circular(15)`.

### New features

- Inner glow: `GlowLocation.innerOnly`, or `inner: true` in any combination, draws the glow inside the container, over its child. `GlowLocation.all` draws all three parts.
- `ContainerOptions` supports the rest of the `Container` parameters: `foregroundDecoration`, `transform` and `transformAlignment`, plus the `BoxDecoration` fields `gradient`, `image`, `boxShadow` and `backgroundBlendMode`. The transform is applied to the glow too, so it moves with the box.

### Fixes

- The glow was drawn in the wrong place when `ContainerOptions.margin` mixed `EdgeInsets` and `EdgeInsetsDirectional` (for example `EdgeInsets.all(16).add(EdgeInsetsDirectional.only(start: 24))`).
- A transparent `borderSide` color with `GlowLocation.outerOnly` was drawn black.
- The gradient border was hidden under `ContainerOptions.backgroundColor`. It is now painted over the background, like a `Container` border.
- A border with `BorderStyle.none` (such as `BorderSide.none`) still drew a thin gradient line.
- Changing only `glowLocation` did not repaint the glow.
- A gradient border wider than 0 was faded twice: once by the transition and once more by the alpha of the first gradient color. It now fades together with the glow.

### Other changes

- Faster animation: the rotating glow now only repaints, inside its own `RepaintBoundary`, instead of rebuilding the whole widget on every frame.
- The box and its child have their own `RepaintBoundary` too, so the rotating glow no longer repaints them (including any `boxShadow` blur) on every frame.
- A rebuild with the same `gradientColors` no longer repaints the glow, and a fully hidden glow (`showAnimatedBorder: false`) skips its paint work.
- The package now imports only `package:flutter/widgets.dart` and `package:flutter/foundation.dart`, and depends on neither `material_ui` nor `cupertino_ui`.
- The example app uses `package:material_ui`, has a new opacity slider in the General tab, and lets you toggle outer, border and inner glow separately.
- The example app has a control for every option: glow palettes, border color, per-corner radius, and every container parameter (size, constraints, padding, margin, alignment, clip, background, gradient, image, blend mode, shadow, foreground decoration, rotation and scale). The app bar previews the widget right to left and on a dark background, and the app draws edge to edge.
- Added widget tests, for the package and for the example app.
- README: features, a parameter table, requirements, glow location, margin and translucent color behavior, the example app, and a migration guide from 1.x. New demo GIF.
- The published package leaves out the demo GIF and the example's platform folders, so it is 26 KB instead of 9 MB.

## 1.1.0

- zontreck: Implement #1: Animation rotation can now be turned off via a toggle

## 1.0.1

- Fix a bug on `animated_border_painter.dart` that led to a wrong behavior of the border around the glowing container when the `radius` parameter was set as 0.0.

## 1.0.0

- [BREAKING CHANGE] Removed the `borderWidth` and `borderColor` parameters from the ContainerOptions class. Use the `borderSide` parameter instead.

- Added the `glowLocation` parameter to the GlowContainer widget to control where the effect is located on the container.

- Updated the example to demonstrate the usage of the new `glowLocation` parameter.

## 0.1.0

- Fixed an issue where the border of the glowing container wouldn't adapt correctly to its radius when the `radius` parameter was lower than `thickness / 2`.

- Added the `borderSide` parameter to the ContainerOptions class to control the border style of the glowing container.

- Deprecated the ContainerOptions' `borderWidth` and `borderColor` parameters. Use the `borderSide` parameter instead. These parameters will be removed in a future version.

- Updated the example to demonstrate the usage of the new ContainerOptions' `borderSide` parameter.

## 0.0.5

- Fixed behaviour that led the glowing border to be displayed in the wrong position when the widget was created using the `ContainerOptions`' margin.

- Optmized the widget's performance

## 0.0.4

- Fixed behaviour that showed the glow when the widget was created with `showAnimatedBorder: false`

## 0.0.3

- Add docs to AnimatedBorderPainter

- Add assert to AnimatedBorderPainter to ensure the validity of the parameters

## 0.0.2

- Update pubspec.yaml and README.md

## 0.0.1

- Initial release
