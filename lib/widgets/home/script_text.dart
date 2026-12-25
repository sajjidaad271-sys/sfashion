import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../login/luxe_painters.dart';
import '../login/luxe_theme.dart';
import 'home_motion.dart';
import 'script_pen_data.dart';

/// Script text written by a pen, one letter after the other.
///
/// It works with any text: letters come from the Alex Brush font and the pen
/// follows the strokes of [kScriptPen]. With [shimmer], a gold light keeps
/// crossing the finished words.
class ScriptReveal extends StatefulWidget {
  const ScriptReveal({
    super.key,
    required this.text,
    required this.size,
    required this.progress,
    this.color = LuxeColors.script,
    this.shimmer = false,
  });

  final String text;
  final double size;

  /// From 0 (blank) to 1 (fully written).
  final Animation<double> progress;
  final Color color;
  final bool shimmer;

  @override
  State<ScriptReveal> createState() => _ScriptRevealState();
}

class _ScriptRevealState extends State<ScriptReveal>
    with SingleTickerProviderStateMixin {
  late final AnimationController _shimmer;
  late _Lettering _lettering;

  @override
  void initState() {
    super.initState();
    _shimmer = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3400),
    );
    widget.progress.addListener(_onProgress);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _layOut();
    _onProgress();
  }

  @override
  void didUpdateWidget(ScriptReveal old) {
    super.didUpdateWidget(old);
    if (old.progress != widget.progress) {
      old.progress.removeListener(_onProgress);
      widget.progress.addListener(_onProgress);
    }
    if (old.text != widget.text ||
        old.size != widget.size ||
        old.color != widget.color) {
      _lettering.dispose();
      _create();
    }
    _onProgress();
  }

  bool _laidOut = false;

  void _layOut() {
    if (_laidOut) _lettering.dispose();
    _create();
  }

  void _create() {
    _laidOut = true;
    _lettering = _Lettering(
      widget.text,
      MediaQuery.textScalerOf(context).scale(widget.size),
      widget.color,
    );
  }

  /// The light starts once the last letter is finished.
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
    _lettering.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Semantics(
        label: widget.text,
        child: RepaintBoundary(
          child: CustomPaint(
            size: _lettering.size,
            painter: _ScriptPainter(_lettering, widget.progress, _shimmer),
          ),
        ),
      );
}

/// Handwriting that starts when its card has begun to appear, and takes its
/// own time whatever the speed of the card.
class WrittenOnReveal extends StatefulWidget {
  const WrittenOnReveal({
    super.key,
    required this.text,
    required this.size,
    required this.reveal,
    this.shimmer = true,
  });

  final String text;
  final double size;
  final Animation<double> reveal;
  final bool shimmer;

  @override
  State<WrittenOnReveal> createState() => _WrittenOnRevealState();
}

class _WrittenOnRevealState extends State<WrittenOnReveal>
    with SingleTickerProviderStateMixin {
  late final AnimationController _write = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2600),
  );
  late final Animation<double> _eased =
      _write.drive(CurveTween(curve: Curves.easeInOutSine));

  @override
  void initState() {
    super.initState();
    widget.reveal.addListener(_start);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) _write.value = 1;
    _start();
  }

  void _start() {
    if (widget.reveal.value > .35 && _write.value == 0) _write.forward();
  }

  @override
  void dispose() {
    widget.reveal.removeListener(_start);
    _write.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ScriptReveal(
        text: widget.text,
        size: widget.size,
        progress: _eased,
        shimmer: widget.shimmer,
      );
}

/// A stroke of the pen placed on the line, with its share of the time.
class _PenStroke {
  const _PenStroke(this.points, this.widths, this.start, this.end);

  final List<Offset> points;
  final List<double> widths;
  final double start;
  final double end;
}

/// The laid out text and the route of the pen over it.
class _Lettering {
  _Lettering(this.text, this.fontSize, Color color)
      : _painter = TextPainter(
          textDirection: TextDirection.ltr,
          maxLines: 1,
          text: TextSpan(
            text: text,
            style: homeScript(fontSize, color: color).copyWith(
              // Joined letters would not match the strokes.
              fontFeatures: const <ui.FontFeature>[
                ui.FontFeature.disable('liga'),
              ],
            ),
          ),
        ) {
    _painter.layout();
    // Script letters reach outside their line box.
    origin = Offset(fontSize * .2, fontSize * .1);
    size = Size(
      _painter.width + fontSize * .5,
      _painter.height + fontSize * .26,
    );
    strokes = _place();
  }

  final String text;
  final double fontSize;
  final TextPainter _painter;
  late final Offset origin;
  late final Size size;
  late final List<_PenStroke> strokes;

  void dispose() => _painter.dispose();

  void paintText(Canvas canvas) => _painter.paint(canvas, origin);

  List<_PenStroke> _place() {
    final double baseline = origin.dy +
        _painter.computeDistanceToActualBaseline(TextBaseline.alphabetic);
    // Time is counted in pen travel; lifting the pen costs a little too.
    final double liftStroke = fontSize * .06;
    final double liftLetter = fontSize * .16;

    final List<List<Offset>> points = <List<Offset>>[];
    final List<List<double>> widths = <List<double>>[];
    final List<double> starts = <double>[];
    final List<double> ends = <double>[];
    double clock = 0;

    for (int i = 0; i < text.length; i++) {
      final double x = origin.dx +
          _painter.getOffsetForCaret(TextPosition(offset: i), Rect.zero).dx;
      final List<List<int>>? letter = kScriptPen[text[i]];
      if (letter == null) {
        if (text[i].trim().isNotEmpty) {
          // Unknown sign: a single wide stroke uncovers it.
          final double next = origin.dx +
              _painter
                  .getOffsetForCaret(TextPosition(offset: i + 1), Rect.zero)
                  .dx;
          points.add(<Offset>[
            Offset(x, baseline - fontSize * .3),
            Offset(next, baseline - fontSize * .3),
          ]);
          widths.add(<double>[fontSize * 1.4, fontSize * 1.4]);
          starts.add(clock);
          clock += (next - x).abs();
          ends.add(clock);
        }
        clock += liftLetter;
        continue;
      }
      for (final List<int> stroke in letter) {
        final List<Offset> line = <Offset>[];
        final List<double> pen = <double>[];
        double travel = 0;
        for (int k = 0; k + 2 < stroke.length; k += 3) {
          final Offset at = Offset(
            x + stroke[k] / 1000 * fontSize,
            baseline + stroke[k + 1] / 1000 * fontSize,
          );
          if (line.isNotEmpty) travel += (at - line.last).distance;
          line.add(at);
          // A bit wider than the letter: the text itself trims the excess.
          pen.add((stroke[k + 2] / 1000 * 2 + .022) * fontSize);
        }
        points.add(line);
        widths.add(pen);
        starts.add(clock);
        clock += math.max(travel, fontSize * .05);
        ends.add(clock);
        clock += liftStroke;
      }
      clock += liftLetter;
    }

    final double total = ends.isEmpty ? 1 : ends.last;
    return <_PenStroke>[
      for (int i = 0; i < points.length; i++)
        _PenStroke(points[i], widths[i], starts[i] / total, ends[i] / total),
    ];
  }
}

class _ScriptPainter extends CustomPainter {
  _ScriptPainter(this.lettering, this.progress, this.shimmer)
      : super(repaint: Listenable.merge(<Listenable>[progress, shimmer]));

  final _Lettering lettering;
  final Animation<double> progress;
  final Animation<double> shimmer;

  /// Share of the time used to write; the rest settles the text.
  static const double _written = .94;

  @override
  void paint(Canvas canvas, Size size) {
    final double t = progress.value;
    if (t <= 0) return;
    // Generous, because some swashes leave the box.
    final Rect bounds =
        (Offset.zero & lettering.size).inflate(lettering.fontSize * .4);

    if (t < 1) {
      final double moment = t / _written;
      canvas.saveLayer(bounds, Paint());
      final Offset? tip = _writeMask(canvas, moment);
      final double settled =
          ((t - _written) / (1 - _written)).clamp(0, 1).toDouble();
      if (settled > 0) {
        canvas.drawRect(bounds, Paint()..color = Color.fromRGBO(0, 0, 0, settled));
      }
      canvas.saveLayer(bounds, Paint()..blendMode = BlendMode.srcIn);
      lettering.paintText(canvas);
      canvas
        ..restore()
        ..restore();
      if (tip != null && moment < 1) {
        paintSpark(canvas, tip, lettering.fontSize * .17, .85);
      }
      return;
    }

    // One pass of light, then a rest.
    final double sweep = (shimmer.value / .55).clamp(0, 1).toDouble();
    if (sweep <= 0 || sweep >= 1) {
      lettering.paintText(canvas);
      return;
    }
    canvas.saveLayer(bounds, Paint());
    lettering.paintText(canvas);
    canvas
      ..drawRect(
        bounds,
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
            stops: const <double>[.3, .43, .5, .57, .7],
            transform: SlideGradient(
              -.75 + 1.5 * Curves.easeInOutSine.transform(sweep),
            ),
          ).createShader(bounds),
      )
      ..restore();
  }

  /// Uncovers what the pen has passed over; returns where the pen is.
  Offset? _writeMask(Canvas canvas, double moment) {
    final Paint pen = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    Offset? tip;
    for (final _PenStroke stroke in lettering.strokes) {
      if (stroke.start >= moment) break;
      final double part = stroke.end <= stroke.start
          ? 1
          : ((moment - stroke.start) / (stroke.end - stroke.start))
              .clamp(0, 1)
              .toDouble();
      final double reach = part * (stroke.points.length - 1);
      for (int i = 1; i < stroke.points.length; i++) {
        if (i - 1 >= reach && i > 1) break;
        final double k = (reach - (i - 1)).clamp(0, 1).toDouble();
        final Offset to =
            Offset.lerp(stroke.points[i - 1], stroke.points[i], k)!;
        pen.strokeWidth = math.max(stroke.widths[i - 1], stroke.widths[i]);
        // A tiny offset keeps single dots visible.
        canvas.drawLine(
          stroke.points[i - 1],
          to + const Offset(.01, 0),
          pen,
        );
        tip = to;
      }
    }
    return tip;
  }

  @override
  bool shouldRepaint(_ScriptPainter old) =>
      old.lettering != lettering ||
      old.progress != progress ||
      old.shimmer != shimmer;
}

/// Light that crosses a photo or a placeholder.
class GoldShimmer extends StatelessWidget {
  const GoldShimmer({super.key, required this.progress});

  /// One pass of the light from 0 to 1.
  final Animation<double> progress;

  @override
  Widget build(BuildContext context) => IgnorePointer(
        child: CustomPaint(
          size: Size.infinite,
          painter: _ShimmerPainter(progress),
        ),
      );
}

class _ShimmerPainter extends CustomPainter {
  _ShimmerPainter(this.progress) : super(repaint: progress);

  final Animation<double> progress;

  @override
  void paint(Canvas canvas, Size size) {
    final double t = progress.value;
    if (t <= 0 || t >= 1 || size.isEmpty) return;
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = LinearGradient(
          begin: const Alignment(-1, -.45),
          end: const Alignment(1, .45),
          colors: const <Color>[
            Color(0x00FFF3D6),
            Color(0x59FFE3B0),
            Color(0xA6FFFBF0),
            Color(0x59FFE3B0),
            Color(0x00FFF3D6),
          ],
          stops: const <double>[.3, .43, .5, .57, .7],
          transform: SlideGradient(-.8 + 1.6 * t),
        ).createShader(Offset.zero & size),
    );
  }

  @override
  bool shouldRepaint(_ShimmerPainter old) => old.progress != progress;
}

/// Photo that shimmers while it loads, then fades in.
class ShimmerImage extends StatelessWidget {
  const ShimmerImage({
    super.key,
    required this.image,
    this.fit = BoxFit.cover,
    this.alignment = Alignment.center,
  });

  final ImageProvider image;
  final BoxFit fit;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) => Image(
        image: image,
        fit: fit,
        alignment: alignment,
        filterQuality: FilterQuality.medium,
        gaplessPlayback: true,
        excludeFromSemantics: true,
        frameBuilder: (
          BuildContext context,
          Widget child,
          int? frame,
          bool wasSynchronouslyLoaded,
        ) {
          if (wasSynchronouslyLoaded) return child;
          return Stack(
            fit: StackFit.passthrough,
            children: <Widget>[
              AnimatedOpacity(
                opacity: frame == null ? 0 : 1,
                duration: const Duration(milliseconds: 420),
                curve: Curves.easeOutCubic,
                child: child,
              ),
              if (frame == null)
                const Positioned.fill(child: _ShimmerPlaceholder()),
            ],
          );
        },
        errorBuilder: (_, __, ___) =>
            const ColoredBox(color: LuxeColors.fieldBottom),
      );
}

class _ShimmerPlaceholder extends StatefulWidget {
  const _ShimmerPlaceholder();

  @override
  State<_ShimmerPlaceholder> createState() => _ShimmerPlaceholderState();
}

class _ShimmerPlaceholderState extends State<_ShimmerPlaceholder>
    with SingleTickerProviderStateMixin {
  late final AnimationController _run = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1300),
  )..repeat();

  @override
  void dispose() {
    _run.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ColoredBox(
        color: LuxeColors.fieldBottom,
        child: GoldShimmer(progress: _run),
      );
}
