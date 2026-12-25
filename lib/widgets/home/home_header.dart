import 'dart:async';

import 'package:flutter/material.dart';

import '../login/login_header.dart';
import '../login/luxe_painters.dart';
import '../login/luxe_theme.dart';
import 'home_controls.dart';
import 'home_motion.dart';
import 'script_text.dart';

/// Logo, handwritten greeting and the two round buttons.
class HomeHeader extends StatelessWidget {
  const HomeHeader({
    super.key,
    required this.intro,
    required this.greeting,
    required this.tagline,
    required this.cartCount,
    required this.onNotifications,
    required this.onCart,
  });

  final Animation<double> intro;
  final String greeting;
  final String tagline;
  final int cartCount;
  final VoidCallback onNotifications;
  final VoidCallback onCart;

  Animation<double> _step(double from, double to, Curve curve) =>
      intro.drive(CurveTween(curve: Interval(from, to, curve: curve)));

  @override
  Widget build(BuildContext context) {
    final HomeScale s = HomeScale.of(context);
    final Animation<double> buttons = _step(.24, .46, Curves.easeOutBack);

    return SizedBox(
      height: s(88),
      child: Row(
        children: <Widget>[
          FadeTransition(
            opacity: _step(.02, .22, Curves.easeInOut),
            child: ScaleTransition(
              scale: _step(.02, .3, Curves.easeOutCubic)
                  .drive(Tween<double>(begin: .88, end: 1)),
              child: _StaticLogo(width: s(82)),
            ),
          ),
          SizedBox(width: s(9)),
          ScaleTransition(
            scale: _step(.16, .36, Curves.easeOutCubic),
            child: Container(
              width: 1,
              height: s(40),
              color: LuxeColors.divider,
            ),
          ),
          SizedBox(width: s(6)),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      ScriptReveal(
                        text: greeting,
                        size: s(26),
                        progress: _step(.2, 1, Curves.easeInOutSine),
                        shimmer: true,
                      ),
                      ScaleTransition(
                        scale: _step(.9, 1, Curves.easeOutBack),
                        child: LuxeHeart(size: s(16), color: LuxeColors.icon),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: EdgeInsets.only(left: s(5)),
                  child: FadeTransition(
                    opacity: _step(.34, .56, Curves.easeInOut),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(tagline, style: LuxeText.body(s(11))),
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: s(6)),
          ScaleTransition(
            scale: buttons,
            child: _BellButton(size: s(38), onTap: onNotifications),
          ),
          SizedBox(width: s(8)),
          ScaleTransition(
            scale: buttons,
            child: Stack(
              clipBehavior: Clip.none,
              children: <Widget>[
                CreamButton(
                  onTap: onCart,
                  semanticLabel: 'Cart, $cartCount items',
                  width: s(38),
                  height: s(38),
                  child: Icon(
                    Icons.shopping_cart_outlined,
                    size: s(20),
                    color: LuxeColors.icon,
                  ),
                ),
                Positioned(
                  right: -s(4),
                  top: -s(5),
                  child: IgnorePointer(
                    child: ExcludeSemantics(
                      child: CountBadge(count: cartCount, size: s(17)),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StaticLogo extends StatelessWidget {
  const _StaticLogo({required this.width});

  final double width;

  @override
  Widget build(BuildContext context) => Semantics(
        image: true,
        label: 'S FASHION',
        child: SizedBox(
          width: width,
          height: width * 1032 / 964,
          child: Stack(
            fit: StackFit.expand,
            children: <Widget>[
              for (final String layer in const <String>[
                AnimatedLogo.ornament,
                AnimatedLogo.wordmark,
                AnimatedLogo.emblem,
              ])
                Image.asset(
                  layer,
                  fit: BoxFit.contain,
                  filterQuality: FilterQuality.medium,
                  excludeFromSemantics: true,
                ),
            ],
          ),
        ),
      );
}

/// Bell that swings on hover and on tap.
class _BellButton extends StatefulWidget {
  const _BellButton({required this.size, required this.onTap});

  final double size;
  final VoidCallback onTap;

  @override
  State<_BellButton> createState() => _BellButtonState();
}

class _BellButtonState extends State<_BellButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _swing = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );
  late final Animation<double> _turns = _swing.drive(
    TweenSequence<double>(<TweenSequenceItem<double>>[
      for (final List<double> leg in const <List<double>>[
        <double>[0, .055],
        <double>[.055, -.045],
        <double>[-.045, .028],
        <double>[.028, -.014],
        <double>[-.014, 0],
      ])
        TweenSequenceItem<double>(
          tween: Tween<double>(begin: leg[0], end: leg[1])
              .chain(CurveTween(curve: Curves.easeInOut)),
          weight: 1,
        ),
    ]),
  );

  @override
  void dispose() {
    _swing.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MouseRegion(
        onEnter: (_) => _swing.forward(from: 0),
        child: CreamButton(
          onTap: () {
            _swing.forward(from: 0);
            widget.onTap();
          },
          semanticLabel: 'Notifications',
          width: widget.size,
          height: widget.size,
          child: RotationTransition(
            turns: _turns,
            alignment: Alignment.topCenter,
            child: Icon(
              Icons.notifications_rounded,
              size: widget.size * .54,
              color: LuxeColors.icon,
            ),
          ),
        ),
      );
}

/// Search pill whose suggestions change by themselves.
class HomeSearchBar extends StatefulWidget {
  const HomeSearchBar({
    super.key,
    required this.hints,
    required this.onSearch,
    required this.onFilter,
    this.compact = false,
  });

  final List<String> hints;
  final VoidCallback onSearch;
  final VoidCallback onFilter;
  final bool compact;

  @override
  State<HomeSearchBar> createState() => _HomeSearchBarState();
}

class _HomeSearchBarState extends State<HomeSearchBar> {
  Timer? _timer;
  int _index = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _timer?.cancel();
    if (widget.hints.length > 1 && !MediaQuery.disableAnimationsOf(context)) {
      _timer = Timer.periodic(const Duration(seconds: 4), (_) {
        setState(() => _index = (_index + 1) % widget.hints.length);
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final HomeScale s = HomeScale.of(context);
    final double height = widget.compact ? s(34) : s(42);
    final String hint = widget.hints.isEmpty ? 'Search' : widget.hints[_index];

    return Stack(
      alignment: Alignment.centerRight,
      children: <Widget>[
        CreamButton(
          onTap: widget.onSearch,
          semanticLabel: 'Search',
          width: double.infinity,
          height: height,
          child: Padding(
            padding: EdgeInsets.only(left: s(13), right: s(50)),
            child: Row(
              children: <Widget>[
                Icon(Icons.search_rounded, size: s(21), color: LuxeColors.icon),
                SizedBox(width: s(9)),
                Expanded(
                  child: ClipRect(
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 520),
                      switchInCurve: Curves.easeOutCubic,
                      switchOutCurve: Curves.easeInOut,
                      layoutBuilder:
                          (Widget? current, List<Widget> previous) => Stack(
                        alignment: Alignment.centerLeft,
                        children: <Widget>[
                          ...previous,
                          if (current != null) current,
                        ],
                      ),
                      transitionBuilder:
                          (Widget child, Animation<double> animation) =>
                              FadeTransition(
                        opacity: animation,
                        child: SlideTransition(
                          position: animation.drive(
                            Tween<Offset>(
                              begin: const Offset(0, .8),
                              end: Offset.zero,
                            ),
                          ),
                          child: child,
                        ),
                      ),
                      child: Text(
                        hint,
                        key: ValueKey<String>(hint),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: LuxeText.body(
                          s(12.5),
                          color: LuxeColors.hint,
                          weight: FontWeight.w400,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        Material(
          type: MaterialType.transparency,
          child: IconButton(
            onPressed: widget.onFilter,
            tooltip: 'Filter',
            padding: EdgeInsets.zero,
            constraints: BoxConstraints.tightFor(
              width: s(46),
              height: height,
            ),
            icon: Icon(Icons.tune_rounded, size: s(20), color: LuxeColors.icon),
          ),
        ),
      ],
    );
  }
}

/// Small bar that slides in once the header has scrolled away.
class CompactBar extends StatelessWidget {
  const CompactBar({
    super.key,
    required this.visible,
    required this.hints,
    required this.onSearch,
    required this.onFilter,
    required this.onLogo,
  });

  final bool visible;
  final List<String> hints;
  final VoidCallback onSearch;
  final VoidCallback onFilter;
  final VoidCallback onLogo;

  @override
  Widget build(BuildContext context) {
    final HomeScale s = HomeScale.of(context);
    return IgnorePointer(
      ignoring: !visible,
      child: ExcludeSemantics(
        excluding: !visible,
        child: AnimatedSlide(
          offset: Offset(0, visible ? 0 : -1.2),
          duration: const Duration(milliseconds: 420),
          curve: Curves.easeOutCubic,
          child: DecoratedBox(
            decoration: const BoxDecoration(
              color: Color(0xFCFCEEE2),
              border: Border(bottom: BorderSide(color: LuxeColors.goldBright)),
              boxShadow: <BoxShadow>[
                BoxShadow(
                  color: LuxeColors.shadow,
                  blurRadius: 14,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            child: SafeArea(
              bottom: false,
              child: Center(
                heightFactor: 1,
                child: SizedBox(
                  width: s.contentWidth,
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: s(12),
                      vertical: s(6),
                    ),
                    child: Row(
                      children: <Widget>[
                        Semantics(
                          button: true,
                          label: 'Back to top',
                          child: GestureDetector(
                            onTap: onLogo,
                            child: Image.asset(
                              AnimatedLogo.emblem,
                              width: s(42),
                              height: s(38),
                              fit: BoxFit.cover,
                              alignment: Alignment.topCenter,
                              filterQuality: FilterQuality.medium,
                              excludeFromSemantics: true,
                            ),
                          ),
                        ),
                        SizedBox(width: s(8)),
                        Expanded(
                          child: HomeSearchBar(
                            hints: hints,
                            onSearch: onSearch,
                            onFilter: onFilter,
                            compact: true,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
