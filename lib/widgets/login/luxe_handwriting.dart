import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import 'luxe_painters.dart';
import 'luxe_theme.dart';

/// Lettering that can be written by hand: its exact outline and the path of
/// the pen in real writing order. Keep it in a static or top-level final, so
/// that the curves are prepared only once.
class HandwritingScript {
  HandwritingScript({
    required this.width,
    required this.height,
    required List<String> outline,
    required List<List<int>> pen,
  })  : _outline = _parseOutline(outline),
        _pieces = _buildPieces(pen);

  final double width;
  final double height;
  final Path _outline;
  final List<_PenPiece> _pieces;

  static const int _segmentsPerPiece = 4;

  /// Added to the pen so it always reaches the edge of the outline.
  static const double _overlap = 1.6;

  static Path _parseOutline(List<String> contours) {
    final Path path = Path()..fillType = PathFillType.evenOdd;
    final RegExp token = RegExp(r'[MLCZ]|-?\d+(?:\.\d+)?');
    for (final String contour in contours) {
      final List<String> tokens = token
          .allMatches(contour)
          .map((RegExpMatch match) => match.group(0)!)
          .toList(growable: false);
      int index = 0;
      double next() => double.parse(tokens[index++]);

      while (index < tokens.length) {
        switch (tokens[index++]) {
          case 'M':
            path.moveTo(next(), next());
          case 'L':
            path.lineTo(next(), next());
          case 'C':
            path.cubicTo(next(), next(), next(), next(), next(), next());
          case 'Z':
            path.close();
        }
      }
    }
    return path;
  }

  static List<_PenPiece> _buildPieces(List<List<int>> pen) {
    final List<_PenPiece> pieces = <_PenPiece>[];
    for (final List<int> stroke in pen) {
      final int count = stroke.length ~/ 4;
      for (int from = 0; from < count - 1; from += _segmentsPerPiece) {
        final List<Offset> points = <Offset>[];
        final List<double> moments = <double>[];
        double radius = 0;
        for (int i = from; i <= from + _segmentsPerPiece && i < count; i++) {
          points.add(Offset(stroke[i * 4] / 10, stroke[i * 4 + 1] / 10));
          final double r = stroke[i * 4 + 2] / 10;
          if (r > radius) radius = r;
          moments.add(stroke[i * 4 + 3] / 10000);
        }
        pieces.add(_PenPiece(points, moments, radius * 2 + _overlap));
      }
    }
    return pieces;
  }
}

/// Writes a [HandwritingScript] letter by letter, as if by a pen.
///
/// Each stroke is clipped by the exact outline of the letters, so the finished
/// title is the original lettering.
class LuxeHandwriting extends StatefulWidget {
  const LuxeHandwriting({
    super.key,
    required this.script,
    required this.progress,
    required this.semanticLabel,
    this.shimmer = true,
  });

  final HandwritingScript script;

  /// From 0 (blank) to 1 (fully written).
  final Animation<double> progress;
  final String semanticLabel;

  /// A gold light keeps crossing the finished words.
  final bool shimmer;

  @override
  State<LuxeHandwriting> createState() => _LuxeHandwritingState();
}

class _LuxeHandwritingState extends State<LuxeHandwriting>
    with SingleTickerProviderStateMixin {
  late final AnimationController _shimmer;

  @override
  void initState() {
    super.initState();
    _shimmer = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3800),
    );
    widget.progress.addListener(_onProgress);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _onProgress();
  }

  @override
  void didUpdateWidget(LuxeHandwriting old) {
    super.didUpdateWidget(old);
    if (old.progress != widget.progress) {
      old.progress.removeListener(_onProgress);
      widget.progress.addListener(_onProgress);
    }
    _onProgress();
  }

  void _onProgress() {
    final bool run = widget.shimmer &&
        widget.progress.value >= 1 &&
        !MediaQuery.disableAnimationsOf(context);
    if (run && !_shimmer.isAnimating) {
      _shimmer.repeat();
    } else if (!run && _shimmer.isAnimating) {
      _shimmer
        ..stop()
        ..value = 0;
    }
  }

  @override
  void dispose() {
    widget.progress.removeListener(_onProgress);
    _shimmer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      header: true,
      label: widget.semanticLabel,
      child: RepaintBoundary(
        child: CustomPaint(
          size: Size.infinite,
          painter:
              _HandwritingPainter(widget.script, widget.progress, _shimmer),
        ),
      ),
    );
  }
}

/// A short piece of a stroke, drawn with one width.
class _PenPiece {
  _PenPiece(this.points, this.moments, this.width) : path = _join(points);

  final List<Offset> points;
  final List<double> moments;
  final double width;
  final Path path;

  double get start => moments.first;
  double get end => moments.last;

  static Path _join(List<Offset> points) {
    final Path path = Path()..moveTo(points.first.dx, points.first.dy);
    for (final Offset point in points.skip(1)) {
      path.lineTo(point.dx, point.dy);
    }
    return path;
  }

  /// The part of this piece already written at [moment].
  Path until(double moment) {
    final Path path = Path()..moveTo(points.first.dx, points.first.dy);
    for (int i = 1; i < points.length; i++) {
      if (moments[i] <= moment) {
        path.lineTo(points[i].dx, points[i].dy);
        continue;
      }
      final double span = moments[i] - moments[i - 1];
      final double part = span <= 0 ? 1 : (moment - moments[i - 1]) / span;
      final Offset tip =
          Offset.lerp(points[i - 1], points[i], part.clamp(0.0, 1.0))!;
      path.lineTo(tip.dx, tip.dy);
      break;
    }
    return path;
  }
}

class _HandwritingPainter extends CustomPainter {
  _HandwritingPainter(this.script, this.progress, this.shimmer)
      : super(repaint: Listenable.merge(<Listenable>[progress, shimmer]));

  final HandwritingScript script;
  final Animation<double> progress;
  final Animation<double> shimmer;

  /// The very end of the animation settles into the complete outline.
  static const double _settle = .96;

  @override
  void paint(Canvas canvas, Size size) {
    final double value = progress.value;
    if (value <= 0) return;

    final ui.Shader ink = ui.Gradient.linear(
      Offset.zero,
      Offset(0, script.height),
      const <Color>[Color(0xFF6A3216), LuxeColors.script],
    );

    // One pass of light, then a rest.
    final double sweep = (shimmer.value / .5).clamp(0, 1).toDouble();
    final bool lit = value >= 1 && sweep > 0 && sweep < 1;

    canvas.save();
    canvas.scale(
      size.width / script.width,
      size.height / script.height,
    );

    if (value < 1) {
      final double moment = value / _settle;
      final Paint pen = Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..shader = ink;

      canvas.save();
      canvas.clipPath(script._outline);
      for (final _PenPiece piece in script._pieces) {
        // Pieces are stored in writing order.
        if (piece.start >= moment) break;
        pen.strokeWidth = piece.width;
        canvas.drawPath(
          piece.end <= moment ? piece.path : piece.until(moment),
          pen,
        );
      }
      canvas.restore();
    }

    final Rect box = Rect.fromLTWH(0, 0, script.width, script.height);
    if (lit) canvas.saveLayer(box, Paint());

    final double settled = ((value - _settle) / (1 - _settle)).clamp(0.0, 1.0);
    if (settled > 0) {
      canvas.drawPath(
        script._outline,
        Paint()
          ..isAntiAlias = true
          ..color = Color.fromRGBO(0, 0, 0, settled)
          ..shader = ink,
      );
    }
    if (lit) {
      canvas
        ..drawRect(
          box,
          Paint()
            ..blendMode = BlendMode.srcATop
            ..shader = LinearGradient(
              begin: const Alignment(-1, -.3),
              end: const Alignment(1, .3),
              colors: const <Color>[
                Color(0x00C58B46),
                Color(0xFFBB7420),
                Color(0xFFEAB65C),
                Color(0xFFBB7420),
                Color(0x00C58B46),
              ],
              stops: const <double>[.34, .45, .5, .55, .66],
              transform: SlideGradient(
                -.75 + 1.5 * Curves.easeInOutSine.transform(sweep),
              ),
            ).createShader(box),
        )
        ..restore();
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_HandwritingPainter old) =>
      old.progress != progress ||
      old.shimmer != shimmer ||
      old.script != script;
}
