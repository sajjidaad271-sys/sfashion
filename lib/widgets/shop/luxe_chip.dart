import 'package:flutter/material.dart';

import '../home/home_motion.dart';
import '../login/luxe_theme.dart';

/// Pill of a filter or of an option. The chosen one turns brown.
class LuxeChip extends StatelessWidget {
  const LuxeChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.width,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  /// Fixed width; by default the chip follows its text.
  final double? width;

  @override
  Widget build(BuildContext context) {
    final HomeScale s = HomeScale.of(context);
    return Semantics(
      button: true,
      selected: selected,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 340),
        curve: Curves.easeOutCubic,
        width: width,
        decoration: ShapeDecoration(
          shape: StadiumBorder(
            side: BorderSide(
              color: selected ? LuxeColors.goldBright : LuxeColors.gold,
              width: selected ? 1.6 : 1,
            ),
          ),
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: selected
                ? const <Color>[LuxeColors.buttonLight, LuxeColors.buttonMid]
                : const <Color>[Color(0xFFFFF6EE), LuxeColors.fieldBottom],
          ),
          shadows: <BoxShadow>[
            BoxShadow(
              color:
                  selected ? const Color(0x99E4AB64) : const Color(0x26925A30),
              blurRadius: selected ? 10 : 5,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onTap,
            customBorder: const StadiumBorder(),
            splashColor: const Color(0x4DE4AB64),
            highlightColor: const Color(0x1AE4AB64),
            hoverColor: const Color(0x26E4AB64),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: width != null ? 0 : s(selected ? 18 : 14),
              ),
              child: Center(
                widthFactor: width == null ? 1 : null,
                child: AnimatedDefaultTextStyle(
                  duration: const Duration(milliseconds: 300),
                  style: LuxeText.body(
                    s(11.5),
                    color: selected ? LuxeColors.goldWhite : LuxeColors.ink,
                  ),
                  child: Text(label),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
