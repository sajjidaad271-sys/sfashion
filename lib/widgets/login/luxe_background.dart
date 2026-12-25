import 'package:flutter/material.dart';

import 'luxe_theme.dart';

/// Silk, flowers and gold details. It sits outside the scroll view, so it
/// stays still while the content moves or the keyboard opens.
class LuxeBackground extends StatelessWidget {
  const LuxeBackground({super.key});

  static const String asset = 'images/login/login_bg.jpg';

  @override
  Widget build(BuildContext context) {
    return const RepaintBoundary(
      child: ColoredBox(
        color: LuxeColors.champagne,
        child: SizedBox.expand(
          child: Image(
            image: AssetImage(asset),
            fit: BoxFit.cover,
            filterQuality: FilterQuality.medium,
            gaplessPlayback: true,
            excludeFromSemantics: true,
          ),
        ),
      ),
    );
  }
}
