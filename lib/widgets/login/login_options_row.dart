import 'package:flutter/material.dart';

import 'luxe_theme.dart';

/// "Remember Me" on the left, "Forgot Password?" on the right.
class LoginOptionsRow extends StatelessWidget {
  const LoginOptionsRow({
    super.key,
    required this.metrics,
    required this.rememberMe,
    required this.onRememberChanged,
    required this.onForgotPassword,
  });

  final LuxeMetrics metrics;
  final bool rememberMe;
  final ValueChanged<bool> onRememberChanged;
  final VoidCallback onForgotPassword;

  @override
  Widget build(BuildContext context) {
    final LuxeMetrics m = metrics;
    final double fontSize = m.atLeast(25.5, 12.5);

    return Padding(
      padding: EdgeInsets.only(left: m(16), right: m(10)),
      child: SizedBox(
        height: m.atLeast(54, 40),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            Flexible(
              child: Semantics(
                checked: rememberMe,
                child: InkWell(
                  onTap: () => onRememberChanged(!rememberMe),
                  borderRadius: BorderRadius.circular(m(54)),
                  splashColor: const Color(0x33C58B46),
                  highlightColor: const Color(0x14C58B46),
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: m(12)),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          GoldCheck(
                            size: m.atLeast(38, 18),
                            checked: rememberMe,
                          ),
                          SizedBox(width: m(17)),
                          Text('Remember Me', style: LuxeText.body(fontSize)),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Flexible(
              child: LuxeLink(
                label: 'Forgot Password?',
                fontSize: fontSize,
                onTap: onForgotPassword,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Round checkbox with a gold rim; the mark pops in with a light scale.
class GoldCheck extends StatelessWidget {
  const GoldCheck({super.key, required this.size, required this.checked});

  final double size;
  final bool checked;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(size * .13),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: LuxeColors.fieldTop,
        border: Border.all(color: LuxeColors.gold, width: size * .065),
      ),
      child: AnimatedOpacity(
        opacity: checked ? 1 : 0,
        duration: const Duration(milliseconds: 180),
        child: AnimatedScale(
          scale: checked ? 1 : .3,
          duration: const Duration(milliseconds: 340),
          curve: checked ? Curves.easeOutBack : Curves.easeInOut,
          child: DecoratedBox(
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: <Color>[
                  LuxeColors.goldBright,
                  LuxeColors.goldDeep,
                ],
              ),
            ),
            child: FittedBox(
              child: Padding(
                padding: const EdgeInsets.all(3),
                child: Icon(
                  Icons.check_rounded,
                  size: 24,
                  color: checked
                      ? LuxeColors.goldWhite
                      : const Color(0x00FFF8EC),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Dark brown underlined text link.
class LuxeLink extends StatelessWidget {
  const LuxeLink({
    super.key,
    required this.label,
    required this.fontSize,
    required this.onTap,
  });

  final String label;
  final double fontSize;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(fontSize),
        splashColor: const Color(0x33C58B46),
        highlightColor: const Color(0x14C58B46),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: fontSize * .3,
            vertical: fontSize * .45,
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Container(
              padding: const EdgeInsets.only(bottom: 1),
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(
                    color: LuxeColors.ink,
                    width: fontSize * .075,
                  ),
                ),
              ),
              child: Text(
                label,
                style: LuxeText.body(fontSize, weight: FontWeight.w600),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
