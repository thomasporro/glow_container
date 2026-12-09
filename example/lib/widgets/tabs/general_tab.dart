import 'package:material_ui/material_ui.dart';
import 'package:glow_container/glow_container.dart';

class GeneralTab extends StatelessWidget {
  final bool showGlowingBorder;
  final Function(bool) onShowGlowingBorderChanged;
  final GlowLocation glowLocation;
  final Function(GlowLocation) onGlowLocationChanged;
  final int numberOfColors;
  final Function(int) onNumberOfColorsChanged;
  final double glowRadius;
  final Function(double) onGlowRadiusChanged;
  final double opacity;
  final Function(double) onOpacityChanged;

  const GeneralTab({
    super.key,
    required this.showGlowingBorder,
    required this.onShowGlowingBorderChanged,
    required this.glowLocation,
    required this.onGlowLocationChanged,
    required this.numberOfColors,
    required this.onNumberOfColorsChanged,
    required this.glowRadius,
    required this.onGlowRadiusChanged,
    required this.opacity,
    required this.onOpacityChanged,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(8.0),
      children: [
        Container(
          padding: const EdgeInsets.all(8.0),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceContainer,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Glow Location",
                    style: TextStyle(fontWeight: FontWeight.w400, fontSize: 18),
                  ),
                  SizedBox(height: 8),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final selected = [
                        glowLocation.outer,
                        glowLocation.border,
                        glowLocation.inner,
                      ];
                      return ToggleButtons(
                        // Each part toggles on its own, so every combination
                        // can be tried.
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
                          // The first frame can have a zero width; never go
                          // negative.
                          width: ((constraints.maxWidth - 2 * 4) / 3).clamp(
                            0.0,
                            double.infinity,
                          ),
                          height: 40,
                        ),
                        borderRadius: BorderRadius.circular(8),
                        selectedBorderColor: Theme.of(context)
                            .colorScheme
                            .primary,
                        selectedColor: Theme.of(context).colorScheme.onPrimary,
                        fillColor: Theme.of(context).colorScheme.primary,
                        children: const [
                          Text('outer', style: TextStyle(fontSize: 14)),
                          Text('border', style: TextStyle(fontSize: 14)),
                          Text('inner', style: TextStyle(fontSize: 14)),
                        ],
                      );
                    },
                  ),
                ],
              ),
              SizedBox(height: 16),
              Row(
                children: [
                  Text(
                    "Enable glowing border",
                    style: TextStyle(fontWeight: FontWeight.w400, fontSize: 18),
                  ),
                  Spacer(),
                  Switch(
                    value: showGlowingBorder,
                    onChanged: onShowGlowingBorderChanged,
                  ),
                ],
              ),
              Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: Text(
                      "N. colors",
                      style: TextStyle(
                        fontWeight: FontWeight.w400,
                        fontSize: 18,
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 5,
                    child: Slider(
                      value: numberOfColors.toDouble(),
                      min: 1,
                      max: 10,
                      onChanged: (value) {
                        onNumberOfColorsChanged(value.toInt());
                      },
                    ),
                  ),
                  Expanded(
                    flex: 1,
                    child: Text(
                      numberOfColors.toString(),
                      style: TextStyle(
                        fontWeight: FontWeight.w400,
                        fontSize: 18,
                      ),
                      textAlign: TextAlign.right,
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: Text(
                      "Glow radius",
                      style: TextStyle(
                        fontWeight: FontWeight.w400,
                        fontSize: 18,
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 5,
                    child: Slider(
                      value: glowRadius,
                      min: 0,
                      max: 20,
                      onChanged: onGlowRadiusChanged,
                    ),
                  ),
                  Expanded(
                    flex: 1,
                    child: Text(
                      glowRadius.toStringAsFixed(1),
                      style: TextStyle(
                        fontWeight: FontWeight.w400,
                        fontSize: 18,
                      ),
                      textAlign: TextAlign.right,
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: Text(
                      "Opacity",
                      style: TextStyle(
                        fontWeight: FontWeight.w400,
                        fontSize: 18,
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 5,
                    child: Slider(
                      value: opacity,
                      min: 0,
                      max: 1,
                      onChanged: onOpacityChanged,
                    ),
                  ),
                  Expanded(
                    flex: 1,
                    child: Text(
                      opacity.toStringAsFixed(2),
                      style: TextStyle(
                        fontWeight: FontWeight.w400,
                        fontSize: 18,
                      ),
                      textAlign: TextAlign.right,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
