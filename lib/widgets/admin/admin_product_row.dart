import 'package:flutter/material.dart';

import '../home/gold_threads.dart';
import '../home/home_controls.dart';
import '../home/home_models.dart';
import '../home/home_motion.dart';
import '../home/script_text.dart';
import '../login/luxe_theme.dart';

/// A product of the dashboard, with its edit and delete buttons.
class AdminProductRow extends StatelessWidget {
  const AdminProductRow({
    super.key,
    required this.product,
    required this.delay,
    required this.onEdit,
    required this.onDelete,
  });

  final HomeProduct product;
  final int delay;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final HomeScale s = HomeScale.of(context);
    final String? oldPrice = product.oldPrice;

    Widget button(IconData icon, String label, VoidCallback onTap) =>
        CreamButton(
          onTap: onTap,
          semanticLabel: '$label ${product.name}',
          width: s(34),
          height: s(34),
          child: Icon(icon, size: s(18), color: LuxeColors.icon),
        );

    return Padding(
      padding: EdgeInsets.only(bottom: s(9)),
      child: SizedBox(
        width: double.infinity,
        height: s(74),
        child: ScrollReveal(
          delay: delay,
          from: const Offset(40, 0),
          builder: (BuildContext context, Animation<double> reveal) => LuxeTilt(
            radius: s(18),
            maxTilt: .05,
            semanticLabel: 'Edit ${product.name}, ${product.price}',
            onTap: onEdit,
            foreground: Align(
              alignment: Alignment.centerRight,
              child: Padding(
                padding: EdgeInsets.only(right: s(10)),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    button(Icons.edit_outlined, 'Edit', onEdit),
                    SizedBox(width: s(7)),
                    button(Icons.delete_outline_rounded, 'Delete', onDelete),
                  ],
                ),
              ),
            ),
            builder: (BuildContext context, Animation<double> hover) =>
                StitchedCard(
              progress: reveal,
              radius: s(18),
              child: Row(
                children: <Widget>[
                  Padding(
                    padding: EdgeInsets.all(s(5)),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(s(14)),
                      child: SizedBox(
                        width: s(64),
                        height: double.infinity,
                        child: ShimmerImage(
                          image: product.image,
                          alignment: Alignment.topCenter,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: s(7)),
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(right: s(92)),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              product.name,
                              style: LuxeText.body(s(13.5)),
                            ),
                            SizedBox(height: s(3)),
                            Row(
                              children: <Widget>[
                                Text(
                                  product.price,
                                  style: LuxeText.body(
                                    s(14),
                                    weight: FontWeight.w600,
                                  ),
                                ),
                                if (oldPrice != null) ...<Widget>[
                                  SizedBox(width: s(6)),
                                  Text(
                                    oldPrice,
                                    style: LuxeText.body(
                                      s(11.5),
                                      color: LuxeColors.hint,
                                    ).copyWith(
                                      decoration: TextDecoration.lineThrough,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                            SizedBox(height: s(3)),
                            Row(
                              children: <Widget>[
                                Text(
                                  product.category ?? '',
                                  style: LuxeText.body(
                                    s(11),
                                    color: LuxeColors.hint,
                                  ),
                                ),
                                if (product.featured) ...<Widget>[
                                  SizedBox(width: s(6)),
                                  Icon(
                                    Icons.home_rounded,
                                    size: s(13),
                                    color: LuxeColors.gold,
                                  ),
                                ],
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
