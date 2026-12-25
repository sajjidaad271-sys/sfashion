import 'dart:math' as math;
import 'dart:ui' show FontVariation;

import 'package:flutter/material.dart';

import '../home/gold_threads.dart';
import '../home/home_controls.dart';
import '../home/home_motion.dart';
import '../home/script_text.dart';
import '../login/luxe_motion.dart';
import '../login/luxe_painters.dart';
import '../login/luxe_theme.dart';
import 'account_models.dart';

/// Photo, name and contact, with the flower that leans over the card.
class AccountProfileCard extends StatelessWidget {
  const AccountProfileCard({
    super.key,
    required this.user,
    required this.onEdit,
    required this.onPhoto,
    required this.onSignIn,
  });

  static const String avatarAsset = 'images/account/avatar.jpg';
  static const String flowerAsset = 'images/account/flower.png';

  /// Null for a guest.
  final AccountUser? user;
  final VoidCallback onEdit;
  final VoidCallback onPhoto;
  final VoidCallback onSignIn;

  @override
  Widget build(BuildContext context) {
    final HomeScale s = HomeScale.of(context);
    final AccountUser? person = user;
    // The flower touches the edge of a phone; on a wider screen it stays
    // against the card.
    final bool wide = MediaQuery.sizeOf(context).width > s.contentWidth;

    return SizedBox(
      height: s(150),
      child: Stack(
        clipBehavior: Clip.none,
        children: <Widget>[
          Positioned.fill(
            left: s(14),
            right: s(14),
            top: s(7),
            bottom: s(7),
            child: ScrollReveal(
              builder: (BuildContext context, Animation<double> reveal) =>
                  StitchedCard(
                progress: reveal,
                radius: s(28),
                stitches: true,
                shadow: true,
                child: Padding(
                  padding: EdgeInsets.fromLTRB(s(14), 0, s(82), 0),
                  child: Row(
                    children: <Widget>[
                      _Avatar(
                        size: s(108),
                        photo: person?.photo ?? const AssetImage(avatarAsset),
                        reveal: reveal,
                        onPhoto: person == null ? onSignIn : onPhoto,
                      ),
                      SizedBox(width: s(13)),
                      Expanded(child: _buildDetails(s, person)),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            right: wide ? s(14) : 0,
            top: -s(43),
            width: s(99),
            height: s(211),
            child: const IgnorePointer(child: SwayingFlower(flowerAsset)),
          ),
        ],
      ),
    );
  }

  Widget _buildDetails(HomeScale s, AccountUser? person) => Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _Line(
            delay: 260,
            child: Text(
              person?.name ?? 'Welcome',
              maxLines: 1,
              style: TextStyle(
                fontFamily: 'PlayfairDisplay',
                fontVariations: const <FontVariation>[
                  FontVariation('wght', 600),
                ],
                fontWeight: FontWeight.w600,
                fontSize: s(19),
                height: 1.25,
                color: LuxeColors.script,
              ),
            ),
          ),
          SizedBox(height: s(4)),
          _Line(
            delay: 380,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Icon(
                  person == null || person.contact.contains('@')
                      ? Icons.mail_rounded
                      : Icons.phone_rounded,
                  size: s(15),
                  color: LuxeColors.icon,
                ),
                SizedBox(width: s(6)),
                Text(
                  person?.contact ?? 'Sign in to your account',
                  maxLines: 1,
                  style: LuxeText.body(s(12)),
                ),
              ],
            ),
          ),
          SizedBox(height: s(12)),
          _Line(
            delay: 500,
            child: CreamButton(
              onTap: person == null ? onSignIn : onEdit,
              semanticLabel: person == null ? 'Sign In' : 'Edit Profile',
              height: s(30),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: s(17)),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Icon(
                      person == null ? Icons.login_rounded : Icons.edit_rounded,
                      size: s(14),
                      color: LuxeColors.icon,
                    ),
                    SizedBox(width: s(6)),
                    Text(
                      person == null ? 'Sign In' : 'Edit Profile',
                      style: LuxeText.body(s(12)),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      );
}

/// A line of the card that slides in and shrinks to the space it has.
class _Line extends StatelessWidget {
  const _Line({required this.delay, required this.child});

  final int delay;
  final Widget child;

  @override
  Widget build(BuildContext context) => ScrollReveal(
        delay: delay,
        from: const Offset(18, 0),
        builder: (BuildContext context, Animation<double> reveal) => FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: child,
        ),
      );
}

/// Round photo. Its gold ring is drawn first, then a light travels around it.
class _Avatar extends StatefulWidget {
  const _Avatar({
    required this.size,
    required this.photo,
    required this.reveal,
    required this.onPhoto,
  });

  final double size;
  final ImageProvider photo;
  final Animation<double> reveal;
  final VoidCallback onPhoto;

  @override
  State<_Avatar> createState() => _AvatarState();
}

class _AvatarState extends State<_Avatar> with SingleTickerProviderStateMixin {
  late final AnimationController _light = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 5200),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _light.stop();
    } else if (!_light.isAnimating) {
      _light.repeat();
    }
  }

  @override
  void dispose() {
    _light.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final double size = widget.size;
    final double badge = size * .33;

    return SizedBox.square(
      dimension: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: <Widget>[
          Positioned.fill(
            child: LuxePressable(
              onTap: widget.onPhoto,
              semanticLabel: 'Profile photo',
              shape: const CircleBorder(),
              pressedScale: .96,
              builder: (BuildContext context, Widget ink) => CustomPaint(
                foregroundPainter: _RingPainter(widget.reveal, _light),
                child: Padding(
                  padding: EdgeInsets.all(size * .045),
                  child: ClipOval(
                    child: Stack(
                      fit: StackFit.expand,
                      children: <Widget>[
                        ScaleTransition(
                          scale: widget.reveal
                              .drive(Tween<double>(begin: 1.25, end: 1)),
                          child: ShimmerImage(image: widget.photo),
                        ),
                        ink,
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            right: -size * .02,
            bottom: size * .01,
            child: ScaleTransition(
              scale: widget.reveal.drive(
                CurveTween(
                  curve: const Interval(.55, 1, curve: Curves.easeOutBack),
                ),
              ),
              child: LuxePressable(
                onTap: widget.onPhoto,
                semanticLabel: 'Change photo',
                shape: const CircleBorder(),
                pressedScale: .86,
                builder: (BuildContext context, Widget ink) => Container(
                  width: badge,
                  height: badge,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: LuxeColors.goldWhite,
                      width: badge * .08,
                    ),
                    gradient: const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: <Color>[
                        LuxeColors.buttonLight,
                        LuxeColors.buttonMid,
                      ],
                    ),
                    boxShadow: const <BoxShadow>[
                      BoxShadow(
                        color: LuxeColors.shadow,
                        blurRadius: 8,
                        offset: Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: <Widget>[
                      Icon(
                        Icons.photo_camera_rounded,
                        size: badge * .48,
                        color: LuxeColors.goldWhite,
                      ),
                      Positioned.fill(child: ink),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter(this.reveal, this.light)
      : super(repaint: Listenable.merge(<Listenable>[reveal, light]));

  final Animation<double> reveal;
  final Animation<double> light;

  @override
  void paint(Canvas canvas, Size size) {
    if (reveal.value <= 0) return;
    final Offset centre = size.center(Offset.zero);
    final double radius = size.width / 2;
    final Rect outer = Rect.fromCircle(center: centre, radius: radius * .965);
    final double turn = light.value * math.pi * 2;
    final double sweep = math.pi * 2 * reveal.value;

    canvas.drawArc(
      outer,
      -math.pi / 2,
      sweep,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = radius * .045
        ..shader = SweepGradient(
          colors: const <Color>[
            LuxeColors.goldDeep,
            LuxeColors.goldBright,
            LuxeColors.goldWhite,
            LuxeColors.goldBright,
            LuxeColors.goldDeep,
            LuxeColors.gold,
            LuxeColors.goldDeep,
          ],
          stops: const <double>[0, .1, .16, .22, .36, .7, 1],
          transform: GradientRotation(turn),
        ).createShader(outer),
    );
    canvas.drawArc(
      Rect.fromCircle(center: centre, radius: radius * .9),
      math.pi / 2,
      sweep,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = const Color(0xCCFFF8EC),
    );
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.reveal != reveal || old.light != light;
}

/// The flower opens on arrival, then moves as if there was a light breeze.
class SwayingFlower extends StatefulWidget {
  const SwayingFlower(this.asset, {super.key});

  final String asset;

  @override
  State<SwayingFlower> createState() => _SwayingFlowerState();
}

class _SwayingFlowerState extends State<SwayingFlower>
    with SingleTickerProviderStateMixin {
  late final AnimationController _breeze = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 7000),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _breeze.stop();
    } else if (!_breeze.isAnimating) {
      _breeze.repeat();
    }
  }

  @override
  void dispose() {
    _breeze.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ScrollReveal(
        delay: 200,
        from: const Offset(40, 10),
        builder: (BuildContext context, Animation<double> reveal) =>
            AnimatedBuilder(
          animation: Listenable.merge(<Listenable>[reveal, _breeze]),
          child: Image.asset(
            widget.asset,
            fit: BoxFit.fill,
            filterQuality: FilterQuality.medium,
            excludeFromSemantics: true,
          ),
          builder: (BuildContext context, Widget? child) => Transform.scale(
            // Slightly larger, so its cut side never leaves the edge.
            scale: 1.03 * (.86 + .14 * reveal.value),
            alignment: Alignment.centerRight,
            child: Transform.rotate(
              angle: .012 * math.sin(_breeze.value * math.pi * 2) +
                  .16 * (1 - reveal.value),
              alignment: const Alignment(1, .1),
              child: child,
            ),
          ),
        ),
      );
}

/// Gold outline shared by the pills of the page.
class PillOutline extends StatelessWidget {
  const PillOutline({super.key, required this.emphasis, required this.child});

  final double emphasis;
  final Widget child;

  @override
  Widget build(BuildContext context) => CustomPaint(
        foregroundPainter:
            GoldOutlinePainter(strokeWidth: 1.2, emphasis: emphasis),
        child: child,
      );
}
