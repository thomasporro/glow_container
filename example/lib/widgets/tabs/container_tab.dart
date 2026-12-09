import 'package:example/widgets/controls.dart';
import 'package:material_ui/material_ui.dart';

class ContainerTab extends StatelessWidget {
  final double width;
  final ValueChanged<double> onWidthChanged;
  final double height;
  final ValueChanged<double> onHeightChanged;
  final bool constrained;
  final ValueChanged<bool> onConstrainedChanged;
  final double padding;
  final ValueChanged<double> onPaddingChanged;
  final double margin;
  final ValueChanged<double> onMarginChanged;
  final AlignmentGeometry? alignment;
  final ValueChanged<AlignmentGeometry?> onAlignmentChanged;
  final Clip clipBehavior;
  final ValueChanged<Clip> onClipBehaviorChanged;
  final Color? backgroundColor;
  final ValueChanged<Color?> onBackgroundColorChanged;
  final bool gradient;
  final ValueChanged<bool> onGradientChanged;
  final bool image;
  final ValueChanged<bool> onImageChanged;
  final BlendMode? blendMode;
  final ValueChanged<BlendMode?> onBlendModeChanged;
  final bool shadow;
  final ValueChanged<bool> onShadowChanged;
  final bool foreground;
  final ValueChanged<bool> onForegroundChanged;
  final double rotation;
  final ValueChanged<double> onRotationChanged;
  final double scale;
  final ValueChanged<double> onScaleChanged;

  const ContainerTab({
    super.key,
    required this.width,
    required this.onWidthChanged,
    required this.height,
    required this.onHeightChanged,
    required this.constrained,
    required this.onConstrainedChanged,
    required this.padding,
    required this.onPaddingChanged,
    required this.margin,
    required this.onMarginChanged,
    required this.alignment,
    required this.onAlignmentChanged,
    required this.clipBehavior,
    required this.onClipBehaviorChanged,
    required this.backgroundColor,
    required this.onBackgroundColorChanged,
    required this.gradient,
    required this.onGradientChanged,
    required this.image,
    required this.onImageChanged,
    required this.blendMode,
    required this.onBlendModeChanged,
    required this.shadow,
    required this.onShadowChanged,
    required this.foreground,
    required this.onForegroundChanged,
    required this.rotation,
    required this.onRotationChanged,
    required this.scale,
    required this.onScaleChanged,
  });

  @override
  Widget build(BuildContext context) {
    return TabBody(
      children: [
        const SectionTitle("Size"),
        LabeledSlider(
          label: "Width",
          value: width,
          min: 40,
          max: 400,
          fractionDigits: 0,
          onChanged: onWidthChanged,
        ),
        LabeledSlider(
          label: "Height",
          value: height,
          min: 20,
          max: 200,
          fractionDigits: 0,
          onChanged: onHeightChanged,
        ),
        LabeledSwitch(
          label: "Max 150 × 80 constraints",
          value: constrained,
          onChanged: onConstrainedChanged,
        ),
        LabeledSlider(
          label: "Padding",
          value: padding,
          min: 0,
          max: 24,
          fractionDigits: 0,
          onChanged: onPaddingChanged,
        ),
        LabeledSlider(
          label: "Margin",
          value: margin,
          min: 0,
          max: 24,
          fractionDigits: 0,
          onChanged: onMarginChanged,
        ),
        const SectionTitle("Appearance"),
        LabeledDropdown<AlignmentGeometry?>(
          label: "Alignment",
          value: alignment,
          options: const {
            'Default': null,
            'Top Left': Alignment.topLeft,
            'Top Center': Alignment.topCenter,
            'Top Right': Alignment.topRight,
            'Center Left': Alignment.centerLeft,
            'Center': Alignment.center,
            'Center Right': Alignment.centerRight,
            'Bottom Left': Alignment.bottomLeft,
            'Bottom Center': Alignment.bottomCenter,
            'Bottom Right': Alignment.bottomRight,
          },
          onChanged: onAlignmentChanged,
        ),
        LabeledDropdown<Clip>(
          label: "Clip",
          value: clipBehavior,
          options: const {
            'None': Clip.none,
            'Hard edge': Clip.hardEdge,
            'Anti-alias': Clip.antiAlias,
          },
          onChanged: onClipBehaviorChanged,
        ),
        Row(
          children: [
            const Expanded(
              flex: 3,
              child: Text(
                "Background",
                style: TextStyle(fontWeight: FontWeight.w400, fontSize: 18),
              ),
            ),
            Expanded(
              flex: 5,
              child: _HexColorField(
                color: backgroundColor,
                onChanged: onBackgroundColorChanged,
              ),
            ),
          ],
        ),
        const SectionTitle("Decoration"),
        LabeledSwitch(
          label: "Gradient",
          value: gradient,
          onChanged: onGradientChanged,
        ),
        LabeledSwitch(label: "Image", value: image, onChanged: onImageChanged),
        LabeledDropdown<BlendMode?>(
          label: "Blend mode",
          value: blendMode,
          options: const {
            'None': null,
            'Multiply': BlendMode.multiply,
            'Screen': BlendMode.screen,
            'Overlay': BlendMode.overlay,
            'Difference': BlendMode.difference,
          },
          onChanged: onBlendModeChanged,
        ),
        LabeledSwitch(
          label: "Shadow",
          value: shadow,
          onChanged: onShadowChanged,
        ),
        LabeledSwitch(
          label: "Foreground",
          value: foreground,
          onChanged: onForegroundChanged,
        ),
        const SectionTitle("Transform"),
        LabeledSlider(
          label: "Rotation",
          value: rotation,
          min: -45,
          max: 45,
          onChanged: onRotationChanged,
        ),
        LabeledSlider(
          label: "Scale",
          value: scale,
          min: 0.5,
          max: 1.5,
          onChanged: onScaleChanged,
        ),
      ],
    );
  }
}

/// A hex color input. Stateful so the text and cursor survive rebuilds.
class _HexColorField extends StatefulWidget {
  const _HexColorField({required this.color, required this.onChanged});

  final Color? color;
  final ValueChanged<Color?> onChanged;

  @override
  State<_HexColorField> createState() => _HexColorFieldState();
}

class _HexColorFieldState extends State<_HexColorField> {
  late final TextEditingController _controller = TextEditingController(
    text:
        widget.color
            ?.toARGB32()
            .toRadixString(16)
            .padLeft(8, '0')
            .toUpperCase() ??
        '',
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onChanged(String value) {
    if (value.isEmpty) {
      widget.onChanged(null);
      return;
    }
    var hex = value.replaceAll('#', '');
    if (hex.length == 6) hex = 'FF$hex';
    if (hex.length != 8) return;
    final argb = int.tryParse(hex, radix: 16);
    if (argb != null) widget.onChanged(Color(argb));
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return TextField(
      controller: _controller,
      onChanged: _onChanged,
      style: const TextStyle(fontFamily: 'monospace', letterSpacing: 1),
      decoration: InputDecoration(
        isDense: true,
        hintText: 'RRGGBB',
        prefixText: '# ',
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        filled: true,
        fillColor: colorScheme.surface,
        icon: Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: widget.color,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: colorScheme.outline.withValues(alpha: 0.5),
            ),
          ),
          child: widget.color == null
              ? Icon(
                  Icons.format_color_fill,
                  size: 18,
                  color: colorScheme.outline,
                )
              : null,
        ),
        suffixIcon: widget.color == null
            ? null
            : IconButton(
                tooltip: 'Clear',
                icon: const Icon(Icons.clear, size: 20),
                onPressed: () {
                  _controller.clear();
                  widget.onChanged(null);
                },
              ),
      ),
    );
  }
}
