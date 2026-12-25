import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../login/luxe_theme.dart';

/// A sheet of chocolate silk that covers the screen, moves softly and is
/// finally pulled away towards the top right corner.
///
/// The cloth is a grid of points. Each frame gives every point a height; the
/// slope between neighbours decides how much light it sends back.
class SilkClothPainter extends CustomPainter {
  SilkClothPainter({
    required this.breath,
    required this.light,
    required this.pull,
  }) : super(repaint: Listenable.merge(<Listenable>[breath, light, pull]));

  /// Endless movement of the folds, in seconds.
  final Animation<double> breath;

  /// The light, from the left (0) to the right (1).
  final Animation<double> light;

  /// 0 while the cloth covers the screen, 1 once it is gone.
  final Animation<double> pull;

  static const int _columns = 40;
  static const int _rows = 72;
  static const int _points = (_columns + 1) * (_rows + 1);

  static final Uint16List _triangles = _buildTriangles();
  static final List<int> _shades = _buildShades();

  final Float32List _height = Float32List(_points);
  final Float32List _place = Float32List(_points * 2);
  final Int32List _color = Int32List(_points);

  static Uint16List _buildTriangles() {
    final Uint16List list = Uint16List(_columns * _rows * 6);
    int k = 0;
    for (int r = 0; r < _rows; r++) {
      for (int c = 0; c < _columns; c++) {
        final int a = r * (_columns + 1) + c;
        final int b = a + _columns + 1;
        for (final int i in <int>[a, a + 1, b, a + 1, b + 1, b]) {
          list[k++] = i;
        }
      }
    }
    return list;
  }

  /// From the bottom of a fold to its brightest edge.
  static List<int> _buildShades() {
    const List<Color> colors = <Color>[
      Color(0xFF240C04),
      Color(0xFF4A1F0C),
      LuxeColors.buttonMid,
      LuxeColors.buttonLight,
      Color(0xFFC98F56),
      Color(0xFFF6D3A2),
    ];
    const List<double> stops = <double>[0, .2, .42, .64, .84, 1];
    return List<int>.generate(256, (int i) {
      final double t = i / 255;
      int k = 1;
      while (t > stops[k]) {
        k++;
      }
      final Color color = Color.lerp(
        colors[k - 1],
        colors[k],
        (t - stops[k - 1]) / (stops[k] - stops[k - 1]),
      )!;
      // ignore: deprecated_member_use
      return color.value;
    });
  }

  @override
  void paint(Canvas canvas, Size size) {
    final double p = pull.value;
    if (p >= 1 || size.isEmpty) return;
    _shape(size, p);
    _shade(size);

    final ui.Path hem = _hem();
    canvas.drawPath(
      hem.shift(const Offset(-5, 9)),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 16
        ..color = const Color(0x593A140A)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 11),
    );
    final ui.Vertices cloth = ui.Vertices.raw(
      ui.VertexMode.triangles,
      _place,
      colors: _color,
      indices: _triangles,
    );
    canvas.drawVertices(cloth, BlendMode.dst, Paint());
    cloth.dispose();
    if (p > 0) {
      canvas.drawPath(
        hem,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.2
          ..strokeJoin = StrokeJoin.round
          ..shader = const LinearGradient(
            colors: <Color>[
              LuxeColors.goldDeep,
              LuxeColors.goldLight,
              LuxeColors.gold,
              LuxeColors.goldLight,
              LuxeColors.goldDeep,
            ],
          ).createShader(Offset.zero & size),
      );
    }
  }

  /// Heights of the folds and places of the points.
  void _shape(Size size, double p) {
    final double t = breath.value;
    final double w = size.width;
    final double h = size.height;
    final double tall = h / w;
    // The hand that pulls is outside the screen, above the right corner.
    final Offset hand = Offset(w * 1.12, -h * .14);
    final double reach =
        math.sqrt(math.pow(w * 1.2, 2) + math.pow(h * 1.2, 2));
    final double tension = math.sin(math.pi * math.min(1, p * 1.5));

    int i = 0;
    for (int r = 0; r <= _rows; r++) {
      final double v = r / _rows;
      final double y = v * tall;
      for (int c = 0; c <= _columns; c++, i++) {
        final double u = c / _columns;
        final double a =
            math.sin(5.2 * u + 2.3 * y + 1.1 * math.sin(1.7 * y + .5 * t) +
                .35 * t);
        final double b =
            math.sin(9.5 * u - 1.4 * y + 1.6 * math.sin(1.1 * u + .8 * y) -
                .25 * t);
        final double d =
            math.sin(17 * u + 5 * y + 2 * math.sin(2.1 * y + .3 * t));
        // Tight around the emblem, so that its relief can be read.
        final double calm = 1 -
            .8 *
                (1 - tension) *
                math.exp(
                  -(u - .5) * (u - .5) / .085 - (v - .37) * (v - .37) / .03,
                );
        double height = (a + .42 * b + .13 * d) * calm;

        final double x0 = (u * 1.12 - .06) * w;
        final double y0 = (v * 1.12 - .06) * h;
        final double dx = x0 - hand.dx;
        final double dy = y0 - hand.dy;
        final double far =
            math.min(1, math.sqrt(dx * dx + dy * dy) / reach);
        if (p > 0) {
          // Pleats that run towards the hand.
          height += tension * 1.3 * math.sin(math.atan2(dy, dx) * 30) * far;
        }
        _height[i] = height;

        final double q = (p * 1.6 - far * .6).clamp(0, 1).toDouble();
        final double e = q * q * (3 - 2 * q);
        final double fall = math.sin(math.pi * e) * far;
        // The folds also push the cloth sideways, so its edges are never
        // straight.
        final double sway = height * fall * w * .045 / (far * reach + 1);
        _place[i * 2] = hand.dx + dx * (1 - .97 * e) - fall * w * .06 - dy * sway;
        _place[i * 2 + 1] = hand.dy +
            dy * (1 - .97 * e) +
            fall * h * .1 +
            dx * sway +
            height * fall * 9;
      }
    }
  }

  void _shade(Size size) {
    const int wide = _columns + 1;
    final double tall = size.height / size.width;
    final double at = light.value;
    // Direction of the light, already normalized.
    double lx = -.95 + 1.9 * at;
    double ly = -.55;
    double lz = .8;
    final double length = math.sqrt(lx * lx + ly * ly + lz * lz);
    lx /= length;
    ly /= length;
    lz /= length;

    int i = 0;
    for (int r = 0; r <= _rows; r++) {
      final double v = r / _rows;
      for (int c = 0; c <= _columns; c++, i++) {
        final double u = c / _columns;
        final double left = _height[c == 0 ? i : i - 1];
        final double right = _height[c == _columns ? i : i + 1];
        final double up = _height[r == 0 ? i : i - wide];
        final double down = _height[r == _rows ? i : i + wide];
        final double nx = (left - right) * 4.4;
        final double ny = (up - down) * 4.4 * (_rows / _columns) / tall;
        final double n = 1 / math.sqrt(nx * nx + ny * ny + 1);
        final double facing =
            math.max(0, (nx * lx + ny * ly + lz) * n);
        final double shine = math.pow(facing, 15).toDouble();
        final double near = u - (at * 1.3 - .15);
        final double lamp = .74 +
            .42 * math.exp(-near * near / .14 - (v - .38) * (v - .38) / .35);
        // Less shine over the emblem, and no burnt spots.
        final double cover = math.exp(
          -(u - .5) * (u - .5) / .11 - (v - .35) * (v - .35) / .035,
        );
        double shade =
            (.07 + .4 * facing + .58 * shine * (1 - .6 * cover)) * lamp;
        if (shade > .62) shade = .62 + (shade - .62) * .5;
        _color[i] = _shades[(shade.clamp(0, 1) * 255).round()];
      }
    }
  }

  /// The left and bottom edges, which cross the screen last.
  ui.Path _hem() {
    final ui.Path path = ui.Path();
    void add(int i) {
      final double x = _place[i * 2];
      final double y = _place[i * 2 + 1];
      i == 0 ? path.moveTo(x, y) : path.lineTo(x, y);
    }

    for (int r = 0; r <= _rows; r++) {
      add(r * (_columns + 1));
    }
    for (int c = 1; c <= _columns; c++) {
      add(_rows * (_columns + 1) + c);
    }
    return path;
  }

  @override
  bool shouldRepaint(SilkClothPainter old) =>
      old.breath != breath || old.light != light || old.pull != pull;
}

/// The emblem pressed into the silk. The picture holds the slopes of its
/// relief, so the light can come from any side.
class EmblemRelief extends StatelessWidget {
  const EmblemRelief({super.key, required this.light, required this.strength});

  static const String asset = 'images/splash/relief.png';

  final Animation<double> light;

  /// 0 flat, 1 fully raised.
  final Animation<double> strength;

  /// Keeps the slopes that face the light, or with [shadow] the others, and
  /// paints them with [color].
  static ColorFilter _lit(
    double lx,
    double ly,
    double gain,
    Color color, {
    bool shadow = false,
  }) {
    final double k = shadow ? -gain : gain;
    // ignore: deprecated_member_use
    final int value = color.value;
    return ColorFilter.matrix(<double>[
      0, 0, 0, 0, (value >> 16 & 0xFF).toDouble(), //
      0, 0, 0, 0, (value >> 8 & 0xFF).toDouble(), //
      0, 0, 0, 0, (value & 0xFF).toDouble(), //
      k * lx, k * ly, 0, 0, -127.5 * k * (lx + ly), //
    ]);
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: Listenable.merge(<Listenable>[light, strength]),
        child: Image.asset(
          asset,
          fit: BoxFit.fill,
          filterQuality: FilterQuality.medium,
          gaplessPlayback: true,
          excludeFromSemantics: true,
        ),
        builder: (BuildContext context, Widget? child) {
          final double power = strength.value;
          if (power <= 0) return const SizedBox.shrink();
          final double lx = -.85 + 1.7 * light.value;
          return Stack(
            fit: StackFit.expand,
            children: <Widget>[
              ColorFiltered(
                colorFilter: _lit(
                  lx,
                  -.7,
                  1.5 * power,
                  const Color(0xFF1C0803),
                  shadow: true,
                ),
                child: child,
              ),
              ColorFiltered(
                colorFilter: _lit(
                  lx,
                  -.7,
                  1.6 * power,
                  const Color(0xFFF7D3A0),
                ),
                child: child,
              ),
            ],
          );
        },
      );
}
