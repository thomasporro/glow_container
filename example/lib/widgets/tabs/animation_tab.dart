import 'package:example/widgets/controls.dart';
import 'package:material_ui/material_ui.dart';

class AnimationTab extends StatelessWidget {
  final Duration rotationDuration;
  final ValueChanged<Duration> onRotationDurationChanged;
  final Duration transitionDuration;
  final ValueChanged<Duration> onTransitionDurationChanged;
  final ValueChanged<bool> onChangeAnimated;
  final bool animated;

  const AnimationTab({
    super.key,
    required this.rotationDuration,
    required this.onRotationDurationChanged,
    required this.transitionDuration,
    required this.onTransitionDurationChanged,
    required this.onChangeAnimated,
    required this.animated,
  });

  @override
  Widget build(BuildContext context) {
    return TabBody(
      children: [
        LabeledSlider(
          label: "Rotation speed (ms)",
          value: rotationDuration.inMilliseconds.toDouble(),
          min: 500,
          max: 5000,
          fractionDigits: 0,
          onChanged: (value) =>
              onRotationDurationChanged(Duration(milliseconds: value.round())),
        ),
        LabeledSlider(
          label: "Transition speed (ms)",
          value: transitionDuration.inMilliseconds.toDouble(),
          min: 100,
          max: 1000,
          fractionDigits: 0,
          onChanged: (value) => onTransitionDurationChanged(
            Duration(milliseconds: value.round()),
          ),
        ),
        LabeledSwitch(
          label: "Animated",
          value: animated,
          onChanged: onChangeAnimated,
        ),
      ],
    );
  }
}
