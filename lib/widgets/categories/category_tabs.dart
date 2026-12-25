import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../home/gold_threads.dart';
import '../home/home_motion.dart';
import '../login/luxe_theme.dart';
import '../shop/catalog_data.dart';

/// The six categories. The brown tile glides to the chosen one, whose picture
/// turns once around itself.
class CategoryTabs extends StatelessWidget {
  const CategoryTabs({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  /// Null while searching in the whole shop.
  final String? selected;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final HomeScale s = HomeScale.of(context);
    final double gap = s(5);
    final double height = s(74);
    final double radius = s(16);
    final int index = shopCategories.indexWhere(
      (ShopCategory category) => category.name == selected,
    );

    return SizedBox(
      height: height,
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints box) {
          final int count = shopCategories.length;
          final double width = (box.maxWidth - gap * (count - 1)) / count;
          return Stack(
            clipBehavior: Clip.none,
            children: <Widget>[
              for (int i = 0; i < count; i++)
                Positioned(
                  left: i * (width + gap),
                  width: width,
                  height: height,
                  child: ScrollReveal(
                    delay: i * 90,
                    builder:
                        (BuildContext context, Animation<double> reveal) =>
                            StitchedCard(
                      progress: reveal,
                      radius: radius,
                      shadow: true,
                      child: const SizedBox.expand(),
                    ),
                  ),
                ),
              AnimatedPositioned(
                duration: const Duration(milliseconds: 560),
                curve: Curves.easeOutBack,
                left: math.max(index, 0) * (width + gap),
                width: width,
                height: height,
                child: AnimatedOpacity(
                  opacity: index < 0 ? 0 : 1,
                  duration: const Duration(milliseconds: 260),
                  child: ScrollReveal(
                    builder:
                        (BuildContext context, Animation<double> reveal) =>
                            DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(radius),
                        border: Border.all(
                          color: LuxeColors.goldBright,
                          width: 1.6,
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
                            color: Color(0xB3E4AB64),
                            blurRadius: 14,
                            offset: Offset(0, 3),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              for (int i = 0; i < count; i++)
                Positioned(
                  left: i * (width + gap),
                  width: width,
                  height: height,
                  child: ScrollReveal(
                    delay: i * 90,
                    builder:
                        (BuildContext context, Animation<double> reveal) =>
                            _Tab(
                      category: shopCategories[i],
                      selected: i == index,
                      radius: radius,
                      onTap: () => onSelected(shopCategories[i].name),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _Tab extends StatefulWidget {
  const _Tab({
    required this.category,
    required this.selected,
    required this.radius,
    required this.onTap,
  });

  final ShopCategory category;
  final bool selected;
  final double radius;
  final VoidCallback onTap;

  @override
  State<_Tab> createState() => _TabState();
}

class _TabState extends State<_Tab> {
  bool _hovered = false;
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final HomeScale s = HomeScale.of(context);
    return Semantics(
      button: true,
      selected: widget.selected,
      label: widget.category.name,
      child: AnimatedScale(
        scale: _pressed ? .92 : 1,
        duration: const Duration(milliseconds: 160),
        curve: Curves.easeOutCubic,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: widget.onTap,
            onHover: (bool value) => setState(() => _hovered = value),
            onHighlightChanged: (bool value) =>
                setState(() => _pressed = value),
            borderRadius: BorderRadius.circular(widget.radius),
            splashColor: const Color(0x4DE4AB64),
            highlightColor: const Color(0x1AE4AB64),
            hoverColor: const Color(0x1FE4AB64),
            child: ExcludeSemantics(
              child: Padding(
                padding: EdgeInsets.fromLTRB(s(3), s(6), s(3), s(5)),
                child: Column(
                  children: <Widget>[
                    Expanded(
                      child: AnimatedScale(
                        scale: _hovered ? 1.14 : 1,
                        duration: const Duration(milliseconds: 280),
                        curve: Curves.easeOutBack,
                        child: TweenAnimationBuilder<double>(
                          tween: Tween<double>(end: widget.selected ? 1 : 0),
                          duration: const Duration(milliseconds: 820),
                          curve: Curves.easeInOutCubic,
                          builder: (
                            BuildContext context,
                            double turn,
                            Widget? child,
                          ) =>
                              Transform(
                            alignment: Alignment.center,
                            transform: Matrix4.identity()
                              ..setEntry(3, 2, .004)
                              ..rotateY(turn * math.pi * 2),
                            child: child,
                          ),
                          child: Image(
                            image: widget.category.image,
                            fit: BoxFit.contain,
                            filterQuality: FilterQuality.medium,
                            excludeFromSemantics: true,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: s(3)),
                    SizedBox(
                      height: s(14),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: AnimatedDefaultTextStyle(
                          duration: const Duration(milliseconds: 300),
                          style: LuxeText.body(
                            s(11),
                            color: widget.selected
                                ? LuxeColors.goldWhite
                                : LuxeColors.ink,
                          ),
                          child: Text(widget.category.name),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
