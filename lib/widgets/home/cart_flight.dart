import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../login/luxe_theme.dart';
import 'gold_threads.dart';
import 'home_motion.dart';

/// Layer where product pictures fly to the cart along a fine gold line.
class CartFlightLayer extends StatefulWidget {
  const CartFlightLayer({super.key});

  @override
  State<CartFlightLayer> createState() => CartFlightLayerState();
}

class CartFlightLayerState extends State<CartFlightLayer>
    with TickerProviderStateMixin {
  final List<_Flight> _flights = <_Flight>[];

  /// Both rectangles are in screen coordinates.
  void launch({
    required ImageProvider image,
    required Rect from,
    required Rect to,
    required VoidCallback onLanded,
  }) {
    if (MediaQuery.disableAnimationsOf(context)) {
      onLanded();
      return;
    }
    final RenderBox box = context.findRenderObject()! as RenderBox;
    final Offset start = box.globalToLocal(from.center);
    final Offset end = box.globalToLocal(to.center);
    final _Flight flight = _Flight(
      image: image,
      controller: AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 950),
      ),
      route: (Path()
            ..moveTo(start.dx, start.dy)
            ..quadraticBezierTo(
              (start.dx + end.dx) / 2 - 60,
              (start.dy < end.dy ? start.dy : end.dy) - 110,
              end.dx,
              end.dy,
            ))
          .computeMetrics()
          .first,
    );
    setState(() => _flights.add(flight));
    flight.controller.forward().whenComplete(() {
      if (!mounted) return;
      setState(() => _flights.remove(flight));
      flight.controller.dispose();
      onLanded();
    });
  }

  @override
  void dispose() {
    for (final _Flight flight in _flights) {
      flight.controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
        child: Stack(
          fit: StackFit.expand,
          children: <Widget>[
            for (final _Flight flight in _flights)
              AnimatedBuilder(
                key: ObjectKey(flight),
                animation: flight.controller,
                builder: (BuildContext context, Widget? child) {
                  final double t =
                      Curves.easeInOutCubic.transform(flight.controller.value);
                  final Offset at = flight.route
                          .getTangentForOffset(flight.route.length * t)
                          ?.position ??
                      Offset.zero;
                  final double size = 58 - 38 * t;
                  return CustomPaint(
                    painter: _TrailPainter(flight.route, t),
                    child: Stack(
                      children: <Widget>[
                        Positioned(
                          left: at.dx - size / 2,
                          top: at.dy - size / 2,
                          width: size,
                          height: size,
                          child: child!,
                        ),
                      ],
                    ),
                  );
                },
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: LuxeColors.goldBright, width: 2),
                    image: DecorationImage(
                      image: flight.image,
                      fit: BoxFit.cover,
                    ),
                    boxShadow: const <BoxShadow>[
                      BoxShadow(color: Color(0x80C58B46), blurRadius: 14),
                    ],
                  ),
                ),
              ),
          ],
        ),
      );
}

class _Flight {
  _Flight({required this.image, required this.controller, required this.route});

  final ImageProvider image;
  final AnimationController controller;
  final ui.PathMetric route;
}

class _TrailPainter extends CustomPainter {
  const _TrailPainter(this.route, this.t);

  final ui.PathMetric route;
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final double head = route.length * t;
    final double tail = route.length * (t * 1.5 - .5).clamp(0, 1).toDouble();
    if (head <= tail) return;
    drawGoldLine(
      canvas,
      route,
      tail,
      head,
      width: 1.4,
      paint: goldLinePaint(Offset.zero & size),
    );
    final Offset? at = route.getTangentForOffset(head)?.position;
    if (at != null) paintSpark(canvas, at, 16 - 6 * t, .6);
  }

  @override
  bool shouldRepaint(_TrailPainter old) => old.t != t;
}
