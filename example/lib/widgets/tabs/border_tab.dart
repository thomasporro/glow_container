import 'package:example/widgets/controls.dart';
import 'package:material_ui/material_ui.dart';

const Map<String, Color> borderColors = {
  'Black': Colors.black,
  'White': Colors.white,
  'Grey': Colors.grey,
  'Amber': Colors.amber,
  'Transparent': Colors.transparent,
};

class BorderTab extends StatelessWidget {
  final double borderWidth;
  final ValueChanged<double> onBorderWidthChanged;
  final double borderRadius;
  final ValueChanged<double> onBorderRadiusChanged;
  final bool perCorner;
  final ValueChanged<bool> onPerCornerChanged;
  final Color borderColor;
  final ValueChanged<Color> onBorderColorChanged;

  const BorderTab({
    super.key,
    required this.borderWidth,
    required this.onBorderWidthChanged,
    required this.borderRadius,
    required this.onBorderRadiusChanged,
    required this.perCorner,
    required this.onPerCornerChanged,
    required this.borderColor,
    required this.onBorderColorChanged,
  });

  @override
  Widget build(BuildContext context) {
    return TabBody(
      children: [
        LabeledSlider(
          label: "Width",
          value: borderWidth,
          min: 1,
          max: 20,
          onChanged: onBorderWidthChanged,
        ),
        LabeledSlider(
          label: "Radius",
          value: borderRadius,
          min: 0,
          max: 40,
          onChanged: onBorderRadiusChanged,
        ),
        LabeledDropdown<Color>(
          label: "Color",
          value: borderColor,
          options: borderColors,
          onChanged: onBorderColorChanged,
        ),
        LabeledSwitch(
          label: "Only top start and bottom end corners",
          value: perCorner,
          onChanged: onPerCornerChanged,
        ),
      ],
    );
  }
}
