import 'package:flutter/material.dart';

import '../home/gold_threads.dart';
import '../home/home_models.dart';
import '../home/home_motion.dart';
import '../login/luxe_motion.dart';
import '../login/luxe_painters.dart';
import '../login/luxe_theme.dart';
import '../shop/luxe_chip.dart';

/// Small icon and name above a group of options.
class _OptionTitle extends StatelessWidget {
  const _OptionTitle({required this.icon, required this.text, this.value});

  final IconData icon;
  final String text;

  /// The chosen option, written beside the title.
  final String? value;

  @override
  Widget build(BuildContext context) {
    final HomeScale s = HomeScale.of(context);
    final String? value = this.value;
    return Row(
      children: <Widget>[
        Icon(icon, size: s(20), color: LuxeColors.icon),
        SizedBox(width: s(9)),
        Text(text, style: LuxeText.body(s(15))),
        if (value != null) ...<Widget>[
          SizedBox(width: s(9)),
          Flexible(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 320),
              child: Text(
                value,
                key: ValueKey<String>(value),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: LuxeText.body(s(12.5), color: LuxeColors.hint),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class SizePicker extends StatelessWidget {
  const SizePicker({
    super.key,
    required this.sizes,
    required this.selected,
    required this.onSelected,
  });

  final List<String> sizes;
  final String? selected;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final HomeScale s = HomeScale.of(context);
    return ScrollReveal(
      from: const Offset(-26, 0),
      builder: (BuildContext context, Animation<double> reveal) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const _OptionTitle(icon: Icons.checkroom_rounded, text: 'Size'),
          Padding(
            padding: EdgeInsets.fromLTRB(s(28), s(5), 0, s(6)),
            child: Wrap(
              spacing: s(9),
              runSpacing: s(8),
              children: <Widget>[
                for (final String size in sizes)
                  SizedBox(
                    height: s(32),
                    child: LuxeChip(
                      label: size,
                      width: s(50),
                      selected: size == selected,
                      onTap: () => onSelected(size),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class ColorPicker extends StatelessWidget {
  const ColorPicker({
    super.key,
    required this.colors,
    required this.selected,
    required this.onSelected,
  });

  final List<ProductColor> colors;
  final ProductColor? selected;
  final ValueChanged<ProductColor> onSelected;

  @override
  Widget build(BuildContext context) {
    final HomeScale s = HomeScale.of(context);
    return ScrollReveal(
      delay: 90,
      from: const Offset(-26, 0),
      builder: (BuildContext context, Animation<double> reveal) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _OptionTitle(
            icon: Icons.palette_rounded,
            text: 'Color',
            value: selected?.name,
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(s(26), 0, 0, s(2)),
            child: Wrap(
              children: <Widget>[
                for (final ProductColor color in colors)
                  _Swatch(
                    color: color,
                    selected: color == selected,
                    onTap: () => onSelected(color),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Round colour. A gold ring opens around the chosen one.
class _Swatch extends StatelessWidget {
  const _Swatch({
    required this.color,
    required this.selected,
    required this.onTap,
  });

  final ProductColor color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final HomeScale s = HomeScale.of(context);
    return Semantics(
      selected: selected,
      child: LuxePressable(
        onTap: onTap,
        shape: const CircleBorder(),
        semanticLabel: color.name,
        pressedScale: .86,
        builder: (BuildContext context, Widget ink) => SizedBox.square(
          dimension: s(40),
          child: Stack(
            alignment: Alignment.center,
            children: <Widget>[
              AnimatedContainer(
                duration: const Duration(milliseconds: 420),
                curve: Curves.easeOutBack,
                width: s(selected ? 33 : 25),
                height: s(selected ? 33 : 25),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: selected
                        ? LuxeColors.gold
                        : LuxeColors.gold.withAlpha(0),
                    width: 1.6,
                  ),
                ),
              ),
              Container(
                width: s(25),
                height: s(25),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: color.color,
                  border: Border.all(color: const Color(0x66C58B46)),
                  boxShadow: const <BoxShadow>[
                    BoxShadow(
                      color: Color(0x40925A30),
                      blurRadius: 5,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
              ),
              Positioned.fill(child: ink),
            ],
          ),
        ),
      ),
    );
  }
}

/// Minus, number and plus. The number rolls up or down.
class QuantityStepper extends StatefulWidget {
  const QuantityStepper({
    super.key,
    required this.value,
    required this.onChanged,
    required this.height,
    this.max = 20,
  });

  final int value;
  final ValueChanged<int> onChanged;
  final double height;
  final int max;

  @override
  State<QuantityStepper> createState() => _QuantityStepperState();
}

class _QuantityStepperState extends State<QuantityStepper> {
  bool _up = true;

  @override
  void didUpdateWidget(QuantityStepper old) {
    super.didUpdateWidget(old);
    if (old.value != widget.value) _up = widget.value > old.value;
  }

  Widget _button(IconData icon, String label, bool enabled, int step) =>
      Expanded(
        child: LuxePressable(
          onTap:
              enabled ? () => widget.onChanged(widget.value + step) : null,
          shape: const StadiumBorder(),
          semanticLabel: label,
          pressedScale: .82,
          builder: (BuildContext context, Widget ink) => Stack(
            fit: StackFit.expand,
            children: <Widget>[
              AnimatedOpacity(
                opacity: enabled ? 1 : .35,
                duration: const Duration(milliseconds: 240),
                child: Icon(
                  icon,
                  size: widget.height * .46,
                  color: LuxeColors.icon,
                ),
              ),
              ink,
            ],
          ),
        ),
      );

  @override
  Widget build(BuildContext context) => Container(
        height: widget.height,
        decoration: const ShapeDecoration(
          shape: StadiumBorder(),
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: <Color>[Color(0xFFFFF6EE), LuxeColors.fieldBottom],
          ),
          shadows: <BoxShadow>[
            BoxShadow(
              color: Color(0x33925A30),
              blurRadius: 8,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: CustomPaint(
          foregroundPainter: const GoldOutlinePainter(strokeWidth: 1.2),
          child: Row(
            children: <Widget>[
              _button(
                Icons.remove_rounded,
                'One less',
                widget.value > 1,
                -1,
              ),
              Semantics(
                label: 'Quantity',
                value: '${widget.value}',
                child: ExcludeSemantics(
                  child: ClipRect(
                    child: SizedBox(
                      width: widget.height * .8,
                      height: widget.height,
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 340),
                        switchInCurve: Curves.easeOutBack,
                        switchOutCurve: Curves.easeInOut,
                        transitionBuilder:
                            (Widget child, Animation<double> animation) {
                          final bool enters =
                              child.key == ValueKey<int>(widget.value);
                          return SlideTransition(
                            position: animation.drive(
                              Tween<Offset>(
                                begin: Offset(0, enters == _up ? 1 : -1),
                                end: Offset.zero,
                              ),
                            ),
                            child: child,
                          );
                        },
                        child: Center(
                          key: ValueKey<int>(widget.value),
                          child: FittedBox(
                            child: Text(
                              '${widget.value}',
                              style: LuxeText.body(widget.height * .42),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              _button(
                Icons.add_rounded,
                'One more',
                widget.value < widget.max,
                1,
              ),
            ],
          ),
        ),
      );
}

/// Shipping, payment and support, separated by fine lines.
class PromiseBar extends StatelessWidget {
  const PromiseBar({super.key});

  static const List<(IconData, String)> _items = <(IconData, String)>[
    (Icons.local_shipping_outlined, 'Free Shipping'),
    (Icons.verified_user_outlined, 'Secure Payment'),
    (Icons.headset_mic_outlined, '24/7 Support'),
  ];

  @override
  Widget build(BuildContext context) {
    final HomeScale s = HomeScale.of(context);
    return ScrollReveal(
      builder: (BuildContext context, Animation<double> reveal) =>
          StitchedCard(
        progress: reveal,
        radius: s(24),
        shadow: true,
        child: SizedBox(
          height: s(56),
          child: Row(
            children: <Widget>[
              for (int i = 0; i < _items.length; i++) ...<Widget>[
                if (i > 0)
                  ScaleTransition(
                    scale: reveal,
                    child: Container(
                      width: 1,
                      height: s(34),
                      color: LuxeColors.divider,
                    ),
                  ),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: s(6)),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Column(
                        children: <Widget>[
                          Icon(
                            _items[i].$1,
                            size: s(22),
                            color: LuxeColors.icon,
                          ),
                          SizedBox(height: s(3)),
                          Text(
                            _items[i].$2,
                            style: LuxeText.body(s(11)),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
