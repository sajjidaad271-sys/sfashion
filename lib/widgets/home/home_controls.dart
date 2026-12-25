import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../login/luxe_motion.dart';
import '../login/luxe_painters.dart';
import '../login/luxe_theme.dart';
import 'home_motion.dart';

/// Brown and gold button. The shine crosses it on hover and on press.
class GoldButton extends StatefulWidget {
  const GoldButton({
    super.key,
    required this.onTap,
    required this.semanticLabel,
    required this.height,
    this.label,
    this.icon,
    this.leading,
    this.arrow,
    this.width,
  });

  final VoidCallback onTap;
  final String semanticLabel;
  final double height;

  /// Icon before the text; it takes the place of the arrow.
  final IconData? leading;

  /// Shows the arrow together with [leading], or hides it.
  final bool? arrow;

  /// Text followed by an arrow. Leave it null for an icon button.
  final String? label;
  final IconData? icon;
  final double? width;

  @override
  State<GoldButton> createState() => _GoldButtonState();
}

class _GoldButtonState extends State<GoldButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _shine = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 850),
  );
  late final Animation<Offset> _sweep = _shine.drive(
    Tween<Offset>(begin: const Offset(-1.1, 0), end: const Offset(1.1, 0))
        .chain(CurveTween(curve: Curves.easeInOut)),
  );
  bool _hovered = false;

  @override
  void dispose() {
    _shine.dispose();
    super.dispose();
  }

  void _setHover(bool value) {
    setState(() => _hovered = value);
    if (value) _shine.forward(from: 0);
  }

  void _tap() {
    _shine.forward(from: 0);
    widget.onTap();
  }

  @override
  Widget build(BuildContext context) {
    final double h = widget.height;
    final String? label = widget.label;

    return MouseRegion(
      onEnter: (_) => _setHover(true),
      onExit: (_) => _setHover(false),
      child: LuxePressable(
        onTap: _tap,
        shape: const StadiumBorder(),
        semanticLabel: widget.semanticLabel,
        pressedScale: .92,
        splashColor: const Color(0x66FFD58A),
        builder: (BuildContext context, Widget ink) => AnimatedContainer(
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOutCubic,
          width: widget.width,
          height: h,
          padding: const EdgeInsets.all(1.6),
          decoration: ShapeDecoration(
            shape: const StadiumBorder(),
            gradient: const LinearGradient(
              colors: <Color>[
                Color(0xFFA8621C),
                LuxeColors.goldLight,
                LuxeColors.gold,
                LuxeColors.goldLight,
                Color(0xFFA8621C),
              ],
            ),
            shadows: <BoxShadow>[
              BoxShadow(
                color: _hovered
                    ? const Color(0x80C58B46)
                    : const Color(0x4D925A30),
                blurRadius: _hovered ? 18 : 8,
                offset: Offset(0, _hovered ? 6 : 3),
              ),
            ],
          ),
          child: ClipPath(
            clipper: const ShapeBorderClipper(shape: StadiumBorder()),
            child: Stack(
              alignment: Alignment.center,
              children: <Widget>[
                const Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: <Color>[
                          LuxeColors.buttonLight,
                          LuxeColors.buttonMid,
                          LuxeColors.buttonLow,
                        ],
                        stops: <double>[0, .55, 1],
                      ),
                    ),
                  ),
                ),
                Positioned.fill(
                  child: SlideTransition(
                    position: _sweep,
                    child: const DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment(-1, -.5),
                          end: Alignment(1, .5),
                          colors: <Color>[
                            Color(0x00FFE3B0),
                            Color(0x99FFF3D6),
                            Color(0x00FFE3B0),
                          ],
                          stops: <double>[.32, .5, .68],
                        ),
                      ),
                    ),
                  ),
                ),
                Positioned.fill(child: ink),
                IgnorePointer(
                  child: ExcludeSemantics(
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: label == null ? h * .1 : h * .42,
                      ),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: label == null
                            ? Icon(
                                widget.icon,
                                size: h * .52,
                                color: LuxeColors.goldWhite,
                              )
                            : Row(
                                mainAxisSize: MainAxisSize.min,
                                children: <Widget>[
                                  if (widget.leading != null) ...<Widget>[
                                    AnimatedScale(
                                      scale: _hovered ? 1.18 : 1,
                                      duration:
                                          const Duration(milliseconds: 260),
                                      curve: Curves.easeOutBack,
                                      child: Icon(
                                        widget.leading,
                                        size: h * .52,
                                        color: LuxeColors.goldWhite,
                                      ),
                                    ),
                                    SizedBox(width: h * .2),
                                  ],
                                  Text(
                                    label,
                                    style: LuxeText.body(
                                      h * .38,
                                      color: LuxeColors.goldWhite,
                                    ),
                                  ),
                                  if (widget.arrow ??
                                      widget.leading == null) ...<Widget>[
                                    SizedBox(width: h * .18),
                                    AnimatedSlide(
                                      offset: Offset(_hovered ? .28 : 0, 0),
                                      duration:
                                          const Duration(milliseconds: 260),
                                      curve: Curves.easeOutBack,
                                      child: Icon(
                                        Icons.arrow_forward_rounded,
                                        size: h * .44,
                                        color: LuxeColors.goldWhite,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Cream circle or pill with a gold outline that lights up on hover.
class CreamButton extends StatefulWidget {
  const CreamButton({
    super.key,
    required this.onTap,
    required this.semanticLabel,
    required this.height,
    required this.child,
    this.width,
  });

  final VoidCallback onTap;
  final String semanticLabel;
  final double height;
  final double? width;
  final Widget child;

  @override
  State<CreamButton> createState() => _CreamButtonState();
}

class _CreamButtonState extends State<CreamButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) => MouseRegion(
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: LuxePressable(
          onTap: widget.onTap,
          shape: const StadiumBorder(),
          semanticLabel: widget.semanticLabel,
          pressedScale: .9,
          builder: (BuildContext context, Widget ink) =>
              TweenAnimationBuilder<double>(
            tween: Tween<double>(end: _hovered ? 1 : 0),
            duration: const Duration(milliseconds: 260),
            curve: Curves.easeOutCubic,
            child: Stack(
              alignment: Alignment.center,
              children: <Widget>[
                IgnorePointer(child: ExcludeSemantics(child: widget.child)),
                Positioned.fill(child: ink),
              ],
            ),
            builder: (BuildContext context, double hover, Widget? child) =>
                Container(
              width: widget.width,
              height: widget.height,
              decoration: ShapeDecoration(
                shape: const StadiumBorder(),
                gradient: const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: <Color>[Color(0xFFFFF6EE), LuxeColors.fieldBottom],
                ),
                shadows: <BoxShadow>[
                  BoxShadow(
                    color: Color.lerp(
                      const Color(0x33925A30),
                      const Color(0x8CC58B46),
                      hover,
                    )!,
                    blurRadius: 8 + 8 * hover,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: CustomPaint(
                foregroundPainter:
                    GoldOutlinePainter(strokeWidth: 1.2, emphasis: hover),
                child: child,
              ),
            ),
          ),
        ),
      );
}

/// Heart that beats and throws small gold hearts when it is switched on.
class FavoriteButton extends StatefulWidget {
  const FavoriteButton({
    super.key,
    required this.active,
    required this.onTap,
    required this.size,
    required this.productName,
  });

  final bool active;
  final VoidCallback onTap;
  final double size;
  final String productName;

  @override
  State<FavoriteButton> createState() => _FavoriteButtonState();
}

class _FavoriteButtonState extends State<FavoriteButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _burst = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 720),
  );
  late final Animation<double> _beat = _burst.drive(
    TweenSequence<double>(<TweenSequenceItem<double>>[
      TweenSequenceItem<double>(
        tween: Tween<double>(begin: 1, end: .7),
        weight: 18,
      ),
      TweenSequenceItem<double>(
        tween: Tween<double>(begin: .7, end: 1.28),
        weight: 30,
      ),
      TweenSequenceItem<double>(
        tween: Tween<double>(begin: 1.28, end: 1),
        weight: 52,
      ),
    ]),
  );

  @override
  void didUpdateWidget(FavoriteButton old) {
    super.didUpdateWidget(old);
    if (widget.active && !old.active) _burst.forward(from: 0);
  }

  @override
  void dispose() {
    _burst.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        toggled: widget.active,
        label: 'Favorite ${widget.productName}',
        child: Material(
          type: MaterialType.transparency,
          child: InkResponse(
            onTap: widget.onTap,
            radius: widget.size * .9,
            splashColor: const Color(0x40C58B46),
            highlightColor: const Color(0x1AC58B46),
            child: Padding(
              padding: EdgeInsets.all(widget.size * .7),
              child: CustomPaint(
                painter: _BurstPainter(_burst),
                child: ScaleTransition(
                  scale: _beat,
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 220),
                    child: Icon(
                      widget.active
                          ? Icons.favorite_rounded
                          : Icons.favorite_border_rounded,
                      key: ValueKey<bool>(widget.active),
                      size: widget.size,
                      color: widget.active
                          ? LuxeColors.buttonLight
                          : LuxeColors.icon,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
}

class _BurstPainter extends CustomPainter {
  _BurstPainter(this.progress) : super(repaint: progress);

  final Animation<double> progress;

  @override
  void paint(Canvas canvas, Size size) {
    final double t = ((progress.value - .2) / .8).clamp(0, 1).toDouble();
    if (t <= 0 || t >= 1) return;
    final Offset centre = size.center(Offset.zero);
    final double spread = Curves.easeOutCubic.transform(t);
    for (int i = 0; i < 9; i++) {
      final double angle = i * math.pi * 2 / 9 - math.pi / 2;
      paintSpark(
        canvas,
        centre +
            Offset(math.cos(angle), math.sin(angle)) *
                size.width *
                (.4 + .75 * spread),
        size.width * (i.isEven ? .2 : .13),
        1 - t,
      );
    }
  }

  @override
  bool shouldRepaint(_BurstPainter old) => old.progress != progress;
}

/// Number on the cart. It pops every time it changes.
class CountBadge extends StatelessWidget {
  const CountBadge({super.key, required this.count, required this.size});

  final int count;
  final double size;

  @override
  Widget build(BuildContext context) => AnimatedSwitcher(
        duration: const Duration(milliseconds: 420),
        switchInCurve: Curves.easeOutBack,
        switchOutCurve: Curves.easeInOut,
        transitionBuilder: (Widget child, Animation<double> animation) =>
            ScaleTransition(scale: animation, child: child),
        child: count <= 0
            ? const SizedBox.shrink()
            : Container(
                key: ValueKey<int>(count),
                height: size,
                constraints: BoxConstraints(minWidth: size),
                padding: EdgeInsets.symmetric(horizontal: size * .24),
                alignment: Alignment.center,
                decoration: const ShapeDecoration(
                  color: LuxeColors.buttonMid,
                  shape: StadiumBorder(
                    side: BorderSide(color: LuxeColors.goldBright),
                  ),
                ),
                child: FittedBox(
                  child: Text(
                    count > 99 ? '99+' : '$count',
                    style: LuxeText.body(
                      size * .6,
                      color: LuxeColors.goldWhite,
                      weight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
      );
}

/// Title of a section with an optional "View All" button.
class SectionTitle extends StatelessWidget {
  const SectionTitle({super.key, required this.title, this.onViewAll});

  final String title;
  final VoidCallback? onViewAll;

  @override
  Widget build(BuildContext context) {
    final HomeScale s = HomeScale.of(context);
    return ScrollReveal(
      from: const Offset(-26, 0),
      builder: (BuildContext context, Animation<double> reveal) => SizedBox(
        height: s(34),
        child: Row(
          children: <Widget>[
            RotationTransition(
              turns: reveal.drive(Tween<double>(begin: -.5, end: 0)),
              child: CustomPaint(
                size: Size.square(s(15)),
                painter: const _StarPainter(),
              ),
            ),
            SizedBox(width: s(8)),
            Expanded(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Semantics(
                  header: true,
                  child: Text(title, style: LuxeText.body(s(16.5))),
                ),
              ),
            ),
            if (onViewAll != null)
              CreamButton(
                onTap: onViewAll!,
                semanticLabel: 'View all, $title',
                height: s(27),
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: s(10)),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text('View All', style: LuxeText.body(s(11))),
                      SizedBox(width: s(5)),
                      Icon(
                        Icons.arrow_forward_rounded,
                        size: s(13),
                        color: LuxeColors.icon,
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _StarPainter extends CustomPainter {
  const _StarPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double c = w / 2;
    canvas.drawPath(
      Path()
        ..moveTo(c, 0)
        ..quadraticBezierTo(c + w * .1, c - w * .1, w, c)
        ..quadraticBezierTo(c + w * .1, c + w * .1, c, w)
        ..quadraticBezierTo(c - w * .1, c + w * .1, 0, c)
        ..quadraticBezierTo(c - w * .1, c - w * .1, c, 0)
        ..close(),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * .09
        ..strokeJoin = StrokeJoin.round
        ..color = LuxeColors.goldDeep,
    );
  }

  @override
  bool shouldRepaint(_StarPainter old) => false;
}
