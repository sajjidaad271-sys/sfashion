import 'package:flutter/material.dart';

import 'login_options_row.dart';
import 'luxe_painters.dart';
import 'luxe_theme.dart';

/// "Don't have an account? Sign Up" with its heart.
class SignUpRow extends StatelessWidget {
  const SignUpRow({super.key, required this.metrics, required this.onSignUp});

  final LuxeMetrics metrics;
  final VoidCallback onSignUp;

  @override
  Widget build(BuildContext context) {
    final double fontSize = metrics.atLeast(25.5, 12.5);
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(
            'Don’t have an account?',
            style: LuxeText.body(fontSize, weight: FontWeight.w400),
          ),
          SizedBox(width: fontSize * .2),
          LuxeLink(label: 'Sign Up', fontSize: fontSize, onTap: onSignUp),
          SizedBox(width: fontSize * .15),
          LuxeHeart(size: fontSize * 1.1),
        ],
      ),
    );
  }
}
