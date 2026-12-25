import 'package:flutter/material.dart';

import 'luxe_motion.dart';
import 'luxe_painters.dart';
import 'luxe_theme.dart';

/// Animated logo with the "Welcome Back" lettering tucked under it.
class LoginHeader extends StatelessWidget {
  const LoginHeader({
    super.key,
    required this.timeline,
    required this.metrics,
  });

  final AnimationController timeline;
  final LuxeMetrics metrics;

  @override
  Widget build(BuildContext context) {
    final LuxeMetrics m = metrics;
    return Transform.translate(
      // The artwork sits slightly right of centre in the design.
      offset: Offset(m(9.5), 0),
      child: SizedBox(
        width: m(800),
        height: m(608),
        child: Stack(
          children: <Widget>[
            Positioned(
              left: m(156),
              top: 0,
              width: m(482),
              height: m(516),
              child: AnimatedLogo(timeline: timeline),
            ),
            Positioned(
              left: 0,
              right: 0,
              top: m(480),
              height: m(128),
              child: EntranceItem(
                timeline: timeline,
                step: LuxeTimeline.welcome,
                distance: 22,
                child: Semantics(
                  header: true,
                  label: 'Welcome Back',
                  child: const RepaintBoundary(
                    child: CustomPaint(
                      size: Size.infinite,
                      painter: WelcomeScriptPainter(),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The S FASHION logo, revealed in five stages:
/// fade in, slide down, gold shine, wordmark fade + scale, ornaments.
///
/// The three images share the same 964 x 1032 canvas, so stacking them
/// rebuilds the original logo exactly.
class AnimatedLogo extends StatefulWidget {
  const AnimatedLogo({super.key, required this.timeline});

  static const String emblem = 'images/login/logo_emblem.png';
  static const String wordmark = 'images/login/logo_wordmark.png';
  static const String ornament = 'images/login/logo_ornament.png';

  final AnimationController timeline;

  @override
  State<AnimatedLogo> createState() => _AnimatedLogoState();
}

class _AnimatedLogoState extends State<AnimatedLogo> {
  // Centre of the wordmark and of the ornaments inside the shared canvas.
  static const Alignment _wordmarkCentre = Alignment(-.01, .65);
  static const Alignment _ornamentCentre = Alignment(-.035, .8);

  late final Animation<double> _fade =
      LuxeTimeline.logoFade.on(widget.timeline, Curves.easeInOut);
  late final Animation<Offset> _slide = LuxeTimeline.logoSlide
      .on(widget.timeline, Curves.easeOutCubic)
      .drive(Tween<Offset>(begin: const Offset(0, -.16), end: Offset.zero));
  late final Animation<double> _shine =
      LuxeTimeline.logoShine.on(widget.timeline, Curves.easeInOut);
  late final Animation<double> _wordFade =
      LuxeTimeline.wordmark.on(widget.timeline, Curves.easeInOut);
  late final Animation<double> _wordScale = LuxeTimeline.wordmark
      .on(widget.timeline, Curves.easeOutBack)
      .drive(Tween<double>(begin: .88, end: 1));
  late final Animation<double> _ornamentFade =
      LuxeTimeline.ornament.on(widget.timeline, Curves.easeInOut);
  late final Animation<double> _ornamentScale = LuxeTimeline.ornament
      .on(widget.timeline, Curves.easeOutCubic)
      .drive(Tween<double>(begin: .7, end: 1));

  @override
  Widget build(BuildContext context) {
    final Widget artwork = Stack(
      fit: StackFit.expand,
      children: <Widget>[
        FadeTransition(
          opacity: _ornamentFade,
          child: ScaleTransition(
            scale: _ornamentScale,
            alignment: _ornamentCentre,
            child: const _LogoLayer(AnimatedLogo.ornament),
          ),
        ),
        FadeTransition(
          opacity: _wordFade,
          child: ScaleTransition(
            scale: _wordScale,
            alignment: _wordmarkCentre,
            child: const _LogoLayer(AnimatedLogo.wordmark),
          ),
        ),
        const _LogoLayer(AnimatedLogo.emblem),
      ],
    );

    return Semantics(
      image: true,
      label: 'S FASHION',
      child: RepaintBoundary(
        child: FadeTransition(
          opacity: _fade,
          child: SlideTransition(
            position: _slide,
            child: AnimatedBuilder(
              animation: _shine,
              child: artwork,
              builder: (BuildContext context, Widget? child) => ShaderMask(
                // srcATop paints the light on the logo only, never around it.
                blendMode: BlendMode.srcATop,
                shaderCallback: (Rect bounds) => LinearGradient(
                  begin: const Alignment(-1, -.35),
                  end: const Alignment(1, .35),
                  colors: const <Color>[
                    Color(0x00FFF3D6),
                    Color(0x66FFE3B0),
                    Color(0xD9FFFBF0),
                    Color(0x66FFE3B0),
                    Color(0x00FFF3D6),
                  ],
                  stops: const <double>[.36, .45, .5, .55, .64],
                  transform: SlideGradient(-1 + 2 * _shine.value),
                ).createShader(bounds),
                child: child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LogoLayer extends StatelessWidget {
  const _LogoLayer(this.asset);

  final String asset;

  @override
  Widget build(BuildContext context) => Image.asset(
        asset,
        fit: BoxFit.contain,
        filterQuality: FilterQuality.medium,
        gaplessPlayback: true,
        excludeFromSemantics: true,
      );
}

/// "Sign in to continue shopping" with its heart.
class LoginSubtitle extends StatelessWidget {
  const LoginSubtitle({super.key, required this.metrics});

  final LuxeMetrics metrics;

  @override
  Widget build(BuildContext context) {
    final double size = metrics.atLeast(34, 14);
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text('Sign in to continue shopping', style: LuxeText.body(size)),
          SizedBox(width: size * .38),
          LuxeHeart(size: size * 1.02),
        ],
      ),
    );
  }
}
