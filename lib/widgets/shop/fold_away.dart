import 'package:flutter/material.dart';

/// Folds its child away before it is really removed from a list, so that the
/// others slide into its place.
class FoldAway extends StatefulWidget {
  const FoldAway({
    super.key,
    required this.folded,
    required this.onFolded,
    required this.child,
  });

  final bool folded;
  final VoidCallback onFolded;
  final Widget child;

  @override
  State<FoldAway> createState() => _FoldAwayState();
}

class _FoldAwayState extends State<FoldAway>
    with SingleTickerProviderStateMixin {
  /// 1 while the child is in the list, 0 once it is folded.
  late final AnimationController _presence = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 460),
    value: 1,
  )..addStatusListener((AnimationStatus status) {
      if (status == AnimationStatus.dismissed) widget.onFolded();
    });
  late final Animation<double> _eased =
      _presence.drive(CurveTween(curve: Curves.easeInOutCubic));

  @override
  void didUpdateWidget(FoldAway old) {
    super.didUpdateWidget(old);
    if (old.folded == widget.folded) return;
    widget.folded ? _presence.reverse() : _presence.forward();
  }

  @override
  void dispose() {
    _presence.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: _eased,
        child: widget.child,
        builder: (BuildContext context, Widget? child) {
          final double t = _eased.value;
          return ClipRect(
            clipBehavior: t < 1 ? Clip.hardEdge : Clip.none,
            child: Align(
              alignment: Alignment.topCenter,
              heightFactor: t,
              child: Opacity(
                opacity: t,
                child: Transform.rotate(
                  angle: .05 * (1 - t),
                  child: Transform.scale(scale: .8 + .2 * t, child: child),
                ),
              ),
            ),
          );
        },
      );
}
