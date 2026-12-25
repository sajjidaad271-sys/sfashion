import 'package:flutter/material.dart';

import '../login/luxe_motion.dart';

/// A step on the sign-up timeline.
class SignupStep extends EntranceStep {
  const SignupStep(super.start, super.end);

  @override
  SignupStep later(int ms) => SignupStep(start + ms, end + ms);

  @override
  Animation<double> on(AnimationController timeline, Curve curve) {
    return timeline.drive(
      CurveTween(
        curve: Interval(
          start / SignupTimeline.totalMs,
          end / SignupTimeline.totalMs,
          curve: curve,
        ),
      ),
    );
  }
}

/// The entrance choreography of the sign-up screen, in milliseconds.
///
/// Keep [totalMs] equal to `LuxeTimeline.totalMs`: the shared logo uses it.
abstract final class SignupTimeline {
  static const int totalMs = 5000;
  static const Duration total = Duration(milliseconds: totalMs);

  static const SignupStep logoZoom = SignupStep(0, 1500);

  /// The handwriting. Widen this range to write more slowly.
  static const SignupStep handwriting = SignupStep(1150, 4900);

  static const SignupStep subtitle = SignupStep(1750, 2450);
  static const SignupStep ornamentLine = SignupStep(1850, 3400);
  static const int _firstField = 1950;
  static const int _fieldGap = 170;
  static const SignupStep terms = SignupStep(2800, 3500);
  static const SignupStep button = SignupStep(2960, 3720);
  static const SignupStep social = SignupStep(3160, 3960);
  static const SignupStep signIn = SignupStep(3360, 4060);

  static SignupStep field(int index) {
    final int start = _firstField + _fieldGap * index;
    return SignupStep(start, start + 700);
  }
}
