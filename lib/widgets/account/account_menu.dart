import 'package:flutter/material.dart';

import '../home/home_controls.dart';
import '../home/home_motion.dart';
import '../home/script_text.dart';
import '../login/luxe_motion.dart';
import '../login/luxe_theme.dart';
import 'account_models.dart';
import 'account_profile_card.dart';

/// The list of gold-rimmed pills.
class AccountMenu extends StatelessWidget {
  const AccountMenu({super.key, required this.items});

  final List<AccountItem> items;

  @override
  Widget build(BuildContext context) {
    final HomeScale s = HomeScale.of(context);
    return Column(
      children: <Widget>[
        for (int i = 0; i < items.length; i++)
          Padding(
            padding: EdgeInsets.only(top: i == 0 ? 0 : s(8)),
            child: ScrollReveal(
              delay: i * 90,
              from: Offset(i.isEven ? -30 : 30, 0),
              builder: (BuildContext context, Animation<double> reveal) =>
                  _MenuPill(item: items[i], reveal: reveal),
            ),
          ),
      ],
    );
  }
}

class _MenuPill extends StatefulWidget {
  const _MenuPill({required this.item, required this.reveal});

  final AccountItem item;
  final Animation<double> reveal;

  @override
  State<_MenuPill> createState() => _MenuPillState();
}

class _MenuPillState extends State<_MenuPill>
    with SingleTickerProviderStateMixin {
  late final AnimationController _hover = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 300),
    reverseDuration: const Duration(milliseconds: 420),
  );
  late final Animation<double> _eased =
      _hover.drive(CurveTween(curve: Curves.easeOutCubic));

  @override
  void dispose() {
    _hover.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final HomeScale s = HomeScale.of(context);
    final AccountItem item = widget.item;
    final double height = s(46);
    final bool? on = item.switchValue;

    final Widget content = Padding(
      padding: EdgeInsets.only(left: s(20), right: s(14)),
      child: Row(
        children: <Widget>[
          ScaleTransition(
            scale: _eased.drive(Tween<double>(begin: 1, end: 1.14)),
            child: Icon(item.icon, size: s(25), color: LuxeColors.icon),
          ),
          SizedBox(width: s(18)),
          // The divider grows on hover.
          AnimatedBuilder(
            animation: _eased,
            builder: (BuildContext context, Widget? child) => Container(
              width: 1,
              height: s(24) + s(8) * _eased.value,
              color: Color.lerp(
                LuxeColors.divider,
                LuxeColors.goldDeep,
                _eased.value,
              ),
            ),
          ),
          SizedBox(width: s(14)),
          Expanded(
            child: SlideTransition(
              position: _eased.drive(
                Tween<Offset>(begin: Offset.zero, end: const Offset(.02, 0)),
              ),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(item.label, style: LuxeText.body(s(14))),
              ),
            ),
          ),
          if (item.count > 0)
            Padding(
              padding: EdgeInsets.symmetric(horizontal: s(8)),
              child: CountBadge(count: item.count, size: s(18)),
            ),
          if (on == null)
            SlideTransition(
              position: _eased.drive(
                Tween<Offset>(begin: Offset.zero, end: const Offset(.22, 0)),
              ),
              child: Icon(
                Icons.chevron_right_rounded,
                size: s(24),
                color: LuxeColors.icon,
              ),
            )
          else
            _GoldSwitch(on: on, height: s(23)),
        ],
      ),
    );

    return MouseRegion(
      onEnter: (_) => _hover.forward(),
      onExit: (_) => _hover.reverse(),
      child: MergeSemantics(
        child: Semantics(
          toggled: on,
          child: LuxePressable(
            onTap: item.onTap,
            semanticLabel: item.label,
            shape: const StadiumBorder(),
            pressedScale: .97,
            builder: (BuildContext context, Widget ink) => AnimatedBuilder(
              animation: _eased,
              child: ClipPath(
                clipper: const ShapeBorderClipper(shape: StadiumBorder()),
                child: Stack(
                  fit: StackFit.expand,
                  children: <Widget>[
                    ExcludeSemantics(child: IgnorePointer(child: content)),
                    GoldShimmer(
                      progress: widget.reveal.drive(
                        CurveTween(curve: const Interval(.5, 1)),
                      ),
                    ),
                    ink,
                  ],
                ),
              ),
              builder: (BuildContext context, Widget? child) => Container(
                height: height,
                decoration: ShapeDecoration(
                  shape: const StadiumBorder(),
                  gradient: const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: <Color>[Color(0xFFFFF5EC), LuxeColors.fieldBottom],
                  ),
                  shadows: <BoxShadow>[
                    BoxShadow(
                      color: Color.lerp(
                        const Color(0x33925A30),
                        const Color(0x80C58B46),
                        _eased.value,
                      )!,
                      blurRadius: 9 + 10 * _eased.value,
                      offset: Offset(0, 4 + 2 * _eased.value),
                    ),
                  ],
                ),
                child: PillOutline(emphasis: _eased.value, child: child!),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Brown and cream switch; the knob stretches while it travels.
class _GoldSwitch extends StatelessWidget {
  const _GoldSwitch({required this.on, required this.height});

  final bool on;
  final double height;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
        tween: Tween<double>(end: on ? 1 : 0),
        duration: const Duration(milliseconds: 380),
        curve: Curves.easeInOutCubic,
        builder: (BuildContext context, double t, Widget? child) {
          final double width = height * 1.85;
          final double knob = height - 5;
          final double stretch = knob * .35 * (1 - (2 * t - 1).abs());
          return Container(
            width: width,
            height: height,
            padding: const EdgeInsets.all(1.5),
            decoration: ShapeDecoration(
              shape: const StadiumBorder(
                side: BorderSide(color: LuxeColors.goldBright),
              ),
              color: Color.lerp(
                const Color(0xFFE3C6AE),
                LuxeColors.buttonMid,
                t,
              ),
            ),
            child: Align(
              alignment: Alignment(2 * t - 1, 0),
              child: Container(
                width: knob + stretch,
                height: knob,
                decoration: const ShapeDecoration(
                  shape: StadiumBorder(),
                  color: LuxeColors.goldWhite,
                  shadows: <BoxShadow>[
                    BoxShadow(
                      color: Color(0x4D3A140A),
                      blurRadius: 4,
                      offset: Offset(0, 1),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      );
}
