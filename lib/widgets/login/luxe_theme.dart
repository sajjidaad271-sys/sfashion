import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Colours sampled from the S FASHION reference design.
abstract final class LuxeColors {
  static const Color champagne = Color(0xFFF5DDCA);

  // Text and icons.
  static const Color ink = Color(0xFF3A140A);
  static const Color script = Color(0xFF4A1F0C);
  static const Color icon = Color(0xFF6B3410);
  static const Color hint = Color(0xFF7D6A5B);
  static const Color error = Color(0xFF9C3B22);

  // Gold.
  static const Color goldDeep = Color(0xFF9E5816);
  static const Color gold = Color(0xFFC58B46);
  static const Color goldBright = Color(0xFFE4AB64);
  static const Color goldLight = Color(0xFFFFE3B0);
  static const Color goldWhite = Color(0xFFFFF8EC);
  static const Color divider = Color(0xFFC3A488);
  static const Color hairline = Color(0xFFA37559);

  // Surfaces.
  static const Color fieldTop = Color(0xFFFAE8DB);
  static const Color fieldBottom = Color(0xFFF5DFCF);
  static const Color buttonLight = Color(0xFF9A5A2C);
  static const Color buttonMid = Color(0xFF6B330F);
  static const Color buttonLow = Color(0xFF87481F);

  static const Color shadow = Color(0x40925A30);
}

/// Text styles used on the login screen.
abstract final class LuxeText {
  static const String family = 'Figtree';

  static TextStyle body(
    double size, {
    Color color = LuxeColors.ink,
    FontWeight weight = FontWeight.w500,
  }) {
    return TextStyle(
      fontFamily: family,
      fontSize: size,
      height: 1.2,
      fontWeight: weight,
      color: color,
      letterSpacing: -size * .025,
      decoration: TextDecoration.none,
    );
  }
}

/// Converts measurements taken on the 941 x 1672 reference image into logical
/// pixels, so that every proportion follows the design on any screen.
class LuxeMetrics {
  const LuxeMetrics._(this.unit, this.topPadding, this.bottomPadding);

  factory LuxeMetrics.of(BuildContext context) {
    final Size size = MediaQuery.sizeOf(context);
    final EdgeInsets safe = MediaQuery.viewPaddingOf(context);

    // 830 is the width of the content column plus a small margin.
    final double byWidth = size.width / 830;
    final double byHeight = size.height / referenceHeight;
    final double unit = math.min(
      byWidth,
      math.min(byHeight, byWidth).clamp(.40, .74).toDouble(),
    );

    final double spare = math.max(0, size.height - referenceHeight * unit);
    return LuxeMetrics._(
      unit,
      math.max(184 * unit + spare * .15, safe.top + 8),
      math.max(40 * unit, safe.bottom + 12),
    );
  }

  static const double referenceHeight = 1672;

  /// Logical pixels per reference pixel.
  final double unit;
  final double topPadding;
  final double bottomPadding;

  /// A length measured on the reference image.
  double call(double reference) => reference * unit;

  /// A length that never gets smaller than [min] (touch targets, text).
  double atLeast(double reference, double min) =>
      math.max(reference * unit, min);
}
