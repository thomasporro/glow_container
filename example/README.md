# Glow Container example

A minimal glowing container, from [example_widget.dart](lib/example_widget.dart):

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
            borderSide: BorderSide(width: 1.0, color: Colors.black),
          ),
          transitionDuration: Duration(milliseconds: 300),
          showAnimatedBorder: true,
          enableRotationAnimation: true,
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

## Playground

[main.dart](lib/main.dart) is an app with a control for every option: glow location, palettes, radius, opacity, border, every container parameter, animation speeds, and right-to-left and dark previews.

```sh
flutter run
```

The package on pub.dev leaves out this app's platform folders. In a downloaded copy, run `flutter create .` here first.
