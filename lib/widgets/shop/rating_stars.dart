import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../login/luxe_theme.dart';

/// Five stars that fill up to the rating, followed by the number.
class RatingStars extends StatelessWidget {
  const RatingStars({
    super.key,
    required this.rating,
    required this.size,
    required this.reveal,
  });

  final double rating;
  final double size;
  final Animation<double> reveal;

  @override
  Widget build(BuildContext context) => Semantics(
        label: 'Rated $rating of 5',
        child: ExcludeSemantics(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              CustomPaint(
                size: Size(size * 5.3, size),
                painter: _StarsPainter(rating, reveal),
              ),
              SizedBox(width: size * .36),
              Text('($rating)', style: LuxeText.body(size * .87)),
            ],
          ),
        ),
      );
}

/// Five stars filled with gold up to the rating.
class _StarsPainter extends CustomPainter {
  _StarsPainter(this.rating, this.reveal) : super(repaint: reveal);

  final double rating;
  final Animation<double> reveal;

  @override
  void paint(Canvas canvas, Size size) {
    final double step = size.width / 5;
    final double r = math.min(step, size.height) / 2;
    final Path stars = Path();
    for (int i = 0; i < 5; i++) {
      final Offset c = Offset(step * (i + .5), size.height / 2);
      for (int k = 0; k < 10; k++) {
        final double angle = -math.pi / 2 + k * math.pi / 5;
        final double reach = k.isEven ? r : r * .46;
        final Offset p =
            c + Offset(math.cos(angle), math.sin(angle)) * reach;
        k == 0 ? stars.moveTo(p.dx, p.dy) : stars.lineTo(p.dx, p.dy);
      }
      stars.close();
    }
    canvas
      ..drawPath(stars, Paint()..color = const Color(0x40C58B46))
      ..save()
      ..clipRect(
        Rect.fromLTWH(
          0,
          0,
          size.width * (rating / 5).clamp(0, 1) * reveal.value,
          size.height,
        ),
      )
      ..drawPath(
        stars,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: <Color>[Color(0xFFFFCF70), Color(0xFFD98A1F)],
          ).createShader(Offset.zero & size),
      )
      ..restore();
  }

  @override
  bool shouldRepaint(_StarsPainter old) =>
      old.rating != rating || old.reveal != reveal;
}
