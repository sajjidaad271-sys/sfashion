import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import 'luxe_theme.dart';
import 'welcome_script_data.dart';

/// Moves a gradient horizontally by a fraction of the painted width.
class SlideGradient extends GradientTransform {
  const SlideGradient(this.fraction);

  final double fraction;

  @override
  Matrix4? transform(Rect bounds, {TextDirection? textDirection}) =>
      Matrix4.translationValues(bounds.width * fraction, 0, 0);
}

/// A thin polished-gold outline for pill and circle shapes.
///
/// [emphasis] goes from 0 (resting) to 1 (focused).
class GoldOutlinePainter extends CustomPainter {
  const GoldOutlinePainter({
    required this.strokeWidth,
    this.emphasis = 0,
    this.error = 0,
  });

  final double strokeWidth;
  final double emphasis;
  final double error;

  static const List<Color> _rest = <Color>[
    LuxeColors.gold,
    Color(0xFFCC935B),
    LuxeColors.goldLight,
    Color(0xFFCB8A4D),
    LuxeColors.gold,
  ];

  static const List<Color> _focused = <Color>[
    LuxeColors.goldDeep,
    Color(0xFFD08A34),
    Color(0xFFFFD58A),
    Color(0xFFD08A34),
    LuxeColors.goldDeep,
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final double width = strokeWidth * (1 + .7 * emphasis);
    final Rect rect = (Offset.zero & size).deflate(width / 2);
    final RRect shape =
        RRect.fromRectAndRadius(rect, Radius.circular(rect.height / 2));

    // White inner highlight, as on the glassy fields of the design.
    canvas.drawRRect(
      shape.deflate(width * 1.1),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth * 1.2
        ..color = const Color(0xB3FFFFFF),
    );

    final List<Color> colors = List<Color>.generate(_rest.length, (int i) {
      final Color gold = Color.lerp(_rest[i], _focused[i], emphasis)!;
      return Color.lerp(gold, LuxeColors.error, error * .75)!;
    });

    canvas.drawRRect(
      shape,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = width
        ..shader = LinearGradient(
          colors: colors,
          stops: const <double>[0, .25, .5, .75, 1],
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(GoldOutlinePainter old) =>
      old.strokeWidth != strokeWidth ||
      old.emphasis != emphasis ||
      old.error != error;
}

/// Paints the traced "Welcome Back" lettering.
class WelcomeScriptPainter extends CustomPainter {
  const WelcomeScriptPainter();

  static final Path _path = _buildPath();

  static Path _buildPath() {
    final Path path = Path()..fillType = PathFillType.evenOdd;
    final RegExp token = RegExp(r'[MLCZ]|-?\d+(?:\.\d+)?');

    for (final String contour in kWelcomeScriptContours) {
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

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(
      size.width / kWelcomeScriptWidth,
      size.height / kWelcomeScriptHeight,
    );
    canvas.drawPath(
      _path,
      Paint()
        ..isAntiAlias = true
        ..shader = ui.Gradient.linear(
          Offset.zero,
          const Offset(0, kWelcomeScriptHeight),
          const <Color>[Color(0xFF6A3216), LuxeColors.script],
        ),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(WelcomeScriptPainter old) => false;
}

/// The small outlined heart used next to the texts.
class LuxeHeart extends StatelessWidget {
  const LuxeHeart({
    super.key,
    required this.size,
    this.color = LuxeColors.ink,
  });

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
        child: CustomPaint(
          size: Size.square(size),
          painter: _HeartPainter(color),
        ),
      );
}

class _HeartPainter extends CustomPainter {
  const _HeartPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    final Path path = Path()
      ..moveTo(w * .5, h * .94)
      ..cubicTo(w * .20, h * .70, w * .04, h * .52, w * .04, h * .32)
      ..cubicTo(w * .04, h * .15, w * .16, h * .06, w * .28, h * .06)
      ..cubicTo(w * .38, h * .06, w * .46, h * .12, w * .5, h * .22)
      ..cubicTo(w * .54, h * .12, w * .62, h * .06, w * .72, h * .06)
      ..cubicTo(w * .84, h * .06, w * .96, h * .15, w * .96, h * .32)
      ..cubicTo(w * .96, h * .52, w * .80, h * .70, w * .5, h * .94)
      ..close();
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * .085
        ..strokeJoin = StrokeJoin.round
        ..color = color,
    );
  }

  @override
  bool shouldRepaint(_HeartPainter old) => old.color != color;
}

/// Filled envelope icon.
class EnvelopePainter extends CustomPainter {
  const EnvelopePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    final Rect body = Rect.fromLTRB(0, h * .14, w, h * .86);

    canvas.drawRRect(
      RRect.fromRectAndRadius(body, Radius.circular(w * .09)),
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[Color(0xFF7C3D0E), Color(0xFF5A2A0C)],
        ).createShader(body),
    );

    final Paint fold = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * .022
      ..color = LuxeColors.goldBright;
    canvas.drawLine(Offset(w * .09, h * .78), Offset(w * .37, h * .53), fold);
    canvas.drawLine(Offset(w * .91, h * .78), Offset(w * .63, h * .53), fold);

    canvas.drawPath(
      Path()
        ..moveTo(w * .09, h * .26)
        ..lineTo(w * .43, h * .56)
        ..quadraticBezierTo(w * .5, h * .62, w * .57, h * .56)
        ..lineTo(w * .91, h * .26),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * .06
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = LuxeColors.fieldTop,
    );
  }

  @override
  bool shouldRepaint(EnvelopePainter old) => false;
}

/// Filled padlock icon.
class PadlockPainter extends CustomPainter {
  const PadlockPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;

    canvas.drawPath(
      Path()
        ..moveTo(w * .28, h * .44)
        ..lineTo(w * .28, h * .29)
        ..arcToPoint(
          Offset(w * .72, h * .29),
          radius: Radius.circular(w * .22),
        )
        ..lineTo(w * .72, h * .44),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * .085
        ..color = LuxeColors.icon,
    );

    final Rect body = Rect.fromLTRB(w * .12, h * .38, w * .88, h * .97);
    canvas.drawRRect(
      RRect.fromRectAndRadius(body, Radius.circular(w * .09)),
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[Color(0xFF7C3D0E), Color(0xFF5A2A0C)],
        ).createShader(body),
    );

    final Paint keyhole = Paint()..color = LuxeColors.fieldTop;
    canvas.drawCircle(Offset(w * .5, h * .62), w * .085, keyhole);
    canvas.drawRRect(
      RRect.fromLTRBR(
        w * .46,
        h * .63,
        w * .54,
        h * .82,
        Radius.circular(w * .03),
      ),
      keyhole,
    );
  }

  @override
  bool shouldRepaint(PadlockPainter old) => false;
}

/// Eye icon whose slash is drawn progressively ([slash] from 0 to 1).
class EyePainter extends CustomPainter {
  const EyePainter({required this.slash});

  final double slash;

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    final Paint stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * .08
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = LuxeColors.icon;

    canvas.drawPath(
      Path()
        ..moveTo(w * .05, h * .5)
        ..quadraticBezierTo(w * .24, h * .2, w * .5, h * .2)
        ..quadraticBezierTo(w * .76, h * .2, w * .95, h * .5)
        ..quadraticBezierTo(w * .76, h * .8, w * .5, h * .8)
        ..quadraticBezierTo(w * .24, h * .8, w * .05, h * .5)
        ..close(),
      stroke,
    );
    canvas.drawCircle(Offset(w * .5, h * .5), w * .145, stroke);

    if (slash > 0) {
      final Offset start = Offset(w * .13, h * .12);
      final Offset end = Offset.lerp(start, Offset(w * .87, h * .88), slash)!;
      // A pale line next to the slash keeps it readable over the eye.
      canvas.drawLine(
        start.translate(w * .05, -w * .05),
        end.translate(w * .05, -w * .05),
        Paint()
          ..strokeWidth = w * .06
          ..strokeCap = StrokeCap.round
          ..color = LuxeColors.fieldTop,
      );
      canvas.drawLine(start, end, stroke);
    }
  }

  @override
  bool shouldRepaint(EyePainter old) => old.slash != slash;
}
