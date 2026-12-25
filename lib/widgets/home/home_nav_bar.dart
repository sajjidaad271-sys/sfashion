import 'package:flutter/material.dart';

import '../login/luxe_painters.dart';
import '../login/luxe_theme.dart';
import 'home_controls.dart';
import 'home_motion.dart';

/// Floating bar. The brown pill glides to the chosen tab.
class HomeNavBar extends StatelessWidget {
  const HomeNavBar({
    super.key,
    required this.index,
    required this.cartCount,
    required this.cartKey,
    required this.onTab,
  });

  static const List<(IconData, String)> _tabs = <(IconData, String)>[
    (Icons.home_rounded, 'Home'),
    (Icons.grid_view_rounded, 'Categories'),
    (Icons.favorite_border_rounded, 'Favorites'),
    (Icons.shopping_cart_outlined, 'Cart'),
    (Icons.person_outline_rounded, 'Account'),
  ];

  final int index;
  final int cartCount;

  /// Where the products fly to.
  final GlobalKey cartKey;
  final ValueChanged<int> onTab;

  @override
  Widget build(BuildContext context) {
    final HomeScale s = HomeScale.of(context);
    final double height = s(60);
    final double pill = s(46);
    final double pillWidth = s(56);

    return Container(
      height: height,
      decoration: ShapeDecoration(
        shape: const StadiumBorder(),
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[Color(0xFFFFF6EE), Color(0xFFF8E4D4)],
        ),
        shadows: <BoxShadow>[
          BoxShadow(
            color: const Color(0x59925A30),
            blurRadius: s(18),
            offset: Offset(0, s(6)),
          ),
        ],
      ),
      child: CustomPaint(
        foregroundPainter: const GoldOutlinePainter(strokeWidth: 1.4),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: s(12)),
          child: LayoutBuilder(
            builder: (BuildContext context, BoxConstraints box) {
              final double cell = box.maxWidth / _tabs.length;
              return Stack(
                children: <Widget>[
                  AnimatedPositioned(
                    duration: const Duration(milliseconds: 520),
                    curve: Curves.easeOutBack,
                    left: cell * index + (cell - pillWidth) / 2,
                    top: (height - pill) / 2,
                    width: pillWidth,
                    height: pill,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(s(17)),
                        border: Border.all(color: LuxeColors.goldBright),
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
                            color: Color(0x99E4AB64),
                            blurRadius: 12,
                            offset: Offset(0, 4),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Row(
                    children: <Widget>[
                      for (int i = 0; i < _tabs.length; i++)
                        Expanded(
                          child: _NavItem(
                            key: i == 3 ? cartKey : null,
                            icon: _tabs[i].$1,
                            label: _tabs[i].$2,
                            selected: i == index,
                            badge: i == 3 ? cartCount : 0,
                            onTap: () => onTab(i),
                          ),
                        ),
                    ],
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatefulWidget {
  const _NavItem({
    super.key,
    required this.icon,
    required this.label,
    required this.selected,
    required this.badge,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final int badge;
  final VoidCallback onTap;

  @override
  State<_NavItem> createState() => _NavItemState();
}

class _NavItemState extends State<_NavItem> {
  bool _active = false;

  @override
  Widget build(BuildContext context) {
    final HomeScale s = HomeScale.of(context);
    final Color color =
        widget.selected ? LuxeColors.goldWhite : LuxeColors.icon;

    return Semantics(
      button: true,
      selected: widget.selected,
      child: Material(
        type: MaterialType.transparency,
        child: InkResponse(
          onTap: widget.onTap,
          onHover: (bool value) => setState(() => _active = value),
          onHighlightChanged: (bool value) => setState(() => _active = value),
          radius: s(34),
          splashColor: const Color(0x40C58B46),
          highlightColor: const Color(0x00C58B46),
          child: Center(
            child: Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.center,
              children: <Widget>[
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: s(2)),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        AnimatedSlide(
                          offset: Offset(
                            0,
                            _active && !widget.selected ? -.14 : 0,
                          ),
                          duration: const Duration(milliseconds: 260),
                          curve: Curves.easeOutBack,
                          child: AnimatedScale(
                            scale: _active ? 1.12 : 1,
                            duration: const Duration(milliseconds: 260),
                            curve: Curves.easeOutBack,
                            child: Icon(widget.icon, size: s(22), color: color),
                          ),
                        ),
                        SizedBox(height: s(1)),
                        AnimatedDefaultTextStyle(
                          duration: const Duration(milliseconds: 260),
                          style: LuxeText.body(s(10), color: color),
                          child: Text(widget.label),
                        ),
                      ],
                    ),
                  ),
                ),
                if (widget.badge > 0)
                  Positioned(
                    top: -s(5),
                    left: s(17),
                    child: ExcludeSemantics(
                      child: CountBadge(count: widget.badge, size: s(16)),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
