import 'package:flutter/material.dart';

Paint _iconFill(Size size) => Paint()
  ..shader = const LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: <Color>[Color(0xFF7C3D0E), Color(0xFF5A2A0C)],
  ).createShader(Offset.zero & size);

/// Filled person icon.
class PersonPainter extends CustomPainter {
  const PersonPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    final Paint fill = _iconFill(size);

    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * .5, h * .29),
        width: w * .42,
        height: h * .46,
      ),
      fill,
    );
    canvas.drawPath(
      Path()
        ..moveTo(w * .1, h * .87)
        ..cubicTo(w * .1, h * .66, w * .24, h * .58, w * .38, h * .58)
        ..lineTo(w * .62, h * .58)
        ..cubicTo(w * .76, h * .58, w * .9, h * .66, w * .9, h * .87)
        ..quadraticBezierTo(w * .9, h * .95, w * .82, h * .95)
        ..lineTo(w * .18, h * .95)
        ..quadraticBezierTo(w * .1, h * .95, w * .1, h * .87)
        ..close(),
      fill,
    );
  }

  @override
  bool shouldRepaint(PersonPainter old) => false;
}

/// Filled telephone handset icon.
class HandsetPainter extends CustomPainter {
  const HandsetPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    // The handset fills the box, like the other icons.
    canvas.scale(size.width / 24, size.height / 24);
    canvas.translate(12, 12);
    canvas.scale(1.14);
    canvas.translate(-12, -12);
    canvas.drawPath(
      Path()
        ..moveTo(6.62, 10.79)
        ..relativeCubicTo(1.44, 2.83, 3.76, 5.14, 6.59, 6.59)
        ..relativeLineTo(2.2, -2.2)
        ..relativeCubicTo(.27, -.27, .67, -.36, 1.02, -.24)
        ..relativeCubicTo(1.12, .37, 2.33, .57, 3.57, .57)
        ..relativeCubicTo(.55, 0, 1, .45, 1, 1)
        ..lineTo(21, 20)
        ..relativeCubicTo(0, .55, -.45, 1, -1, 1)
        ..relativeCubicTo(-9.39, 0, -17, -7.61, -17, -17)
        ..relativeCubicTo(0, -.55, .45, -1, 1, -1)
        ..relativeLineTo(3.5, 0)
        ..relativeCubicTo(.55, 0, 1, .45, 1, 1)
        ..relativeCubicTo(0, 1.25, .2, 2.45, .57, 3.57)
        ..relativeCubicTo(.11, .35, .03, .74, -.25, 1.02)
        ..close(),
      _iconFill(const Size.square(24)),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(HandsetPainter old) => false;
}
