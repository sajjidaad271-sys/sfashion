import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../login/luxe_theme.dart';
import 'gold_threads.dart';
import 'home_controls.dart';
import 'home_models.dart';
import 'home_motion.dart';
import 'shop_sections.dart';

/// A photo with glowing pins. A fine gold line ties the chosen pin to the
/// product shown under the photo.
class LookSection extends StatefulWidget {
  const LookSection({
    super.key,
    required this.image,
    required this.points,
    required this.onProduct,
    required this.onAddToCart,
  });

  final ImageProvider image;
  final List<LookPoint> points;
  final OpenProduct onProduct;
  final AddToCart onAddToCart;

  @override
  State<LookSection> createState() => _LookSectionState();
}

class _LookSectionState extends State<LookSection>
    with TickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2200),
  );
  late final AnimationController _tie = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 750),
    value: 1,
  );
  int _index = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _pulse.stop();
    } else if (!_pulse.isAnimating) {
      _pulse.repeat();
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    _tie.dispose();
    super.dispose();
  }

  void _select(int index) {
    if (index == _index) return;
    setState(() => _index = index);
    _tie.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    final HomeScale s = HomeScale.of(context);
    if (widget.points.isEmpty) return const SizedBox.shrink();
    // A product may have been deleted since the last build.
    final int index = math.min(_index, widget.points.length - 1);
    final LookPoint chosen = widget.points[index];
    final double photo = s(268);
    final double strip = s(70);

    return ScrollReveal(
      builder: (BuildContext context, Animation<double> reveal) =>
          StitchedCard(
        progress: reveal,
        radius: s(22),
        stitches: true,
        shadow: true,
        child: SizedBox(
          height: photo + strip,
          child: LayoutBuilder(
            builder: (BuildContext context, BoxConstraints box) => Stack(
              children: <Widget>[
                Positioned(
                  left: 0,
                  right: 0,
                  top: 0,
                  height: photo,
                  child: ClipRect(
                    child: ScaleTransition(
                      scale: reveal.drive(Tween<double>(begin: 1.16, end: 1)),
                      child: Image(
                        image: widget.image,
                        fit: BoxFit.fill,
                        filterQuality: FilterQuality.medium,
                        excludeFromSemantics: true,
                      ),
                    ),
                  ),
                ),
                Positioned.fill(
                  child: IgnorePointer(
                    child: CustomPaint(
                      painter: _TiePainter(
                        progress: _tie,
                        from: Offset(
                          chosen.position.dx * box.maxWidth,
                          chosen.position.dy * photo,
                        ),
                        to: Offset(s(40), photo + strip * .18),
                      ),
                    ),
                  ),
                ),
                for (int i = 0; i < widget.points.length; i++)
                  Positioned(
                    left: widget.points[i].position.dx * box.maxWidth - 22,
                    top: widget.points[i].position.dy * photo - 22,
                    child: _Pin(
                      pulse: _pulse,
                      selected: i == index,
                      label: widget.points[i].product.name,
                      onTap: () => _select(i),
                    ),
                  ),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  height: strip,
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 420),
                    switchInCurve: Curves.easeOutCubic,
                    transitionBuilder:
                        (Widget child, Animation<double> animation) =>
                            FadeTransition(
                      opacity: animation,
                      child: SlideTransition(
                        position: animation.drive(
                          Tween<Offset>(
                            begin: const Offset(0, .3),
                            end: Offset.zero,
                          ),
                        ),
                        child: child,
                      ),
                    ),
                    child: _LookStrip(
                      key: ValueKey<String>(chosen.product.id),
                      product: chosen.product,
                      onTap: () => widget.onProduct(chosen.product, null),
                      onAddToCart: widget.onAddToCart,
                    ),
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

class _Pin extends StatelessWidget {
  const _Pin({
    required this.pulse,
    required this.selected,
    required this.label,
    required this.onTap,
  });

  final Animation<double> pulse;
  final bool selected;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        selected: selected,
        label: 'Show $label',
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          onEnter: (_) => onTap(),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onTap,
            child: SizedBox.square(
              dimension: 44,
              child: Stack(
                alignment: Alignment.center,
                children: <Widget>[
                  AnimatedBuilder(
                    animation: pulse,
                    builder: (BuildContext context, Widget? child) =>
                        Container(
                      width: 14 + 26 * pulse.value,
                      height: 14 + 26 * pulse.value,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: const Color(0xFFFFE3B0)
                            .withAlpha((110 * (1 - pulse.value)).round()),
                        border: Border.all(
                          color: LuxeColors.goldWhite
                              .withAlpha((220 * (1 - pulse.value)).round()),
                        ),
                      ),
                    ),
                  ),
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 320),
                    curve: Curves.easeOutBack,
                    width: selected ? 20 : 13,
                    height: selected ? 20 : 13,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: <Color>[
                          LuxeColors.goldLight,
                          LuxeColors.goldDeep,
                        ],
                      ),
                      border: Border.all(
                        color: LuxeColors.goldWhite,
                        width: 2,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
}

class _TiePainter extends CustomPainter {
  _TiePainter({required this.progress, required this.from, required this.to})
      : super(repaint: progress);

  final Animation<double> progress;
  final Offset from;
  final Offset to;

  @override
  void paint(Canvas canvas, Size size) {
    final double t = Curves.easeInOutCubic.transform(progress.value);
    if (t <= 0) return;
    final ui.PathMetric thread = (Path()
          ..moveTo(from.dx, from.dy)
          ..cubicTo(
            from.dx - size.width * .22,
            from.dy + (to.dy - from.dy) * .1,
            to.dx + size.width * .24,
            to.dy - (to.dy - from.dy) * .1,
            to.dx,
            to.dy,
          ))
        .computeMetrics()
        .first;
    // A long stroke, a breath, then a short one.
    final Paint gold = goldLinePaint(Offset.zero & size);
    final double length = thread.length;
    for (final List<double> part in const <List<double>>[
      <double>[.03, .7],
      <double>[.73, .86],
      <double>[.89, .97],
    ]) {
      final double to = math.min(part[1], t);
      if (to <= part[0]) continue;
      drawGoldLine(
        canvas,
        thread,
        length * part[0],
        length * to,
        width: 1.7,
        paint: gold,
      );
    }
    final ui.Tangent? tip = thread.getTangentForOffset(thread.length * t);
    if (tip != null && t < 1) paintSpark(canvas, tip.position, 7, .8);
  }

  @override
  bool shouldRepaint(_TiePainter old) =>
      old.from != from || old.to != to || old.progress != progress;
}

class _LookStrip extends StatelessWidget {
  const _LookStrip({
    super.key,
    required this.product,
    required this.onTap,
    required this.onAddToCart,
  });

  final HomeProduct product;
  final VoidCallback onTap;
  final AddToCart onAddToCart;

  @override
  Widget build(BuildContext context) {
    final HomeScale s = HomeScale.of(context);
    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: onTap,
        splashColor: const Color(0x33E4AB64),
        highlightColor: const Color(0x14E4AB64),
        child: Padding(
          padding: EdgeInsets.fromLTRB(s(14), s(8), s(14), s(12)),
          child: Row(
            children: <Widget>[
              Container(
                width: s(52),
                height: s(48),
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(s(12)),
                ),
                foregroundDecoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(s(12)),
                  border: Border.all(color: LuxeColors.gold),
                ),
                child: Image(
                  image: product.image,
                  fit: BoxFit.cover,
                  filterQuality: FilterQuality.medium,
                  excludeFromSemantics: true,
                ),
              ),
              SizedBox(width: s(11)),
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(product.name, style: LuxeText.body(s(13))),
                      SizedBox(height: s(2)),
                      Text(
                        product.price,
                        style: LuxeText.body(
                          s(14),
                          weight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(width: s(8)),
              Builder(
                builder: (BuildContext context) => GoldButton(
                  icon: Icons.add_shopping_cart_rounded,
                  semanticLabel: 'Add ${product.name} to cart',
                  width: s(50),
                  height: s(34),
                  onTap: () => onAddToCart(product, globalRectOf(context)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
