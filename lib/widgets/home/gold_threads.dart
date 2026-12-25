import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../login/luxe_theme.dart';
import 'home_motion.dart';
import 'script_text.dart';

// ---------------------------------------------------------------------------
// The line
// ---------------------------------------------------------------------------

/// Draws a part of [route] as a hairline that gets thinner towards both ends,
/// like the stroke of a fine pen.
void drawGoldLine(
  Canvas canvas,
  ui.PathMetric route,
  double from,
  double to, {
  required double width,
  required Paint paint,
}) {
  final double length = to - from;
  if (length < 1) return;
  final int steps = math.max(8, (length / 5).ceil());
  final List<Offset> upper = <Offset>[];
  final List<Offset> lower = <Offset>[];
  for (int i = 0; i <= steps; i++) {
    final double u = i / steps;
    final ui.Tangent? at = route.getTangentForOffset(from + length * u);
    if (at == null) continue;
    final double half = width / 2 * math.sqrt(math.sin(math.pi * u).abs());
    final Offset normal = Offset(-at.vector.dy, at.vector.dx) * half;
    upper.add(at.position + normal);
    lower.add(at.position - normal);
  }
  canvas.drawPath(
    Path()..addPolygon(<Offset>[...upper, ...lower.reversed], true),
    paint,
  );
}

/// Calm gold for the hairlines, without any texture.
Paint goldLinePaint(Rect area, {double opacity = 1}) {
  final int alpha = (255 * opacity.clamp(0, 1)).round();
  return Paint()
    ..isAntiAlias = true
    ..shader = LinearGradient(
      colors: <Color>[
        LuxeColors.goldDeep.withAlpha(alpha),
        LuxeColors.gold.withAlpha(alpha),
        LuxeColors.goldBright.withAlpha(alpha),
        LuxeColors.gold.withAlpha(alpha),
        LuxeColors.goldDeep.withAlpha(alpha),
      ],
    ).createShader(area);
}

ui.PathMetric _metric(Path path) => path.computeMetrics().first;

/// Small four-pointed star.
void _star(Canvas canvas, Offset at, double radius, Paint paint) {
  final double thin = radius * .14;
  canvas.drawPath(
    Path()
      ..moveTo(at.dx, at.dy - radius)
      ..quadraticBezierTo(at.dx + thin, at.dy - thin, at.dx + radius, at.dy)
      ..quadraticBezierTo(at.dx + thin, at.dy + thin, at.dx, at.dy + radius)
      ..quadraticBezierTo(at.dx - thin, at.dy + thin, at.dx - radius, at.dy)
      ..quadraticBezierTo(at.dx - thin, at.dy - thin, at.dx, at.dy - radius)
      ..close(),
    paint,
  );
}

// ---------------------------------------------------------------------------
// Between the sections
// ---------------------------------------------------------------------------

/// Shapes of the ornament placed between two sections.
enum FlourishStyle {
  /// Two halves that open from a star in the middle.
  centred,

  /// A long stroke, then shorter and shorter ones towards the right.
  trailingRight,

  /// The same, towards the left.
  trailingLeft,
}

/// Fine broken gold lines that draw themselves when they scroll into view.
/// A soft light slides along them while the page moves.
class GoldFlourish extends StatelessWidget {
  const GoldFlourish({
    super.key,
    required this.height,
    this.style = FlourishStyle.centred,
  });

  final double height;
  final FlourishStyle style;

  @override
  Widget build(BuildContext context) => _DrawnOnScroll(
        height: height,
        painter: (Animation<double> draw, ScrollController scroll) =>
            _FlourishPainter(draw, scroll, style),
      );
}

/// The same ornament, drawn by an animation of the page instead of the scroll.
class GoldOrnament extends StatelessWidget {
  const GoldOrnament({
    super.key,
    required this.width,
    required this.height,
    required this.progress,
    this.style = FlourishStyle.centred,
  });

  final double width;
  final double height;
  final Animation<double> progress;
  final FlourishStyle style;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
        child: CustomPaint(
          size: Size(width, height),
          painter: _FlourishPainter(progress, null, style),
        ),
      );
}

/// The last ornament of the page: an open heart made of two strokes.
class GoldHeart extends StatelessWidget {
  const GoldHeart({super.key, required this.height});

  final double height;

  @override
  Widget build(BuildContext context) => _DrawnOnScroll(
        height: height,
        painter: (Animation<double> draw, ScrollController scroll) =>
            _HeartLinePainter(draw),
      );
}

class _DrawnOnScroll extends StatefulWidget {
  const _DrawnOnScroll({required this.height, required this.painter});

  final double height;
  final CustomPainter Function(
    Animation<double> draw,
    ScrollController scroll,
  ) painter;

  @override
  State<_DrawnOnScroll> createState() => _DrawnOnScrollState();
}

class _DrawnOnScrollState extends State<_DrawnOnScroll>
    with SingleTickerProviderStateMixin {
  late final AnimationController _draw = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1700),
  );
  HomeMotion? _motion;
  bool _done = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_done) return;
    _detach();
    if (MediaQuery.disableAnimationsOf(context)) {
      _done = true;
      _draw.value = 1;
      return;
    }
    _motion = HomeMotion.of(context)
      ..scroll.addListener(_check)
      ..ready.addListener(_check);
    WidgetsBinding.instance.addPostFrameCallback((_) => _check());
  }

  void _detach() {
    _motion?.scroll.removeListener(_check);
    _motion?.ready.removeListener(_check);
    _motion = null;
  }

  void _check() {
    if (_done || !mounted || !(_motion?.ready.value ?? false)) return;
    final RenderObject? box = context.findRenderObject();
    if (box is! RenderBox || !box.hasSize) return;
    final double middle = box.localToGlobal(box.size.center(Offset.zero)).dy;
    if (middle < MediaQuery.sizeOf(context).height * .86) {
      _done = true;
      _detach();
      _draw.forward();
    }
  }

  @override
  void dispose() {
    _detach();
    _draw.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
        child: IgnorePointer(
          child: RepaintBoundary(
            child: SizedBox(
              width: double.infinity,
              height: widget.height,
              child: CustomPaint(
                painter: widget.painter(_draw, HomeMotion.of(context).scroll),
              ),
            ),
          ),
        ),
      );
}

/// One stroke of an ornament.
class _Stroke {
  const _Stroke(
    this.from,
    this.to,
    this.width, {
    this.start = 0,
    this.second = false,
    this.fromEnd = false,
  });

  /// Limits, as fractions of the page width.
  final double from;
  final double to;
  final double width;

  /// Moment of the drawing when this stroke begins.
  final double start;

  /// True for the paler line that crosses the main one.
  final bool second;

  /// True when the pen moves from right to left.
  final bool fromEnd;
}

class _FlourishPainter extends CustomPainter {
  _FlourishPainter(this.draw, this.scroll, this.style)
      : super(repaint: Listenable.merge(<Listenable?>[draw, scroll]));

  final Animation<double> draw;
  final ScrollController? scroll;
  final FlourishStyle style;

  static const List<_Stroke> _centred = <_Stroke>[
    _Stroke(.07, .335, 1.25, start: .12, fromEnd: true),
    _Stroke(.36, .425, 1, start: .04, fromEnd: true),
    _Stroke(.575, .64, 1, start: .04),
    _Stroke(.665, .93, 1.25, start: .12),
    _Stroke(.17, .39, .7, start: .28, second: true, fromEnd: true),
    _Stroke(.61, .83, .7, start: .28, second: true),
  ];

  static const List<_Stroke> _trailing = <_Stroke>[
    _Stroke(.05, .52, 1.3),
    _Stroke(.555, .70, 1.05, start: .3),
    _Stroke(.73, .795, .9, start: .42),
    _Stroke(.82, .85, .8, start: .5),
    _Stroke(.16, .44, .7, start: .18, second: true),
    _Stroke(.5, .62, .6, start: .36, second: true),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    if (draw.value <= 0 || size.isEmpty) return;
    final bool mirrored = style == FlourishStyle.trailingLeft;
    if (mirrored) {
      canvas
        ..save()
        ..translate(size.width, 0)
        ..scale(-1, 1);
    }

    final bool centred = style == FlourishStyle.centred;
    final double w = size.width;
    final double y = size.height * .5;
    final double wave = centred ? 4 : 6;
    final Rect area = Offset.zero & size;
    final ui.PathMetric first = _metric(_wave(w, y, wave));
    final ui.PathMetric second = _metric(_wave(w, y, -wave * .9));

    for (final _Stroke stroke in centred ? _centred : _trailing) {
      final double t = Curves.easeInOutCubic.transform(
        ((draw.value - stroke.start) / (1 - stroke.start) * 1.15)
            .clamp(0, 1)
            .toDouble(),
      );
      if (t <= 0) continue;
      final ui.PathMetric route = stroke.second ? second : first;
      final double a = route.length * stroke.from;
      final double b = route.length * stroke.to;
      drawGoldLine(
        canvas,
        route,
        stroke.fromEnd ? b - (b - a) * t : a,
        stroke.fromEnd ? b : a + (b - a) * t,
        width: stroke.width,
        paint: goldLinePaint(area, opacity: stroke.second ? .5 : .95),
      );
    }

    // The light: a short pale stroke that follows the scroll.
    final ScrollController? page = scroll;
    final double offset =
        page != null && page.hasClients ? page.offset : 0;
    final double at = (.2 + offset / 900) % 1.2 - .1;
    for (final _Stroke stroke in centred ? _centred : _trailing) {
      if (stroke.second || draw.value < 1) continue;
      final double a = math.max(stroke.from, at - .06);
      final double b = math.min(stroke.to, at + .06);
      if (b <= a) continue;
      drawGoldLine(
        canvas,
        first,
        first.length * a,
        first.length * b,
        width: stroke.width * 1.15,
        paint: Paint()..color = const Color(0xD9FFF3D6),
      );
    }

    final double shown =
        Curves.easeOutBack.transform((draw.value * 2.2).clamp(0, 1).toDouble());
    final Paint gold = Paint()..color = LuxeColors.gold;
    if (centred) {
      _star(canvas, Offset(w / 2, y), 6.5 * shown, gold);
      canvas
        ..drawCircle(Offset(w / 2 - 14, y), 1 * shown, gold)
        ..drawCircle(Offset(w / 2 + 14, y), 1 * shown, gold);
    } else {
      final double late = Curves.easeOutBack
          .transform(((draw.value - .7) / .3).clamp(0, 1).toDouble());
      final ui.Tangent? end = first.getTangentForOffset(first.length * .885);
      if (end != null && late > 0) _star(canvas, end.position, 4.5 * late, gold);
    }
    if (mirrored) canvas.restore();
  }

  static Path _wave(double w, double y, double wave) => Path()
    ..moveTo(0, y + wave * .4)
    ..cubicTo(w * .18, y - wave, w * .32, y - wave, w * .5, y)
    ..cubicTo(w * .68, y + wave, w * .82, y + wave, w, y - wave * .4);

  @override
  bool shouldRepaint(_FlourishPainter old) =>
      old.draw != draw || old.scroll != scroll || old.style != style;
}

class _HeartLinePainter extends CustomPainter {
  _HeartLinePainter(this.draw) : super(repaint: draw);

  final Animation<double> draw;

  @override
  void paint(Canvas canvas, Size size) {
    if (draw.value <= 0) return;
    final double t = Curves.easeInOutCubic.transform(draw.value);
    final Offset c = size.center(Offset.zero);
    final double s = math.min(size.height * .3, 26);
    final Rect area = Rect.fromCenter(center: c, width: s * 9, height: s * 3);

    for (final double d in <double>[-1, 1]) {
      // Each half starts at the side, dips to the point and rises to the lobe.
      final ui.PathMetric half = _metric(
        Path()
          ..moveTo(c.dx + d * s * 4.4, c.dy + s * .55)
          ..cubicTo(
            c.dx + d * s * 3,
            c.dy + s * .2,
            c.dx + d * s * 1.9,
            c.dy + s * 1.25,
            c.dx - d * s * .06,
            c.dy + s * 1.02,
          ),
      );
      final ui.PathMetric lobe = _metric(
        Path()
          ..moveTo(c.dx + d * s * .1, c.dy + s * .86)
          ..cubicTo(
            c.dx + d * s * .75,
            c.dy + s * .4,
            c.dx + d * s * 1.3,
            c.dy,
            c.dx + d * s * 1.12,
            c.dy - s * .5,
          )
          ..cubicTo(
            c.dx + d * s * .95,
            c.dy - s * 1,
            c.dx + d * s * .25,
            c.dy - s * .98,
            c.dx + d * s * .07,
            c.dy - s * .36,
          ),
      );
      final double side = (t * 1.6).clamp(0, 1).toDouble();
      final double up = ((t - .3) / .7).clamp(0, 1).toDouble();
      drawGoldLine(
        canvas,
        half,
        0,
        half.length * .84 * side,
        width: 1.1,
        paint: goldLinePaint(area, opacity: .8),
      );
      drawGoldLine(
        canvas,
        lobe,
        0,
        lobe.length * up,
        width: 1.7,
        paint: goldLinePaint(area),
      );
    }
  }

  @override
  bool shouldRepaint(_HeartLinePainter old) => old.draw != draw;
}

// ---------------------------------------------------------------------------
// Page transition
// ---------------------------------------------------------------------------

/// Opens a page with a soft fade while a few hairlines cross the screen.
///
/// Use it like `MaterialPageRoute`.
class GoldLineRoute<T> extends PageRouteBuilder<T> {
  GoldLineRoute({required WidgetBuilder builder, super.settings})
      : super(
          transitionDuration: const Duration(milliseconds: 780),
          reverseTransitionDuration: const Duration(milliseconds: 420),
          pageBuilder: (
            BuildContext context,
            Animation<double> animation,
            Animation<double> secondaryAnimation,
          ) =>
              builder(context),
          transitionsBuilder: (
            BuildContext context,
            Animation<double> animation,
            Animation<double> secondaryAnimation,
            Widget child,
          ) =>
              Stack(
            fit: StackFit.expand,
            children: <Widget>[
              FadeTransition(
                opacity: animation.drive(
                  CurveTween(
                    curve: const Interval(.15, .8, curve: Curves.easeInOut),
                  ),
                ),
                child: SlideTransition(
                  position: animation.drive(
                    Tween<Offset>(
                      begin: const Offset(0, .025),
                      end: Offset.zero,
                    ).chain(CurveTween(curve: Curves.easeOutCubic)),
                  ),
                  child: child,
                ),
              ),
              IgnorePointer(
                child: CustomPaint(painter: _RoutePainter(animation)),
              ),
            ],
          ),
        );
}

class _RoutePainter extends CustomPainter {
  _RoutePainter(this.progress) : super(repaint: progress);

  final Animation<double> progress;

  /// Height, bend and delay of each line.
  static const List<List<double>> _lines = <List<double>>[
    <double>[.36, .05, 0],
    <double>[.40, -.04, .1],
    <double>[.62, -.05, .06],
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final double t = progress.value;
    if (t <= 0 || t >= 1) return;
    for (final List<double> line in _lines) {
      final double p = ((t - line[2]) / .85).clamp(0, 1).toDouble();
      final ui.PathMetric route = _metric(
        Path()
          ..moveTo(-20, size.height * (line[0] + line[1]))
          ..cubicTo(
            size.width * .35,
            size.height * (line[0] - line[1]),
            size.width * .65,
            size.height * (line[0] + line[1]),
            size.width + 20,
            size.height * (line[0] - line[1]),
          ),
      );
      final double head = Curves.easeOutCubic.transform(p);
      final double tail = Curves.easeInCubic.transform(p);
      final double a = route.length * tail;
      final double b = route.length * head;
      final double cut = a + (b - a) * .68;
      final Paint paint = goldLinePaint(
        Offset.zero & size,
        opacity: math.sin(math.pi * t),
      );
      // Two strokes with a breath between them.
      drawGoldLine(canvas, route, a, cut, width: 1.3, paint: paint);
      drawGoldLine(canvas, route, cut + 12, b, width: 1, paint: paint);
    }
  }

  @override
  bool shouldRepaint(_RoutePainter old) => old.progress != progress;
}

// ---------------------------------------------------------------------------
// Borders
// ---------------------------------------------------------------------------

/// Cream card whose fine gold border is drawn while it appears.
class StitchedCard extends StatelessWidget {
  const StitchedCard({
    super.key,
    required this.progress,
    required this.child,
    this.radius = 20,
    this.stitches = false,
    this.shadow = false,
  });

  final Animation<double> progress;
  final Widget child;
  final double radius;

  /// Adds four open corners inside the border.
  final bool stitches;
  final bool shadow;

  @override
  Widget build(BuildContext context) => DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(radius),
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: <Color>[Color(0xFFFDF2E8), Color(0xFFF9E8DA)],
          ),
          boxShadow: shadow
              ? const <BoxShadow>[
                  BoxShadow(
                    color: LuxeColors.shadow,
                    blurRadius: 14,
                    offset: Offset(0, 6),
                  ),
                ]
              : null,
        ),
        child: CustomPaint(
          foregroundPainter: _SeamPainter(progress, radius, stitches),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(radius),
            child: Stack(
              fit: StackFit.passthrough,
              children: <Widget>[
                child,
                Positioned.fill(
                  child: GoldShimmer(
                    progress: progress.drive(
                      CurveTween(curve: const Interval(.45, 1)),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
}

class _SeamPainter extends CustomPainter {
  _SeamPainter(this.progress, this.radius, this.stitches)
      : super(repaint: progress);

  final Animation<double> progress;
  final double radius;
  final bool stitches;

  @override
  void paint(Canvas canvas, Size size) {
    final double t = progress.value;
    if (t <= 0) return;
    final Rect rect = (Offset.zero & size).deflate(.6);
    final ui.PathMetric edge = _metric(
      Path()..addRRect(RRect.fromRectAndRadius(rect, Radius.circular(radius))),
    );
    final Paint gold = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: <Color>[
          LuxeColors.goldBright,
          LuxeColors.goldLight,
          LuxeColors.gold,
          LuxeColors.goldLight,
          LuxeColors.gold,
        ],
      ).createShader(rect);

    if (t >= 1) {
      canvas.drawPath(edge.extractPath(0, edge.length), gold);
    } else {
      final double half = edge.length * t / 2;
      canvas
        ..drawPath(edge.extractPath(0, half), gold)
        ..drawPath(edge.extractPath(edge.length - half, edge.length), gold);
    }

    if (stitches && t > .4) {
      final double corner = (t - .4) / .6;
      const double inset = 6;
      final double r = math.max(radius - inset, 4);
      final Rect inner = rect.deflate(inset);
      final double arm = 26 * corner;
      final Paint line = goldLinePaint(rect, opacity: .85 * corner);
      for (final double sx in <double>[1, -1]) {
        for (final double sy in <double>[1, -1]) {
          final double x = sx > 0 ? inner.left : inner.right;
          final double y = sy > 0 ? inner.top : inner.bottom;
          final ui.PathMetric bracket = _metric(
            Path()
              ..moveTo(x, y + sy * (r + arm))
              ..lineTo(x, y + sy * r)
              ..quadraticBezierTo(x, y, x + sx * r, y)
              ..lineTo(x + sx * (r + arm), y),
          );
          drawGoldLine(
            canvas,
            bracket,
            0,
            bracket.length,
            width: 1.1,
            paint: line,
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(_SeamPainter old) =>
      old.progress != progress ||
      old.radius != radius ||
      old.stitches != stitches;
}
