import 'package:flutter/material.dart';

import '../home/gold_threads.dart';
import '../home/home_motion.dart';
import '../home/script_text.dart';
import '../login/luxe_theme.dart';
import '../shop/money.dart';
import 'cart_models.dart';

/// An amount that counts up or down to its new value.
class RollingAmount extends StatelessWidget {
  const RollingAmount({super.key, required this.cents, required this.style});

  final int cents;
  final TextStyle style;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
        tween: Tween<double>(end: cents.toDouble()),
        duration: const Duration(milliseconds: 620),
        curve: Curves.easeOutCubic,
        builder: (BuildContext context, double value, Widget? child) => Text(
          formatCents(value.round(), exact: true),
          style: style.copyWith(
            fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
          ),
        ),
      );
}

/// Subtotal, discount, shipping and total.
class OrderSummary extends StatelessWidget {
  const OrderSummary({super.key, required this.totals});

  final CartTotals totals;

  @override
  Widget build(BuildContext context) {
    final HomeScale s = HomeScale.of(context);
    return ScrollReveal(
      builder: (BuildContext context, Animation<double> reveal) =>
          StitchedCard(
        progress: reveal,
        radius: s(22),
        stitches: true,
        shadow: true,
        child: Padding(
          padding: EdgeInsets.fromLTRB(s(22), s(15), s(22), s(10)),
          child: Column(
            children: <Widget>[
              _SummaryLine(
                icon: Icons.sell_rounded,
                label: 'Subtotal',
                value: RollingAmount(
                  cents: totals.subtotal,
                  style: LuxeText.body(s(14.5), weight: FontWeight.w600),
                ),
              ),
              AnimatedSize(
                duration: const Duration(milliseconds: 320),
                curve: Curves.easeInOutCubic,
                child: totals.discount == 0
                    ? const SizedBox(width: double.infinity)
                    : _SummaryLine(
                        icon: Icons.percent_rounded,
                        label: 'Discount',
                        value: RollingAmount(
                          cents: -totals.discount,
                          style: LuxeText.body(s(14.5)),
                        ),
                      ),
              ),
              _SummaryLine(
                icon: Icons.local_shipping_rounded,
                label: 'Shipping',
                value: Text('Free', style: LuxeText.body(s(14.5))),
              ),
              Padding(
                padding: EdgeInsets.symmetric(vertical: s(5)),
                child: ScaleTransition(
                  scale: reveal,
                  child: const Divider(
                    height: 1,
                    thickness: 1,
                    color: LuxeColors.divider,
                  ),
                ),
              ),
              SizedBox(
                height: s(42),
                child: Row(
                  children: <Widget>[
                    WrittenOnReveal(
                      text: 'Total',
                      size: s(30),
                      reveal: reveal,
                    ),
                    SizedBox(width: s(10)),
                    Expanded(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerRight,
                        child: RollingAmount(
                          cents: totals.total,
                          style:
                              LuxeText.body(s(23), weight: FontWeight.w600),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SummaryLine extends StatelessWidget {
  const _SummaryLine({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final Widget value;

  @override
  Widget build(BuildContext context) {
    final HomeScale s = HomeScale.of(context);
    return SizedBox(
      height: s(24),
      child: Row(
        children: <Widget>[
          Icon(icon, size: s(17), color: LuxeColors.buttonLight),
          SizedBox(width: s(10)),
          Expanded(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: LuxeText.body(s(14)),
            ),
          ),
          value,
        ],
      ),
    );
  }
}
