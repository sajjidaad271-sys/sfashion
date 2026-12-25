import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../home/gold_threads.dart';
import '../home/home_motion.dart';
import '../home/script_text.dart';
import '../login/login_header.dart';
import '../login/luxe_background.dart';
import '../login/luxe_painters.dart';
import '../login/luxe_theme.dart';
import 'silk_cloth.dart';

/// The unveiling: the emblem appears in relief under a sheet of silk, a light
/// crosses it, then the silk is pulled away and the real logo is there, at
/// exactly the same place.
///
/// A tap jumps to the unveiled logo.
class SplashView extends StatefulWidget {
  const SplashView({super.key, required this.onFinished});

  /// Called once, when the animation is over.
  final VoidCallback onFinished;

  @override
  State<SplashView> createState() => _SplashViewState();
}

class _SplashViewState extends State<SplashView>
    with TickerProviderStateMixin {
  late final AnimationController _show = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 5400),
  )
    ..addListener(_onTick)
    ..addStatusListener((AnimationStatus status) {
      if (status == AnimationStatus.completed) widget.onFinished();
    });

  /// Seconds, for the folds that never stop.
  late final AnimationController _breath = AnimationController.unbounded(
    vsync: this,
  );

  late final Animation<double> _relief = _show.drive(
    TweenSequence<double>(<TweenSequenceItem<double>>[
      TweenSequenceItem<double>(tween: ConstantTween<double>(0), weight: 3),
      TweenSequenceItem<double>(
        tween: Tween<double>(begin: 0, end: 1)
            .chain(CurveTween(curve: Curves.easeInOut)),
        weight: 22,
      ),
      TweenSequenceItem<double>(tween: ConstantTween<double>(1), weight: 15),
      TweenSequenceItem<double>(
        tween: Tween<double>(begin: 1, end: 0)
            .chain(CurveTween(curve: Curves.easeIn)),
        weight: 8,
      ),
      TweenSequenceItem<double>(tween: ConstantTween<double>(0), weight: 52),
    ]),
  );
  late final Animation<double> _light = _step(.02, .46, Curves.easeInOutSine);
  late final Animation<double> _pull = _step(.4, .72, Curves.easeInOutSine);
  late final Animation<double> _glow = _step(.48, .8, Curves.easeOutCubic);
  late final Animation<double> _name = _step(.62, .78, Curves.easeOutCubic);
  late final Animation<double> _shine = _step(.74, .94, Curves.easeInOut);
  late final Animation<double> _words = _step(.68, .95, Curves.easeInOutSine);

  bool _started = false;
  bool _pulled = false;

  Animation<double> _step(double from, double to, Curve curve) =>
      _show.drive(CurveTween(curve: Interval(from, to, curve: curve)));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    _start();
  }

  Future<void> _start() async {
    final bool still = MediaQuery.disableAnimationsOf(context);
    await Future.any<void>(<Future<void>>[
      Future.wait<void>(<Future<void>>[
        for (final String asset in const <String>[
          EmblemRelief.asset,
          LuxeBackground.asset,
          AnimatedLogo.emblem,
          AnimatedLogo.wordmark,
          AnimatedLogo.ornament,
        ])
          precacheImage(AssetImage(asset), context),
      ]),
      Future<void>.delayed(const Duration(milliseconds: 1200)),
    ]);
    if (!mounted) return;
    if (still) {
      _show.value = 1;
      return;
    }
    _breath.animateTo(
      600,
      duration: const Duration(seconds: 600),
      curve: Curves.linear,
    );
    _show.forward();
  }

  /// A small touch in the hand when the silk is pulled.
  void _onTick() {
    if (_pulled || _show.value < .42) return;
    _pulled = true;
    HapticFeedback.lightImpact();
    if (_show.value < 1) setState(() {});
  }

  void _skip() {
    if (!_show.isAnimating || _show.value > .6) return;
    _show.animateTo(
      1,
      duration: const Duration(milliseconds: 1600),
      curve: Curves.easeInOut,
    );
  }

  @override
  void dispose() {
    _show.dispose();
    _breath.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Size screen = MediaQuery.sizeOf(context);
    final double width = math.min(
      math.min(screen.width * .68, screen.height * .4),
      380,
    );
    final double height = width * 1032 / 964;
    final double top = screen.height * .4 - height * .46;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      // White icons over the silk, dark ones once it is gone.
      value: (_pulled ? SystemUiOverlayStyle.dark : SystemUiOverlayStyle.light)
          .copyWith(statusBarColor: Colors.transparent),
      child: Scaffold(
        backgroundColor: LuxeColors.champagne,
        body: Semantics(
          label: 'S FASHION',
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: _skip,
            child: ExcludeSemantics(
              child: Directionality(
                textDirection: TextDirection.ltr,
                child: Stack(
                  fit: StackFit.expand,
                  children: <Widget>[
                    const LuxeBackground(),
                    RepaintBoundary(
                      child: CustomPaint(
                        painter: _GlowPainter(
                          _glow,
                          Offset(screen.width / 2, top + height * .4),
                          width,
                        ),
                      ),
                    ),
                    Positioned(
                      left: (screen.width - width) / 2,
                      top: top,
                      width: width,
                      height: height,
                      child: _buildLogo(),
                    ),
                    Positioned(
                      left: 0,
                      right: 0,
                      top: top + height + 6,
                      child: _buildWords(width),
                    ),
                    RepaintBoundary(
                      child: CustomPaint(painter: _DustPainter(_show)),
                    ),
                    RepaintBoundary(
                      child: CustomPaint(
                        isComplex: true,
                        willChange: true,
                        painter: SilkClothPainter(
                          breath: _breath,
                          light: _light,
                          pull: _pull,
                        ),
                      ),
                    ),
                    Positioned(
                      left: (screen.width - width) / 2,
                      top: top,
                      width: width,
                      height: height,
                      child: RepaintBoundary(
                        child: EmblemRelief(light: _light, strength: _relief),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// The emblem waits under the silk; the name comes after it. A gold light
  /// crosses the finished logo.
  Widget _buildLogo() {
    Widget layer(String asset) => Image.asset(
          asset,
          fit: BoxFit.contain,
          filterQuality: FilterQuality.medium,
          gaplessPlayback: true,
          excludeFromSemantics: true,
        );
    return AnimatedBuilder(
      animation: _shine,
      builder: (BuildContext context, Widget? child) {
        final double t = _shine.value;
        if (t <= 0 || t >= 1) return child!;
        return ShaderMask(
          blendMode: BlendMode.srcATop,
          shaderCallback: (Rect bounds) => LinearGradient(
            begin: const Alignment(-1, -.35),
            end: const Alignment(1, .35),
            colors: const <Color>[
              Color(0x00FFF3D6),
              Color(0xB3FFF3D6),
              Color(0x00FFF3D6),
            ],
            stops: const <double>[.36, .5, .64],
            transform: SlideGradient(-.8 + 1.6 * t),
          ).createShader(bounds),
          child: child,
        );
      },
      child: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          FadeTransition(
            opacity: _name,
            child: ScaleTransition(
              scale: _name.drive(Tween<double>(begin: .7, end: 1)),
              child: layer(AnimatedLogo.ornament),
            ),
          ),
          FadeTransition(
            opacity: _name,
            child: SlideTransition(
              position: _name.drive(
                Tween<Offset>(begin: const Offset(0, .05), end: Offset.zero),
              ),
              child: layer(AnimatedLogo.wordmark),
            ),
          ),
          layer(AnimatedLogo.emblem),
        ],
      ),
    );
  }

  Widget _buildWords(double width) => Column(
        children: <Widget>[
          GoldOrnament(width: width * .9, height: 18, progress: _name),
          const SizedBox(height: 4),
          SizedBox(
            width: width * 1.05,
            height: width * .2,
            child: FittedBox(
              child: ScriptReveal(
                text: 'Dressed in elegance',
                size: 34,
                progress: _words,
              ),
            ),
          ),
        ],
      );
}

/// Warm light that opens behind the logo.
class _GlowPainter extends CustomPainter {
  _GlowPainter(this.progress, this.centre, this.width)
      : super(repaint: progress);

  final Animation<double> progress;
  final Offset centre;
  final double width;

  @override
  void paint(Canvas canvas, Size size) {
    final double t = progress.value;
    if (t <= 0) return;
    final double radius = width * (.4 + .75 * t);
    canvas.drawCircle(
      centre,
      radius,
      Paint()
        ..shader = RadialGradient(
          colors: <Color>[
            const Color(0xFFFFF8EC).withAlpha((225 * t).round()),
            const Color(0xFFFFE9C9).withAlpha((110 * t).round()),
            const Color(0x00FFE9C9),
          ],
          stops: const <double>[0, .5, 1],
        ).createShader(Rect.fromCircle(center: centre, radius: radius)),
    );
  }

  @override
  bool shouldRepaint(_GlowPainter old) =>
      old.centre != centre || old.width != width;
}

/// Gold dust shaken from the silk. It falls slowly and goes out.
class _DustPainter extends CustomPainter {
  _DustPainter(this.show) : super(repaint: show);

  final Animation<double> show;

  /// x, y, birth, size and phase of each grain.
  static final List<List<double>> _grains = () {
    final math.Random random = math.Random(7);
    return List<List<double>>.generate(
      54,
      (_) => <double>[
        random.nextDouble(),
        random.nextDouble(),
        random.nextDouble(),
        random.nextDouble(),
        random.nextDouble() * math.pi * 2,
      ],
    );
  }();

  @override
  void paint(Canvas canvas, Size size) {
    final double t = show.value;
    if (t < .44 || t >= 1) return;
    for (final List<double> grain in _grains) {
      // The silk leaves the right side first.
      final double birth =
          .47 + .13 * (1 - grain[0]) + .07 * grain[1] + .05 * grain[2];
      final double age = (t - birth) / .36;
      if (age <= 0 || age >= 1) continue;
      final Offset at = Offset(
        size.width * grain[0] + 14 * math.sin(age * 5 + grain[4]),
        size.height * (grain[1] * .85 + .2 * age * age + .03 * age),
      );
      final double twinkle = .55 + .45 * math.sin(age * 22 + grain[4]);
      final double strength = math.sin(math.pi * age) * twinkle;
      if (grain[3] > .72) {
        paintSpark(canvas, at, 5 + 7 * grain[3], strength);
      } else {
        canvas.drawCircle(
          at,
          .8 + 1.5 * grain[3],
          Paint()
            ..color = LuxeColors.gold
                .withAlpha((230 * strength).clamp(0, 255).round()),
        );
      }
    }
  }

  @override
  bool shouldRepaint(_DustPainter old) => old.show != show;
}
