import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import '../login/luxe_theme.dart';

/// Sizes of the home page, relative to a 393 pt wide phone.
class HomeScale {
  const HomeScale._(this.unit, this.contentWidth);

  factory HomeScale.of(BuildContext context) {
    final double width = math.min(MediaQuery.sizeOf(context).width, 620);
    return HomeScale._((width / 393).clamp(.8, 1.4).toDouble(), width);
  }

  final double unit;
  final double contentWidth;

  double call(double value) => value * unit;
}

/// Script lettering used by the titles of the home page.
TextStyle homeScript(double size, {Color color = LuxeColors.script}) =>
    TextStyle(
      fontFamily: 'AlexBrush',
      fontSize: size,
      height: 1.1,
      color: color,
      decoration: TextDecoration.none,
    );

/// Shares the page scroll and the "entrance is over" signal.
class HomeMotion extends InheritedWidget {
  const HomeMotion({
    super.key,
    required this.scroll,
    required this.ready,
    required super.child,
  });

  final ScrollController scroll;
  final ValueNotifier<bool> ready;

  static HomeMotion of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<HomeMotion>()!;

  @override
  bool updateShouldNotify(HomeMotion old) =>
      old.scroll != scroll || old.ready != ready;
}

/// Lets a mouse drag the carousels, for web and desktop.
class DragWithMouse extends StatelessWidget {
  const DragWithMouse({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => ScrollConfiguration(
        behavior: ScrollConfiguration.of(context).copyWith(
          scrollbars: false,
          dragDevices: PointerDeviceKind.values.toSet(),
        ),
        child: child,
      );
}

/// Reveals its child the first time it scrolls into view.
///
/// The same animation is handed to [builder], so that a card can stitch its
/// gold border while it appears.
class ScrollReveal extends StatefulWidget {
  const ScrollReveal({
    super.key,
    required this.builder,
    this.delay = 0,
    this.from = const Offset(0, 34),
  });

  final Widget Function(BuildContext context, Animation<double> reveal) builder;

  /// Milliseconds, to stagger neighbours.
  final int delay;
  final Offset from;

  @override
  State<ScrollReveal> createState() => _ScrollRevealState();
}

class _ScrollRevealState extends State<ScrollReveal>
    with SingleTickerProviderStateMixin {
  static const int _length = 950;

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: Duration(milliseconds: _length + widget.delay),
  );
  late final Animation<double> _reveal = _controller.drive(
    CurveTween(
      curve: Interval(
        widget.delay / (_length + widget.delay),
        1,
        curve: Curves.easeOutCubic,
      ),
    ),
  );

  HomeMotion? _motion;
  bool _done = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_done) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      _done = true;
      _detach();
      _controller.value = 1;
      return;
    }
    _detach();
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
    final double top = box.localToGlobal(Offset.zero).dy;
    if (top < MediaQuery.sizeOf(context).height * .92) {
      _done = true;
      _detach();
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _detach();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FadeTransition(
        opacity: _reveal,
        child: AnimatedBuilder(
          animation: _reveal,
          child: widget.builder(context, _reveal),
          builder: (BuildContext context, Widget? child) =>
              Transform.translate(
            offset: widget.from * (1 - _reveal.value),
            child: child,
          ),
        ),
      );
}

/// A soft gold light with a four-pointed star in the middle.
void paintSpark(Canvas canvas, Offset at, double radius, double strength) {
  if (strength <= 0 || radius <= 0) return;
  final int alpha = (255 * strength.clamp(0, 1)).round();
  canvas.drawCircle(
    at,
    radius,
    Paint()
      ..shader = RadialGradient(
        colors: <Color>[
          LuxeColors.goldLight.withAlpha(alpha),
          LuxeColors.goldBright.withAlpha(alpha ~/ 3),
          LuxeColors.goldBright.withAlpha(0),
        ],
        stops: const <double>[0, .35, 1],
      ).createShader(Rect.fromCircle(center: at, radius: radius)),
  );
  final double long = radius * .95;
  final double thin = radius * .09;
  canvas.drawPath(
    Path()
      ..moveTo(at.dx, at.dy - long)
      ..quadraticBezierTo(at.dx + thin, at.dy - thin, at.dx + long, at.dy)
      ..quadraticBezierTo(at.dx + thin, at.dy + thin, at.dx, at.dy + long)
      ..quadraticBezierTo(at.dx - thin, at.dy + thin, at.dx - long, at.dy)
      ..quadraticBezierTo(at.dx - thin, at.dy - thin, at.dx, at.dy - long)
      ..close(),
    Paint()..color = LuxeColors.goldWhite.withAlpha(alpha),
  );
}

/// A card that leans towards the pointer, with a gold light under it.
///
/// With a mouse it reacts to hover; on a phone it reacts to the finger.
class LuxeTilt extends StatefulWidget {
  const LuxeTilt({
    super.key,
    required this.builder,
    required this.onTap,
    required this.semanticLabel,
    this.foreground,
    this.radius = 20,
    this.maxTilt = .13,
  });

  /// [hover] goes from 0 (resting) to 1 (under the pointer).
  final Widget Function(BuildContext context, Animation<double> hover) builder;
  final VoidCallback onTap;
  final String semanticLabel;

  /// Buttons that stay above the ripple of the card.
  final Widget? foreground;
  final double radius;
  final double maxTilt;

  @override
  State<LuxeTilt> createState() => _LuxeTiltState();
}

class _LuxeTiltState extends State<LuxeTilt> with TickerProviderStateMixin {
  late final AnimationController _hover = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 280),
    reverseDuration: const Duration(milliseconds: 480),
  );
  late final Animation<double> _eased =
      _hover.drive(CurveTween(curve: Curves.easeOutCubic));
  late final AnimationController _press = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 120),
    reverseDuration: const Duration(milliseconds: 320),
  );

  /// Pointer position, from -1 to 1 on each axis.
  final ValueNotifier<Offset> _pointer = ValueNotifier<Offset>(Offset.zero);
  bool _mouseInside = false;

  @override
  void dispose() {
    _hover.dispose();
    _press.dispose();
    _pointer.dispose();
    super.dispose();
  }

  void _follow(Offset local) {
    final Size? size = context.size;
    if (size == null || size.isEmpty) return;
    _pointer.value = Offset(
      (local.dx / size.width * 2 - 1).clamp(-1, 1).toDouble(),
      (local.dy / size.height * 2 - 1).clamp(-1, 1).toDouble(),
    );
  }

  void _onHighlight(bool pressed) {
    if (pressed) {
      _press.forward();
      _hover.forward();
    } else {
      _press.reverse();
      if (!_mouseInside) _hover.reverse();
    }
  }

  @override
  Widget build(BuildContext context) {
    final BorderRadius radius = BorderRadius.circular(widget.radius);

    final Widget content = Stack(
      children: <Widget>[
        widget.builder(context, _eased),
        Positioned.fill(
          child: Material(
            type: MaterialType.transparency,
            child: Semantics(
              button: true,
              label: widget.semanticLabel,
              child: InkWell(
                onTap: widget.onTap,
                onHighlightChanged: _onHighlight,
                borderRadius: radius,
                splashFactory: InkRipple.splashFactory,
                splashColor: const Color(0x33E4AB64),
                highlightColor: const Color(0x0FE4AB64),
                hoverColor: const Color(0x00FFFFFF),
                focusColor: const Color(0x26E4AB64),
              ),
            ),
          ),
        ),
        if (widget.foreground != null)
          Positioned.fill(child: widget.foreground!),
      ],
    );

    return MouseRegion(
      onEnter: (PointerEnterEvent event) {
        _mouseInside = true;
        _follow(event.localPosition);
        _hover.forward();
      },
      onHover: (PointerHoverEvent event) => _follow(event.localPosition),
      onExit: (_) {
        _mouseInside = false;
        _hover.reverse();
      },
      child: Listener(
        onPointerDown: (PointerDownEvent event) => _follow(event.localPosition),
        child: AnimatedBuilder(
          animation: Listenable.merge(<Listenable>[_eased, _press, _pointer]),
          child: content,
          builder: (BuildContext context, Widget? child) {
            final double h = _eased.value;
            final Offset p = _pointer.value;
            return Transform.scale(
              scale: 1 + .022 * h - .05 * _press.value,
              child: Transform(
                alignment: Alignment.center,
                transform: Matrix4.identity()
                  ..setEntry(3, 2, .0011)
                  ..rotateX(-p.dy * widget.maxTilt * h)
                  ..rotateY(p.dx * widget.maxTilt * h),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: radius,
                    boxShadow: <BoxShadow>[
                      BoxShadow(
                        color: Color.fromARGB((36 + 44 * h).round(), 146, 90, 48),
                        blurRadius: 12 + 16 * h,
                        offset: Offset(-p.dx * 7 * h, 5 + 8 * h),
                      ),
                    ],
                  ),
                  child: Stack(
                    children: <Widget>[
                      child!,
                      if (h > 0)
                        Positioned.fill(
                          child: IgnorePointer(
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                borderRadius: radius,
                                gradient: RadialGradient(
                                  center: Alignment(p.dx, p.dy),
                                  radius: .95,
                                  colors: <Color>[
                                    Color.fromARGB((88 * h).round(), 255, 236, 196),
                                    const Color(0x00FFECC4),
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
            );
          },
        ),
      ),
    );
  }
}

/// Position of a widget on the screen.
Rect globalRectOf(BuildContext context) {
  final RenderBox box = context.findRenderObject()! as RenderBox;
  return box.localToGlobal(Offset.zero) & box.size;
}
