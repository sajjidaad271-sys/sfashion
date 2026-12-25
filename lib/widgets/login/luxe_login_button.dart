import 'package:flutter/material.dart';

import 'luxe_motion.dart';
import 'luxe_theme.dart';

/// The main button: brown gradient, double gold rim, a travelling shine,
/// press scale, ripple and a loading state.
class LuxeLoginButton extends StatefulWidget {
  const LuxeLoginButton({
    super.key,
    required this.metrics,
    required this.loading,
    required this.onPressed,
    this.label = 'Login',
    this.loadingLabel = 'Signing in',
  });

  final LuxeMetrics metrics;
  final bool loading;
  final VoidCallback onPressed;
  final String label;

  /// Read by screen readers while the indicator is visible.
  final String loadingLabel;

  @override
  State<LuxeLoginButton> createState() => _LuxeLoginButtonState();
}

class _LuxeLoginButtonState extends State<LuxeLoginButton>
    with SingleTickerProviderStateMixin {
  // One sweep, then a long rest, so the button stays calm.
  late final AnimationController _shine = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 5200),
  );
  late final Animation<double> _sweep = _shine.drive(
    CurveTween(curve: const Interval(.62, .92, curve: Curves.easeInOut)),
  );

  bool _hovered = false;

  void _setHover(bool value) => setState(() => _hovered = value);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _shine
        ..stop()
        ..value = 0;
    } else if (!_shine.isAnimating) {
      _shine.repeat();
    }
  }

  @override
  void dispose() {
    _shine.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final LuxeMetrics m = widget.metrics;
    final double height = m.atLeast(99, 48);
    final double rim = m.atLeast(5.5, 2.4);

    return MouseRegion(
      onEnter: (_) => _setHover(true),
      onExit: (_) => _setHover(false),
      child: LuxePressable(
        semanticLabel: widget.loading ? widget.loadingLabel : widget.label,
        onTap: widget.loading ? null : widget.onPressed,
        shape: const StadiumBorder(),
        pressedScale: .965,
        splashColor: const Color(0x66FFD58A),
        builder: (BuildContext context, Widget ink) => AnimatedContainer(
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeOutCubic,
          width: m(515),
          height: height,
          padding: EdgeInsets.all(rim),
          decoration: ShapeDecoration(
            shape: const StadiumBorder(),
            gradient: const LinearGradient(
              colors: <Color>[
                Color(0xFFA8621C),
                LuxeColors.goldBright,
                Color(0xFFD2933F),
                LuxeColors.goldWhite,
                Color(0xFFD2933F),
                LuxeColors.goldBright,
                Color(0xFFA8621C),
              ],
              stops: <double>[0, .1, .34, .5, .66, .9, 1],
            ),
            shadows: <BoxShadow>[
              BoxShadow(
                color: const Color(0x66A8692F),
                blurRadius: m(24),
                offset: Offset(0, m(12)),
              ),
              BoxShadow(
                color: _hovered
                    ? const Color(0xB3E4AB64)
                    : const Color(0x4DE4AB64),
                blurRadius: m(_hovered ? 34 : 14),
              ),
            ],
          ),
          child: DecoratedBox(
            // Dark seam between the two gold lines and the brown surface.
            decoration: const ShapeDecoration(
              color: Color(0xFF6E3A12),
              shape: StadiumBorder(),
            ),
            child: Padding(
              padding: EdgeInsets.all(rim * .3),
              child: ClipPath(
                clipper: const ShapeBorderClipper(shape: StadiumBorder()),
                child: Stack(
                  fit: StackFit.expand,
                  children: <Widget>[
                    const _ButtonSurface(),
                    RepaintBoundary(child: _ButtonShine(sweep: _sweep)),
                    ink,
                    IgnorePointer(
                      child: ExcludeSemantics(
                        child: _ButtonLabel(
                          metrics: m,
                          loading: widget.loading,
                          label: widget.label,
                          hovered: _hovered,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ButtonSurface extends StatelessWidget {
  const _ButtonSurface();

  @override
  Widget build(BuildContext context) {
    return const DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[
            LuxeColors.buttonLight,
            Color(0xFF74390F),
            LuxeColors.buttonMid,
            LuxeColors.buttonLow,
          ],
          stops: <double>[0, .22, .6, 1],
        ),
      ),
      child: DecoratedBox(
        // Lighter, warmer ends, as in the design.
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: <Color>[
              Color(0x40B87342),
              Color(0x00B87342),
              Color(0x00B87342),
              Color(0x66B87342),
            ],
            stops: <double>[0, .18, .74, 1],
          ),
        ),
      ),
    );
  }
}

class _ButtonShine extends StatelessWidget {
  const _ButtonShine({required this.sweep});

  final Animation<double> sweep;

  @override
  Widget build(BuildContext context) {
    return SlideTransition(
      position: sweep.drive(
        Tween<Offset>(begin: const Offset(-1.1, 0), end: const Offset(1.1, 0)),
      ),
      child: const DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment(-1, -.4),
            end: Alignment(1, .4),
            colors: <Color>[
              Color(0x00FFE3B0),
              Color(0x4DFFD58A),
              Color(0xA6FFF3D6),
              Color(0x4DFFD58A),
              Color(0x00FFE3B0),
            ],
            stops: <double>[.36, .45, .5, .55, .64],
          ),
        ),
      ),
    );
  }
}

class _ButtonLabel extends StatelessWidget {
  const _ButtonLabel({
    required this.metrics,
    required this.loading,
    required this.label,
    required this.hovered,
  });

  final LuxeMetrics metrics;
  final bool loading;
  final String label;
  final bool hovered;

  @override
  Widget build(BuildContext context) {
    final double fontSize = metrics.atLeast(38, 17);

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 280),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInOut,
      transitionBuilder: (Widget child, Animation<double> animation) =>
          FadeTransition(
        opacity: animation,
        child: ScaleTransition(
          scale: animation.drive(Tween<double>(begin: .85, end: 1)),
          child: child,
        ),
      ),
      child: loading
          ? Center(
              key: const ValueKey<String>('loading'),
              child: SizedBox.square(
                dimension: fontSize * 1.15,
                child: const CircularProgressIndicator(
                  strokeWidth: 2.2,
                  color: LuxeColors.goldLight,
                  backgroundColor: Color(0x33FFE3B0),
                ),
              ),
            )
          : Center(
              key: const ValueKey<String>('label'),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    // Balances the arrow so the group sits as in the design.
                    SizedBox(width: fontSize * .4),
                    Text(
                      label,
                      style: LuxeText.body(fontSize, color: Colors.white),
                    ),
                    SizedBox(width: fontSize * .8),
                    AnimatedSlide(
                      offset: Offset(hovered ? .3 : 0, 0),
                      duration: const Duration(milliseconds: 280),
                      curve: Curves.easeOutBack,
                      child: CustomPaint(
                        size: Size(fontSize * .74, fontSize * .62),
                        painter: const _ArrowPainter(),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}

class _ArrowPainter extends CustomPainter {
  const _ArrowPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    canvas.drawPath(
      Path()
        ..moveTo(0, h * .5)
        ..lineTo(w, h * .5)
        ..moveTo(w * .54, 0)
        ..lineTo(w, h * .5)
        ..lineTo(w * .54, h),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = h * .115
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = Colors.white,
    );
  }

  @override
  bool shouldRepaint(_ArrowPainter old) => false;
}
