import 'dart:async';

import 'package:flutter/material.dart';

import '../login/luxe_theme.dart';
import 'gold_threads.dart';
import 'home_controls.dart';
import 'home_models.dart';
import 'home_motion.dart';
import 'script_text.dart';

/// Gift banner with a handwritten title and an optional countdown.
class OfferSection extends StatelessWidget {
  const OfferSection({super.key, required this.endsAt, required this.onTap});

  static const AssetImage _gift = AssetImage('images/home/gift.jpg');

  final DateTime? endsAt;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final HomeScale s = HomeScale.of(context);
    return ScrollReveal(
      builder: (BuildContext context, Animation<double> reveal) => LuxeTilt(
        radius: s(20),
        maxTilt: .07,
        semanticLabel: 'Special Offers',
        onTap: onTap,
        foreground: Align(
          alignment: Alignment.bottomRight,
          child: Padding(
            padding: EdgeInsets.fromLTRB(0, 0, s(14), s(12)),
            child: GoldButton(
              label: 'Shop Now',
              semanticLabel: 'Shop the special offers',
              height: s(32),
              onTap: onTap,
            ),
          ),
        ),
        builder: (BuildContext context, Animation<double> hover) =>
            StitchedCard(
          progress: reveal,
          radius: s(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              SizedBox(
                height: s(92),
                child: Stack(
                  fit: StackFit.expand,
                  children: <Widget>[
                    ClipRect(
                      child: ScaleTransition(
                        scale: hover.drive(Tween<double>(begin: 1, end: 1.06)),
                        alignment: Alignment.centerLeft,
                        child: const Image(
                          image: _gift,
                          fit: BoxFit.cover,
                          alignment: Alignment.centerLeft,
                          filterQuality: FilterQuality.medium,
                          excludeFromSemantics: true,
                        ),
                      ),
                    ),
                    Align(
                      alignment: const Alignment(.82, -.1),
                      child: SizedBox(
                        width: s(205),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              WrittenOnReveal(
                                text: 'Special Offers',
                                size: s(32),
                                reveal: reveal,
                              ),
                              Text(
                                'Discover exclusive deals just for you',
                                style: LuxeText.body(s(11)),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                height: s(56),
                alignment: Alignment.centerLeft,
                padding: EdgeInsets.only(left: s(16), right: s(140)),
                child: endsAt == null
                    ? Text(
                        'Only this week',
                        style: LuxeText.body(s(12)),
                      )
                    : FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Countdown(endsAt: endsAt!),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Days, hours, minutes and seconds left, with rolling digits.
class Countdown extends StatefulWidget {
  const Countdown({super.key, required this.endsAt});

  final DateTime endsAt;

  @override
  State<Countdown> createState() => _CountdownState();
}

class _CountdownState extends State<Countdown> {
  late final Timer _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(
      const Duration(seconds: 1),
      (_) => setState(() {}),
    );
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final HomeScale s = HomeScale.of(context);
    Duration left = widget.endsAt.difference(DateTime.now());
    if (left.isNegative) left = Duration.zero;

    final List<(int, String)> units = <(int, String)>[
      (left.inDays, 'days'),
      (left.inHours % 24, 'hrs'),
      (left.inMinutes % 60, 'min'),
      (left.inSeconds % 60, 'sec'),
    ];

    return Semantics(
      label: 'Ends in ${units[0].$1} days and ${units[1].$1} hours',
      child: ExcludeSemantics(
        child: Row(
          children: <Widget>[
            for (final (int value, String label) in units)
              Padding(
                padding: EdgeInsets.only(right: s(6)),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Container(
                      width: s(30),
                      height: s(26),
                      alignment: Alignment.center,
                      clipBehavior: Clip.antiAlias,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(s(8)),
                        border: Border.all(color: LuxeColors.goldBright),
                        gradient: const LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: <Color>[
                            LuxeColors.buttonLight,
                            LuxeColors.buttonMid,
                          ],
                        ),
                      ),
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 380),
                        transitionBuilder:
                            (Widget child, Animation<double> animation) =>
                                FadeTransition(
                          opacity: animation,
                          child: SlideTransition(
                            position: animation.drive(
                              Tween<Offset>(
                                begin: const Offset(0, -.7),
                                end: Offset.zero,
                              ),
                            ),
                            child: child,
                          ),
                        ),
                        child: Text(
                          value.toString().padLeft(2, '0'),
                          key: ValueKey<int>(value),
                          style: LuxeText.body(
                            s(13),
                            color: LuxeColors.goldWhite,
                            weight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: s(2)),
                    Text(label, style: LuxeText.body(s(8.5))),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Three short promises of the brand.
class PromiseSection extends StatelessWidget {
  const PromiseSection({super.key, required this.promises});

  final List<HomePromise> promises;

  @override
  Widget build(BuildContext context) {
    final HomeScale s = HomeScale.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        for (int i = 0; i < promises.length; i++)
          Expanded(
            child: ScrollReveal(
              delay: i * 130,
              builder: (BuildContext context, Animation<double> reveal) =>
                  Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  SizedBox.square(
                    dimension: s(50),
                    child: StitchedCard(
                      progress: reveal,
                      radius: s(25),
                      child: Center(
                        child: Icon(
                          promises[i].icon,
                          size: s(22),
                          color: LuxeColors.icon,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: s(6)),
                  Text(
                    promises[i].label,
                    textAlign: TextAlign.center,
                    style: LuxeText.body(s(11)),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
