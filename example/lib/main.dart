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
  bool _showGlowingBorder = true;
  bool _animated = true;
  double _borderWidth = 1;
  double _borderRadius = 8;
  bool _perCorner = false;
  double _glowRadius = 4;
  Duration _rotationDuration = const Duration(milliseconds: 2000);
  Duration _transitionDuration = const Duration(milliseconds: 300);
  int _numberOfColors = 3;
  GlowLocation _glowLocation = GlowLocation.both;
  double _opacity = 1;

  // Container options
  double? _width = 200;
  double? _height = 50;
  AlignmentGeometry? _alignment = Alignment.center;
  Color? _backgroundColor;
  BoxConstraints? _constraints;
  bool _gradient = false;
  bool _shadow = false;
  bool _foreground = false;
  double _rotation = 0;
  double _scale = 1;

  static const _glowColors = [
    Colors.red,
    Colors.green,
    Colors.blue,
    Colors.red,
    Colors.blue,
    Colors.yellow,
    Colors.green,
    Colors.purple,
    Colors.orange,
    Colors.pink,
  ];

  @override
  Widget build(BuildContext context) {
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
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(widget.title),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Container(
              height: 200,
              margin: const EdgeInsets.only(top: 8.0, left: 8.0, right: 8.0),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: Theme.of(context).colorScheme.outline,
                  width: 2,
                ),
              ),
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 24.0),
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: GlowContainer(
                        glowLocation: _glowLocation,
                        enableRotationAnimation: _animated,
                        containerOptions: ContainerOptions(
                          borderRadius: borderRadius,
                          alignment: _alignment,
                          backgroundColor: _backgroundColor,
                          constraints: _constraints,
                          width: _width,
                          height: _height,
                          gradient: _gradient
                              ? const LinearGradient(
                                  colors: [Colors.teal, Colors.indigo],
                                )
                              : null,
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
                                  // Not rounded by ContainerOptions, like in
                                  // a Container.
                                  borderRadius: borderRadius,
                                )
                              : null,
                          // The glow is transformed with the box.
                          transform: Matrix4.rotationZ(
                            _rotation * math.pi / 180,
                          )..scaleByDouble(_scale, _scale, 1, 1),
                          transformAlignment: Alignment.center,
                          borderSide: BorderSide(
                            // Without the gradient border, the border is not
                            // part of the glow, so the opacity slider leaves
                            // it alone.
                            color: Color(0xFF000000).withValues(
                              alpha: _glowLocation.border ? _opacity : 1,
                            ),
                            width: _borderWidth,
                          ),
                        ),
                        gradientColors: _glowColors
                            .take(_numberOfColors)
                            .map((c) => c.withValues(alpha: _opacity))
                            .toList(),
                        glowRadius: _glowRadius,
                        showAnimatedBorder: _showGlowingBorder,
                        rotationDuration: _rotationDuration,
                        transitionDuration: _transitionDuration,
                        child: Text(
                          'Glow Container',
                          style: TextStyle(fontSize: 24),
                        ),
                      ),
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
                    TabBar(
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
                            onShowGlowingBorderChanged: (value) {
                              setState(() {
                                _showGlowingBorder = value;
                              });
                            },
                            glowLocation: _glowLocation,
                            onGlowLocationChanged: (value) {
                              setState(() {
                                _glowLocation = value;
                              });
                            },
                            numberOfColors: _numberOfColors,
                            onNumberOfColorsChanged: (value) {
                              setState(() {
                                _numberOfColors = value;
                              });
                            },
                            glowRadius: _glowRadius,
                            onGlowRadiusChanged: (value) {
                              setState(() {
                                _glowRadius = value;
                              });
                            },
                            opacity: _opacity,
                            onOpacityChanged: (value) {
                              setState(() {
                                _opacity = value;
                              });
                            },
                          ),
                          BorderTab(
                            borderWidth: _borderWidth,
                            onBorderWidthChanged: (value) {
                              setState(() {
                                _borderWidth = value;
                              });
                            },
                            borderRadius: _borderRadius,
                            onBorderRadiusChanged: (value) {
                              setState(() {
                                _borderRadius = value;
                              });
                            },
                            perCorner: _perCorner,
                            onPerCornerChanged: (value) {
                              setState(() {
                                _perCorner = value;
                              });
                            },
                          ),
                          ContainerTab(
                            width: _width,
                            height: _height,
                            onWidthChanged: (value) {
                              setState(() {
                                _width = value;
                              });
                            },
                            onHeightChanged: (value) {
                              setState(() {
                                _height = value;
                              });
                            },
                            alignment: _alignment,
                            onAlignmentChanged: (value) {
                              setState(() {
                                _alignment = value;
                              });
                            },
                            backgroundColor: _backgroundColor,
                            onBackgroundColorChanged: (value) {
                              setState(() {
                                _backgroundColor = value;
                              });
                            },
                            constraints: _constraints,
                            onConstraintsChanged: (value) {
                              setState(() {
                                _constraints = value;
                              });
                            },
                            gradient: _gradient,
                            onGradientChanged: (value) {
                              setState(() {
                                _gradient = value;
                              });
                            },
                            shadow: _shadow,
                            onShadowChanged: (value) {
                              setState(() {
                                _shadow = value;
                              });
                            },
                            foreground: _foreground,
                            onForegroundChanged: (value) {
                              setState(() {
                                _foreground = value;
                              });
                            },
                            rotation: _rotation,
                            onRotationChanged: (value) {
                              setState(() {
                                _rotation = value;
                              });
                            },
                            scale: _scale,
                            onScaleChanged: (value) {
                              setState(() {
                                _scale = value;
                              });
                            },
                          ),
                          AnimationTab(
                            rotationDuration: _rotationDuration,
                            onRotationDurationChanged: (value) {
                              setState(() {
                                _rotationDuration = value;
                              });
                            },
                            transitionDuration: _transitionDuration,
                            onTransitionDurationChanged: (value) {
                              setState(() {
                                _transitionDuration = value;
                              });
                            },
                            onChangeAnimated: (p0) {
                              setState(() {
                                _animated = p0;
                              });
                            },
                            animated: _animated,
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
