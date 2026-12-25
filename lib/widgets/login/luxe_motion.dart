import 'package:flutter/material.dart';

/// One step of the staggered entrance, in milliseconds on the shared timeline.
class EntranceStep {
  const EntranceStep(this.start, this.end);

  final int start;
  final int end;

  /// The same length of time, [ms] later.
  EntranceStep later(int ms) => EntranceStep(start + ms, end + ms);

  Animation<double> on(AnimationController timeline, Curve curve) {
    return timeline.drive(
      CurveTween(
        curve: Interval(
          start / LuxeTimeline.totalMs,
          end / LuxeTimeline.totalMs,
          curve: curve,
        ),
      ),
    );
  }
}

/// The complete entrance choreography. Change the timings here only.
abstract final class LuxeTimeline {
  static const int totalMs = 5000;
  static const Duration total = Duration(milliseconds: totalMs);

  static const EntranceStep logoFade = EntranceStep(0, 900);
  static const EntranceStep logoSlide = EntranceStep(0, 1150);
  static const EntranceStep logoShine = EntranceStep(850, 2100);
  static const EntranceStep wordmark = EntranceStep(1050, 1800);
  static const EntranceStep ornament = EntranceStep(1500, 2200);

  /// The handwriting. Widen this range to write more slowly.
  static const EntranceStep welcome = EntranceStep(1200, 4900);

  static const EntranceStep subtitle = EntranceStep(2050, 2700);
  static const EntranceStep ornamentLine = EntranceStep(2150, 3700);
  static const EntranceStep email = EntranceStep(2250, 2950);
  static const EntranceStep password = EntranceStep(2430, 3130);
  static const EntranceStep options = EntranceStep(2610, 3310);
  static const EntranceStep button = EntranceStep(2790, 3550);
  static const EntranceStep social = EntranceStep(2990, 3750);
  static const EntranceStep signUp = EntranceStep(3200, 3900);
}

/// Fades a child in while it slides up to its place.
class EntranceItem extends StatefulWidget {
  const EntranceItem({
    super.key,
    required this.timeline,
    required this.step,
    required this.child,
    this.distance = 26,
    this.side = 0,
    this.curve = Curves.easeOutCubic,
  });

  final AnimationController timeline;
  final EntranceStep step;
  final Widget child;

  /// Vertical travel in logical pixels.
  final double distance;

  /// Horizontal travel; negative values come from the left.
  final double side;
  final Curve curve;

  @override
  State<EntranceItem> createState() => _EntranceItemState();
}

class _EntranceItemState extends State<EntranceItem> {
  late final Animation<double> _opacity =
      widget.step.on(widget.timeline, Curves.easeInOut);
  late final Animation<double> _travel =
      widget.step.on(widget.timeline, widget.curve);

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _opacity,
      child: AnimatedBuilder(
        animation: _travel,
        child: widget.child,
        builder: (BuildContext context, Widget? child) => Transform.translate(
          offset: Offset(widget.side, widget.distance) * (1 - _travel.value),
          child: child,
        ),
      ),
    );
  }
}

/// A tappable surface with a gentle press-down scale and a gold ripple.
class LuxePressable extends StatefulWidget {
  const LuxePressable({
    super.key,
    required this.onTap,
    required this.shape,
    required this.builder,
    this.pressedScale = .95,
    this.splashColor = const Color(0x4DE4AB64),
    this.semanticLabel,
  });

  final VoidCallback? onTap;
  final ShapeBorder shape;
  final double pressedScale;
  final Color splashColor;
  final String? semanticLabel;

  /// Receives the ink layer, to be placed above the background of the surface.
  final Widget Function(BuildContext context, Widget ink) builder;

  @override
  State<LuxePressable> createState() => _LuxePressableState();
}

class _LuxePressableState extends State<LuxePressable>
    with SingleTickerProviderStateMixin {
  late final AnimationController _press = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 110),
    reverseDuration: const Duration(milliseconds: 280),
  );
  late final Animation<double> _scale = _press.drive(
    Tween<double>(begin: 1, end: widget.pressedScale)
        .chain(CurveTween(curve: Curves.easeInOut)),
  );

  @override
  void dispose() {
    _press.dispose();
    super.dispose();
  }

  Future<void> _onHighlight(bool pressed) async {
    if (pressed) {
      _press.forward();
      return;
    }
    // Let a very quick tap finish the press before springing back.
    await _press.forward();
    if (mounted) _press.reverse();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      enabled: widget.onTap != null,
      label: widget.semanticLabel,
      child: ScaleTransition(
        scale: _scale,
        child: widget.builder(
          context,
          Material(
            type: MaterialType.transparency,
            child: InkWell(
              onTap: widget.onTap,
              onHighlightChanged: _onHighlight,
              customBorder: widget.shape,
              splashFactory: InkRipple.splashFactory,
              splashColor: widget.splashColor,
              highlightColor: const Color(0x14FFE3B0),
              hoverColor: const Color(0x14FFE3B0),
              focusColor: const Color(0x33FFE3B0),
            ),
          ),
        ),
      ),
    );
  }
}

/// Soft fade, slide and scale used when leaving the login screen.
class LuxePageRoute<T> extends PageRouteBuilder<T> {
  LuxePageRoute({required WidgetBuilder builder, super.settings})
      : super(
          transitionDuration: const Duration(milliseconds: 650),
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
          ) {
            final Animation<double> eased =
                animation.drive(CurveTween(curve: Curves.easeOutCubic));
            return FadeTransition(
              opacity: animation.drive(CurveTween(curve: Curves.easeInOut)),
              child: SlideTransition(
                position: eased.drive(
                  Tween<Offset>(
                    begin: const Offset(0, .045),
                    end: Offset.zero,
                  ),
                ),
                child: ScaleTransition(
                  scale: eased.drive(Tween<double>(begin: .975, end: 1)),
                  child: child,
                ),
              ),
            );
          },
        );
}
