import 'package:flutter/material.dart';

import '../login/login_header.dart';
import '../login/luxe_painters.dart';
import '../login/luxe_theme.dart';
import 'home_motion.dart';
import 'script_text.dart';

/// Logo, handwritten title and subtitle at the top of the inner pages.
class PageHeader extends StatelessWidget {
  const PageHeader({
    super.key,
    required this.intro,
    required this.title,
    required this.subtitle,
    this.trailing,
  });

  /// Entrance animation of the page.
  final Animation<double> intro;
  final String title;
  final String subtitle;

  /// Button on the right, for example the search.
  final Widget? trailing;

  Animation<double> _step(double from, double to, Curve curve) =>
      intro.drive(CurveTween(curve: Interval(from, to, curve: curve)));

  @override
  Widget build(BuildContext context) {
    final HomeScale s = HomeScale.of(context);
    return SizedBox(
      height: s(92),
      child: Row(
        children: <Widget>[
          FadeTransition(
            opacity: _step(0, .24, Curves.easeInOut),
            child: ScaleTransition(
              scale: _step(0, .34, Curves.easeOutCubic)
                  .drive(Tween<double>(begin: .88, end: 1)),
              child: LuxeLogo(width: s(85)),
            ),
          ),
          SizedBox(width: s(14)),
          ScaleTransition(
            scale: _step(.14, .4, Curves.easeOutCubic),
            child: Container(
              width: 1,
              height: s(44),
              color: LuxeColors.divider,
            ),
          ),
          SizedBox(width: s(8)),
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
                        text: title,
                        size: s(32),
                        progress: _step(.16, .92, Curves.easeInOutSine),
                        shimmer: true,
                      ),
                      ScaleTransition(
                        scale: _step(.84, 1, Curves.easeOutBack),
                        child: LuxeHeart(size: s(19), color: LuxeColors.icon),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: EdgeInsets.only(left: s(8)),
                  child: FadeTransition(
                    opacity: _step(.4, .66, Curves.easeInOut),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        subtitle,
                        style: LuxeText.body(s(12.5)),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Room for the hanging pearls of the background.
          SizedBox(width: s(44), child: trailing),
        ],
      ),
    );
  }
}

/// The finished logo, without its entrance.
class LuxeLogo extends StatelessWidget {
  const LuxeLogo({super.key, required this.width});

  final double width;

  @override
  Widget build(BuildContext context) => Semantics(
        image: true,
        label: 'S FASHION',
        child: SizedBox(
          width: width,
          height: width * 91 / 85,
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
