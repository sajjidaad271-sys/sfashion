import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../home/gold_threads.dart';
import '../home/home_motion.dart';
import '../login/luxe_theme.dart';

/// Beating gold heart with two fine rings and small hearts travelling
/// around it, in front and behind.
class OrbitHeart extends StatefulWidget {
  const OrbitHeart({super.key, required this.width, required this.reveal});

  static const String asset = 'images/favorites/gold_heart.png';

  final double width;
  final Animation<double> reveal;

  @override
  State<OrbitHeart> createState() => _OrbitHeartState();
}

class _OrbitHeartState extends State<OrbitHeart>
    with SingleTickerProviderStateMixin {
  late final AnimationController _turn = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 9000),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _turn.stop();
    } else if (!_turn.isAnimating) {
      _turn.repeat();
    }
  }

  @override
  void dispose() {
    _turn.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final double w = widget.width;
    final double heart = w * .43;

    return ExcludeSemantics(
      child: RepaintBoundary(
        child: SizedBox(
          width: w,
          height: w * .42,
          child: CustomPaint(
            painter: _OrbitPainter(_turn, widget.reveal, front: false),
            foregroundPainter: _OrbitPainter(_turn, widget.reveal, front: true),
            child: Center(
              child: AnimatedBuilder(
                animation: Listenable.merge(
                  <Listenable>[_turn, widget.reveal],
                ),
                child: Image.asset(
                  OrbitHeart.asset,
                  width: heart,
                  height: heart * 356 / 410,
                  filterQuality: FilterQuality.medium,
                ),
                builder: (BuildContext context, Widget? child) {
                  // Two quick beats, then a rest, six times per turn.
                  final double beat = _turn.value * 6 % 1;
                  final double pulse = math.exp(-60 * math.pow(beat - .1, 2)) +
                      .6 * math.exp(-60 * math.pow(beat - .34, 2));
                  return Transform.scale(
                    scale: Curves.easeOutBack.transform(widget.reveal.value) *
                        (1 + .05 * pulse),
                    child: child,
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _OrbitPainter extends CustomPainter {
  _OrbitPainter(this.turn, this.reveal, {required this.front})
      : super(repaint: Listenable.merge(<Listenable>[turn, reveal]));

  final Animation<double> turn;
  final Animation<double> reveal;

  /// The lower half of the rings passes in front of the heart.
  final bool front;

  @override
  void paint(Canvas canvas, Size size) {
    final double t = reveal.value;
    if (t <= 0) return;
    final Offset centre = Offset(size.width / 2, size.height * .6);
    final Rect area = Offset.zero & size;

    for (int ring = 0; ring < 2; ring++) {
      final double a = size.width * (ring == 0 ? .48 : .36);
      final double b = size.height * (ring == 0 ? .2 : .24);
      final double tilt = ring == 0 ? .06 : -.14;

      canvas
        ..save()
        ..translate(centre.dx, centre.dy)
        ..rotate(tilt);
      final ui.PathMetric route = (Path()
            ..addArc(
              Rect.fromCenter(
                center: Offset.zero,
                width: a * 2,
                height: b * 2,
              ),
              front ? .1 : math.pi + .25,
              front ? math.pi - .2 : math.pi - .5,
            ))
          .computeMetrics()
          .first;
      drawGoldLine(
        canvas,
        route,
        0,
        route.length * t,
        width: front ? 1.9 : 1.1,
        paint: goldLinePaint(
          Rect.fromCenter(center: Offset.zero, width: a * 2, height: b * 2),
          opacity: front ? 1 : .55,
        ),
      );

      for (int i = 0; i < 2; i++) {
        final double angle = (ring == 0 ? 1 : -1) * turn.value * math.pi * 2 +
            i * math.pi +
            ring * 1.1;
        final double depth = math.sin(angle);
        if ((depth >= 0) != front) continue;
        _smallHeart(
          canvas,
          Offset(math.cos(angle) * a, depth * b),
          size.height * (.075 + .025 * depth) * t,
          -tilt,
        );
      }
      canvas.restore();
    }

    if (front) {
      // A glint that wakes up on the left lobe of the heart.
      final double wink = math.sin(turn.value * math.pi * 6);
      if (wink > .6) {
        paintSpark(
          canvas,
          Offset(size.width * .4, area.height * .26),
          size.height * .14,
          (wink - .6) / .4 * t,
        );
      }
    }
  }

  void _smallHeart(Canvas canvas, Offset at, double r, double turnBack) {
    if (r <= 0) return;
    canvas
      ..save()
      ..translate(at.dx, at.dy)
      ..rotate(turnBack);
    canvas
      ..drawPath(
        goldHeartPath(r),
        Paint()
          ..shader = const RadialGradient(
            center: Alignment(-.4, -.5),
            radius: 1.1,
            colors: <Color>[
              LuxeColors.goldLight,
              LuxeColors.goldBright,
              LuxeColors.goldDeep,
            ],
            stops: <double>[0, .4, 1],
          ).createShader(Rect.fromCircle(center: Offset.zero, radius: r)),
      )
      ..restore();
  }

  @override
  bool shouldRepaint(_OrbitPainter old) =>
      old.turn != turn || old.reveal != reveal || old.front != front;
}

/// Heart centred on zero that fits in a circle of radius [r].
Path goldHeartPath(double r) => Path()
  ..moveTo(0, r * .9)
  ..cubicTo(-r * .5, r * .45, -r, r * .1, -r, -r * .35)
  ..cubicTo(-r, -r * .95, -r * .2, -r, 0, -r * .42)
  ..cubicTo(r * .2, -r, r, -r * .95, r, -r * .35)
  ..cubicTo(r, r * .1, r * .5, r * .45, 0, r * .9)
  ..close();
