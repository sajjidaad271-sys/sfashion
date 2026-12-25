import 'package:flutter/material.dart';

import '../login/login_header.dart';
import '../login/luxe_painters.dart';
import '../login/luxe_theme.dart';
import 'handwritten_title.dart';
import 'signup_motion.dart';

/// The shared animated logo with the handwritten title tucked under it.
class SignupHeader extends StatelessWidget {
  const SignupHeader({
    super.key,
    required this.timeline,
    required this.metrics,
  });

  final AnimationController timeline;
  final LuxeMetrics metrics;

  @override
  Widget build(BuildContext context) {
    final LuxeMetrics m = metrics;
    return Transform.translate(
      // The design is centred slightly to the right.
      offset: Offset(m(14.5), 0),
      child: SizedBox(
        width: m(810),
        height: m(575),
        child: Stack(
          children: <Widget>[
            Positioned(
              left: m(167.5),
              top: 0,
              width: m(455),
              height: m(487),
              child: ScaleTransition(
                scale: SignupTimeline.logoZoom
                    .on(timeline, Curves.easeOutCubic)
                    .drive(Tween<double>(begin: .9, end: 1)),
                child: AnimatedLogo(timeline: timeline),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: m(124),
              child: HandwrittenTitle(
                progress: SignupTimeline.handwriting
                    .on(timeline, Curves.easeInOutSine),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The line under the title, with its heart.
class SignupSubtitle extends StatelessWidget {
  const SignupSubtitle({super.key, required this.metrics, required this.text});

  final LuxeMetrics metrics;
  final String text;

  @override
  Widget build(BuildContext context) {
    final double size = metrics.atLeast(28.5, 13);
    return SizedBox(
      width: metrics(760),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(text, style: LuxeText.body(size)),
            SizedBox(width: size * .35),
            LuxeHeart(size: size * 1.1),
          ],
        ),
      ),
    );
  }
}
