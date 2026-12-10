import 'dart:math' as math;

import 'package:example/widgets/tabs/animation_tab.dart';
import 'package:example/widgets/tabs/border_tab.dart';
import 'package:example/widgets/tabs/container_tab.dart';
import 'package:example/widgets/tabs/general_tab.dart';
import 'package:material_ui/material_ui.dart';
import 'package:glow_container/glow_container.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '[DEMO] Glow Container',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.amber),
        useMaterial3: true,
      ),
      home: const MyHomePage(title: 'Demo'),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  // Preview
  bool _rtl = false;
  bool _darkPreview = false;

  // General
  bool _showGlowingBorder = true;
  GlowLocation _glowLocation = GlowLocation.both;
  String _palette = glowPalettes.keys.first;
  int _numberOfColors = 3;
  double _glowRadius = 4;
  double _opacity = 1;

  // Border
  double _borderWidth = 1;
  double _borderRadius = 8;
  Color _borderColor = Colors.black;
  bool _perCorner = false;

  // Container
  double _width = 200;
  double _height = 50;
  bool _constrained = false;
  double _padding = 0;
  double _margin = 0;
  AlignmentGeometry? _alignment = Alignment.center;
  Clip _clipBehavior = Clip.none;
  Color? _backgroundColor;
  bool _gradient = false;
  bool _image = false;
  BlendMode? _blendMode;
  bool _shadow = false;
  bool _foreground = false;
  double _rotation = 0;
  double _scale = 1;

  // Animation
  bool _animated = true;
  Duration _rotationDuration = const Duration(milliseconds: 2000);
  Duration _transitionDuration = const Duration(milliseconds: 300);

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    // Directional: the corners swap in right-to-left layouts, and the glow
    // follows them.
    final BorderRadiusGeometry borderRadius = _perCorner
        ? BorderRadiusDirectional.only(
            topStart: Radius.circular(_borderRadius),
            bottomEnd: Radius.circular(_borderRadius),
          )
        : BorderRadius.circular(_borderRadius);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: colorScheme.inversePrimary,
        title: Text(widget.title),
        actions: [
          IconButton(
            tooltip: 'Right-to-left preview',
            isSelected: _rtl,
            icon: const Icon(Icons.format_textdirection_l_to_r),
            selectedIcon: const Icon(Icons.format_textdirection_r_to_l),
            onPressed: () => setState(() => _rtl = !_rtl),
          ),
          IconButton(
            tooltip: 'Dark preview',
            isSelected: _darkPreview,
            icon: const Icon(Icons.dark_mode_outlined),
            selectedIcon: const Icon(Icons.dark_mode),
            onPressed: () => setState(() => _darkPreview = !_darkPreview),
          ),
        ],
      ),
      // Edge to edge: the tab lists scroll under the navigation bar and pad
      // themselves by its inset instead.
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Container(
              height: 240,
              margin: const EdgeInsets.only(top: 8.0, left: 8.0, right: 8.0),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: _darkPreview ? Colors.black : null,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: colorScheme.outline, width: 2),
              ),
              child: Directionality(
                textDirection: _rtl ? TextDirection.rtl : TextDirection.ltr,
                child: GlowContainer(
                  glowLocation: _glowLocation,
                  enableRotationAnimation: _animated,
                  containerOptions: ContainerOptions(
                    borderRadius: borderRadius,
                    alignment: _alignment,
                    backgroundColor: _backgroundColor,
                    constraints: _constrained
                        ? const BoxConstraints(maxWidth: 150, maxHeight: 80)
                        : null,
                    width: _width,
                    height: _height,
                    padding: EdgeInsets.all(_padding),
                    margin: EdgeInsets.all(_margin),
                    clipBehavior: _clipBehavior,
                    gradient: _gradient
                        ? const LinearGradient(
                            colors: [Colors.teal, Colors.indigo],
                          )
                        : null,
                    image: _image
                        ? const DecorationImage(
                            image: AssetImage('assets/stripes.png'),
                            repeat: ImageRepeat.repeat,
                          )
                        : null,
                    backgroundBlendMode: _blendMode,
                    boxShadow: _shadow
                        ? const [
                            BoxShadow(
                              color: Colors.black54,
                              blurRadius: 8,
                              offset: Offset(0, 4),
                            ),
                          ]
                        : null,
                    foregroundDecoration: _foreground
                        ? BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.4),
                            // Not rounded by ContainerOptions, like in a
                            // Container.
                            borderRadius: borderRadius,
                          )
                        : null,
                    // The glow is transformed with the box.
                    transform: Matrix4.rotationZ(_rotation * math.pi / 180)
                      ..scaleByDouble(_scale, _scale, 1, 1),
                    transformAlignment: Alignment.center,
                    borderSide: BorderSide(
                      // Without the gradient border, the border is not part
                      // of the glow, so the opacity slider leaves it alone.
                      color: _borderColor.withValues(
                        alpha:
                            _borderColor.a *
                            (_glowLocation.border ? _opacity : 1),
                      ),
                      width: _borderWidth,
                    ),
                  ),
                  gradientColors: glowPalettes[_palette]!
                      .take(_numberOfColors)
                      .map((c) => c.withValues(alpha: _opacity))
                      .toList(),
                  glowRadius: _glowRadius,
                  showAnimatedBorder: _showGlowingBorder,
                  rotationDuration: _rotationDuration,
                  transitionDuration: _transitionDuration,
                  child: Text(
                    'Glow Container',
                    style: TextStyle(
                      fontSize: 24,
                      color: _darkPreview ? Colors.white : null,
                    ),
                  ),
                ),
              ),
            ),
            Expanded(
              child: DefaultTabController(
                length: 4,
                child: Column(
                  children: [
                    const TabBar(
                      tabs: [
                        Tab(text: 'General'),
                        Tab(text: 'Border'),
                        Tab(text: 'Container'),
                        Tab(text: 'Animation'),
                      ],
                    ),
                    Expanded(
                      child: TabBarView(
                        children: [
                          GeneralTab(
                            showGlowingBorder: _showGlowingBorder,
                            onShowGlowingBorderChanged: (v) =>
                                setState(() => _showGlowingBorder = v),
                            glowLocation: _glowLocation,
                            onGlowLocationChanged: (v) =>
                                setState(() => _glowLocation = v),
                            palette: _palette,
                            onPaletteChanged: (v) => setState(() {
                              _palette = v;
                              _numberOfColors = math.min(
                                _numberOfColors,
                                glowPalettes[v]!.length,
                              );
                            }),
                            numberOfColors: _numberOfColors,
                            onNumberOfColorsChanged: (v) =>
                                setState(() => _numberOfColors = v),
                            glowRadius: _glowRadius,
                            onGlowRadiusChanged: (v) =>
                                setState(() => _glowRadius = v),
                            opacity: _opacity,
                            onOpacityChanged: (v) =>
                                setState(() => _opacity = v),
                          ),
                          BorderTab(
                            borderWidth: _borderWidth,
                            onBorderWidthChanged: (v) =>
                                setState(() => _borderWidth = v),
                            borderRadius: _borderRadius,
                            onBorderRadiusChanged: (v) =>
                                setState(() => _borderRadius = v),
                            borderColor: _borderColor,
                            onBorderColorChanged: (v) =>
                                setState(() => _borderColor = v),
                            perCorner: _perCorner,
                            onPerCornerChanged: (v) =>
                                setState(() => _perCorner = v),
                          ),
                          ContainerTab(
                            width: _width,
                            onWidthChanged: (v) => setState(() => _width = v),
                            height: _height,
                            onHeightChanged: (v) => setState(() => _height = v),
                            constrained: _constrained,
                            onConstrainedChanged: (v) =>
                                setState(() => _constrained = v),
                            padding: _padding,
                            onPaddingChanged: (v) =>
                                setState(() => _padding = v),
                            margin: _margin,
                            onMarginChanged: (v) => setState(() => _margin = v),
                            alignment: _alignment,
                            onAlignmentChanged: (v) =>
                                setState(() => _alignment = v),
                            clipBehavior: _clipBehavior,
                            onClipBehaviorChanged: (v) =>
                                setState(() => _clipBehavior = v),
                            backgroundColor: _backgroundColor,
                            onBackgroundColorChanged: (v) =>
                                setState(() => _backgroundColor = v),
                            gradient: _gradient,
                            onGradientChanged: (v) =>
                                setState(() => _gradient = v),
                            image: _image,
                            onImageChanged: (v) => setState(() => _image = v),
                            blendMode: _blendMode,
                            onBlendModeChanged: (v) =>
                                setState(() => _blendMode = v),
                            shadow: _shadow,
                            onShadowChanged: (v) => setState(() => _shadow = v),
                            foreground: _foreground,
                            onForegroundChanged: (v) =>
                                setState(() => _foreground = v),
                            rotation: _rotation,
                            onRotationChanged: (v) =>
                                setState(() => _rotation = v),
                            scale: _scale,
                            onScaleChanged: (v) => setState(() => _scale = v),
                          ),
                          AnimationTab(
                            rotationDuration: _rotationDuration,
                            onRotationDurationChanged: (v) =>
                                setState(() => _rotationDuration = v),
                            transitionDuration: _transitionDuration,
                            onTransitionDurationChanged: (v) =>
                                setState(() => _transitionDuration = v),
                            animated: _animated,
                            onChangeAnimated: (v) =>
                                setState(() => _animated = v),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
