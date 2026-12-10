import 'package:example/widgets/controls.dart';
import 'package:material_ui/material_ui.dart';
import 'package:glow_container/glow_container.dart';

/// Glow palettes to pick from. Every palette has distinct colors, so each
/// step of the color count slider adds a new one.
const Map<String, List<Color>> glowPalettes = {
  'Rainbow': [
    Colors.red,
    Colors.orange,
    Colors.yellow,
    Colors.lightGreen,
    Colors.green,
    Colors.teal,
    Colors.cyan,
    Colors.blue,
    Colors.indigo,
    Colors.purple,
  ],
  'Ocean': [
    Colors.blue,
    Colors.cyan,
    Colors.teal,
    Colors.indigo,
    Colors.lightBlue,
  ],
  'Sunset': [
    Colors.deepOrange,
    Colors.orange,
    Colors.pink,
    Colors.purple,
    Colors.amber,
  ],
  'Neon': [
    Color(0xFF39FF14),
    Colors.pinkAccent,
    Colors.cyanAccent,
    Colors.yellowAccent,
    Colors.purpleAccent,
  ],
  'Mono': [Colors.white, Colors.grey, Colors.black],
};

class GeneralTab extends StatelessWidget {
  final bool showGlowingBorder;
  final ValueChanged<bool> onShowGlowingBorderChanged;
  final GlowLocation glowLocation;
  final ValueChanged<GlowLocation> onGlowLocationChanged;
  final String palette;
  final ValueChanged<String> onPaletteChanged;
  final int numberOfColors;
  final ValueChanged<int> onNumberOfColorsChanged;
  final double glowRadius;
  final ValueChanged<double> onGlowRadiusChanged;
  final double opacity;
  final ValueChanged<double> onOpacityChanged;

  const GeneralTab({
    super.key,
    required this.showGlowingBorder,
    required this.onShowGlowingBorderChanged,
    required this.glowLocation,
    required this.onGlowLocationChanged,
    required this.palette,
    required this.onPaletteChanged,
    required this.numberOfColors,
    required this.onNumberOfColorsChanged,
    required this.glowRadius,
    required this.onGlowRadiusChanged,
    required this.opacity,
    required this.onOpacityChanged,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final paletteLength = glowPalettes[palette]!.length;
    return TabBody(
      children: [
        const Text(
          "Glow Location",
          style: TextStyle(fontWeight: FontWeight.w400, fontSize: 18),
        ),
        const SizedBox(height: 8),
        LayoutBuilder(
          builder: (context, constraints) {
            final selected = [
              glowLocation.outer,
              glowLocation.border,
              glowLocation.inner,
            ];
            return ToggleButtons(
              // Each part toggles on its own, so every combination can be
              // tried.
              onPressed: (int index) {
                selected[index] = !selected[index];
                onGlowLocationChanged(
                  GlowLocation(
                    outer: selected[0],
                    border: selected[1],
                    inner: selected[2],
                  ),
                );
              },
              isSelected: selected,
              constraints: BoxConstraints.expand(
                // The first frame can have a zero width; never go negative.
                width: ((constraints.maxWidth - 2 * 4) / 3).clamp(
                  0.0,
                  double.infinity,
                ),
                height: 40,
              ),
              borderRadius: BorderRadius.circular(8),
              selectedBorderColor: colorScheme.primary,
              selectedColor: colorScheme.onPrimary,
              fillColor: colorScheme.primary,
              children: const [
                Text('outer', style: TextStyle(fontSize: 14)),
                Text('border', style: TextStyle(fontSize: 14)),
                Text('inner', style: TextStyle(fontSize: 14)),
              ],
            );
          },
        ),
        const SizedBox(height: 16),
        LabeledSwitch(
          label: "Enable glowing border",
          value: showGlowingBorder,
          onChanged: onShowGlowingBorderChanged,
        ),
        LabeledDropdown<String>(
          label: "Palette",
          value: palette,
          options: {for (final name in glowPalettes.keys) name: name},
          onChanged: onPaletteChanged,
        ),
        LabeledSlider(
          label: "N. colors",
          value: numberOfColors.toDouble(),
          min: 1,
          max: paletteLength.toDouble(),
          divisions: paletteLength - 1,
          fractionDigits: 0,
          onChanged: (value) => onNumberOfColorsChanged(value.round()),
        ),
        LabeledSlider(
          label: "Glow radius",
          value: glowRadius,
          min: 0,
          max: 20,
          onChanged: onGlowRadiusChanged,
        ),
        LabeledSlider(
          label: "Opacity",
          value: opacity,
          min: 0,
          max: 1,
          fractionDigits: 2,
          onChanged: onOpacityChanged,
        ),
      ],
    );
  }
}
