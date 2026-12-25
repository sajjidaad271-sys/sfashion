import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../home/gold_threads.dart';
import 'luxe_motion.dart';
import 'luxe_painters.dart';
import 'luxe_theme.dart';

/// "or" divider followed by the round Google and Apple buttons.
class SocialLoginSection extends StatelessWidget {
  const SocialLoginSection({
    super.key,
    required this.metrics,
    required this.onGoogle,
    required this.onApple,
    this.reveal = const AlwaysStoppedAnimation<double>(1),
  });

  static const String googleAsset = 'images/login/google.png';
  static const String appleAsset = 'images/login/apple.png';

  final LuxeMetrics metrics;
  final VoidCallback? onGoogle;
  final VoidCallback? onApple;

  /// Draws the two lines while it goes from 0 to 1.
  final Animation<double> reveal;

  @override
  Widget build(BuildContext context) {
    final LuxeMetrics m = metrics;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            _GoldLine(width: m(162), toRight: false, reveal: reveal),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: m(19)),
              child: Text(
                'or',
                style: LuxeText.body(
                  m.atLeast(35, 15),
                  weight: FontWeight.w600,
                ),
              ),
            ),
            _GoldLine(width: m(162), toRight: true, reveal: reveal),
          ],
        ),
        SizedBox(height: m(9)),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            _SocialButton(
              metrics: m,
              asset: googleAsset,
              label: 'Continue with Google',
              onTap: onGoogle,
            ),
            SizedBox(width: m(42)),
            _SocialButton(
              metrics: m,
              asset: appleAsset,
              label: 'Continue with Apple',
              onTap: onApple,
            ),
          ],
        ),
      ],
    );
  }
}

/// Fine line with two short breaks, drawn outwards from the word "or".
class _GoldLine extends StatelessWidget {
  const _GoldLine({
    required this.width,
    required this.toRight,
    required this.reveal,
  });

  final double width;
  final bool toRight;
  final Animation<double> reveal;

  @override
  Widget build(BuildContext context) => SizedBox(
        width: width,
        height: 8,
        child: CustomPaint(painter: _GoldLinePainter(reveal, toRight)),
      );
}

class _GoldLinePainter extends CustomPainter {
  _GoldLinePainter(this.reveal, this.toRight) : super(repaint: reveal);

  final Animation<double> reveal;
  final bool toRight;

  static const List<List<double>> _parts = <List<double>>[
    <double>[0, .66, 1.4],
    <double>[.71, .88, 1.1],
    <double>[.92, .98, .9],
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final double t = reveal.value;
    if (t <= 0) return;
    final double y = size.height / 2;
    final double from = toRight ? 0 : size.width;
    final double to = toRight ? size.width : 0;
    final ui.PathMetric route = (Path()
          ..moveTo(from, y)
          ..lineTo(to, y))
        .computeMetrics()
        .first;
    for (final List<double> part in _parts) {
      final double end = math.min(part[1], t);
      if (end <= part[0]) continue;
      drawGoldLine(
        canvas,
        route,
        route.length * part[0],
        route.length * end,
        width: part[2],
        paint: goldLinePaint(Offset.zero & size),
      );
    }
  }

  @override
  bool shouldRepaint(_GoldLinePainter old) =>
      old.reveal != reveal || old.toRight != toRight;
}

class _SocialButton extends StatefulWidget {
  const _SocialButton({
    required this.metrics,
    required this.asset,
    required this.label,
    required this.onTap,
  });

  final LuxeMetrics metrics;
  final String asset;
  final String label;
  final VoidCallback? onTap;

  @override
  State<_SocialButton> createState() => _SocialButtonState();
}

class _SocialButtonState extends State<_SocialButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) => MouseRegion(
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: TweenAnimationBuilder<double>(
          tween: Tween<double>(end: _hovered ? 1 : 0),
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeOutCubic,
          builder: (BuildContext context, double hover, Widget? child) =>
              _buildButton(hover),
        ),
      );

  Widget _buildButton(double hover) {
    final LuxeMetrics m = widget.metrics;
    final double size = m.atLeast(96, 46);

    return LuxePressable(
      onTap: widget.onTap,
      semanticLabel: widget.label,
      shape: const CircleBorder(),
      pressedScale: .91,
      builder: (BuildContext context, Widget ink) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: <Color>[LuxeColors.fieldTop, LuxeColors.fieldBottom],
          ),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: Color.lerp(
                LuxeColors.shadow,
                const Color(0x99C58B46),
                hover,
              )!,
              blurRadius: m(18 + 16 * hover),
              offset: Offset(0, m(8)),
            ),
          ],
        ),
        child: CustomPaint(
          foregroundPainter: GoldOutlinePainter(
            strokeWidth: m.atLeast(3.2, 1.3),
            emphasis: hover,
          ),
          child: Stack(
            alignment: Alignment.center,
            children: <Widget>[
              // The images carry a transparent margin of about 20%.
              Image.asset(
                widget.asset,
                width: size * (.625 + .06 * hover),
                height: size * (.625 + .06 * hover),
                filterQuality: FilterQuality.medium,
                excludeFromSemantics: true,
              ),
              Positioned.fill(child: ink),
            ],
          ),
        ),
      ),
    );
  }
}
