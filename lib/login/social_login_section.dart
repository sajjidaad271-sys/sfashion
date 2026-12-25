import 'package:flutter/material.dart';

import 'luxe_motion.dart';
import 'luxe_painters.dart';
import 'luxe_theme.dart';

/// "or" divider followed by the round Google and Apple buttons.
class SocialLoginSection extends StatelessWidget {
  const SocialLoginSection({
    super.key,
    required this.metrics,
    required this.onGoogle,
    required this.onApple,
  });

  static const String googleAsset = 'images/login/google.png';
  static const String appleAsset = 'images/login/apple.png';

  final LuxeMetrics metrics;
  final VoidCallback? onGoogle;
  final VoidCallback? onApple;

  @override
  Widget build(BuildContext context) {
    final LuxeMetrics m = metrics;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            _GoldLine(width: m(162), fadeToRight: false),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: m(19)),
              child: Text(
                'or',
                style: LuxeText.body(
                  m.atLeast(35, 15),
                  weight: FontWeight.w600,
                ),
              ),
            ),
            _GoldLine(width: m(162), fadeToRight: true),
          ],
        ),
        SizedBox(height: m(9)),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            _SocialButton(
              metrics: m,
              asset: googleAsset,
              label: 'Continue with Google',
              onTap: onGoogle,
            ),
            SizedBox(width: m(42)),
            _SocialButton(
              metrics: m,
              asset: appleAsset,
              label: 'Continue with Apple',
              onTap: onApple,
            ),
          ],
        ),
      ],
    );
  }
}

class _GoldLine extends StatelessWidget {
  const _GoldLine({required this.width, required this.fadeToRight});

  final double width;
  final bool fadeToRight;

  @override
  Widget build(BuildContext context) {
    const List<Color> colors = <Color>[
      LuxeColors.gold,
      LuxeColors.hairline,
      LuxeColors.hairline,
    ];
    return SizedBox(
      width: width,
      height: 1,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin:
                fadeToRight ? Alignment.centerRight : Alignment.centerLeft,
            end: fadeToRight ? Alignment.centerLeft : Alignment.centerRight,
            colors: colors,
          ),
        ),
      ),
    );
  }
}

class _SocialButton extends StatelessWidget {
  const _SocialButton({
    required this.metrics,
    required this.asset,
    required this.label,
    required this.onTap,
  });

  final LuxeMetrics metrics;
  final String asset;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final LuxeMetrics m = metrics;
    final double size = m.atLeast(96, 46);

    return LuxePressable(
      onTap: onTap,
      semanticLabel: label,
      shape: const CircleBorder(),
      pressedScale: .91,
      builder: (BuildContext context, Widget ink) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: <Color>[LuxeColors.fieldTop, LuxeColors.fieldBottom],
          ),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: LuxeColors.shadow,
              blurRadius: m(18),
              offset: Offset(0, m(8)),
            ),
          ],
        ),
        child: CustomPaint(
          foregroundPainter: GoldOutlinePainter(
            strokeWidth: m.atLeast(3.2, 1.3),
          ),
          child: Stack(
            alignment: Alignment.center,
            children: <Widget>[
              // The images carry a transparent margin of about 20%.
              Image.asset(
                asset,
                width: size * .625,
                height: size * .625,
                filterQuality: FilterQuality.medium,
                excludeFromSemantics: true,
              ),
              Positioned.fill(child: ink),
            ],
          ),
        ),
      ),
    );
  }
}
