import 'package:flutter/material.dart';

import '../favorites/favorite_card.dart';
import '../home/gold_threads.dart';
import '../home/home_controls.dart';
import '../home/home_motion.dart';
import '../home/shop_sections.dart';
import '../login/luxe_theme.dart';
import '../product/product_options.dart';
import '../shop/fold_away.dart';
import '../shop/product_hero.dart';
import '../shop/rating_stars.dart';
import 'cart_models.dart';

/// A product of the cart. The basket button, or a swipe to the left, folds it
/// away before it is really removed.
class CartItemCard extends StatefulWidget {
  const CartItemCard({
    super.key,
    required this.line,
    required this.delay,
    required this.heroTag,
    required this.onTap,
    required this.onQuantity,
    required this.onChooseSize,
    required this.onRemove,
  });

  final CartLine line;
  final int delay;
  final Object heroTag;
  final VoidCallback onTap;
  final ValueChanged<int> onQuantity;
  final VoidCallback onChooseSize;
  final VoidCallback onRemove;

  @override
  State<CartItemCard> createState() => _CartItemCardState();
}

class _CartItemCardState extends State<CartItemCard> {
  bool _folded = false;

  @override
  Widget build(BuildContext context) {
    final HomeScale s = HomeScale.of(context);
    return FoldAway(
      folded: _folded,
      onFolded: widget.onRemove,
      child: Padding(
        padding: EdgeInsets.only(bottom: s(12)),
        child: Dismissible(
          key: ValueKey<String>('swipe ${widget.line.key}'),
          direction: DismissDirection.endToStart,
          onDismissed: (_) => widget.onRemove(),
          background: _SwipeBackground(radius: s(20)),
          child: _buildCard(s),
        ),
      ),
    );
  }

  Widget _buildCard(HomeScale s) {
    final CartLine line = widget.line;
    final String? discount = line.product.discount;
    final double photo = s(116);

    return SizedBox(
      width: double.infinity,
      height: s(124),
      child: ScrollReveal(
        delay: widget.delay,
        from: const Offset(46, 0),
        builder: (BuildContext context, Animation<double> reveal) => LuxeTilt(
          radius: s(20),
          maxTilt: .06,
          semanticLabel:
              '${line.product.name}, ${line.quantity} pieces, open the details',
          onTap: widget.onTap,
          foreground: Stack(
            children: <Widget>[
              if (discount != null)
                Positioned(
                  left: s(8),
                  top: s(8),
                  child: IgnorePointer(
                    child: DiscountSeal(
                      text: discount,
                      size: s(36),
                      reveal: reveal,
                    ),
                  ),
                ),
              Positioned(
                right: s(10),
                top: s(10),
                child: CreamButton(
                  onTap: () => setState(() => _folded = true),
                  semanticLabel: 'Remove ${line.product.name}',
                  width: s(32),
                  height: s(32),
                  child: Icon(
                    Icons.delete_outline_rounded,
                    size: s(18),
                    color: LuxeColors.icon,
                  ),
                ),
              ),
              Positioned(
                left: photo + s(16),
                right: s(10),
                bottom: s(10),
                height: s(32),
                child: Row(
                  children: <Widget>[
                    SizedBox(
                      width: s(102),
                      child: QuantityStepper(
                        value: line.quantity,
                        height: s(32),
                        max: CartLine.maxQuantity,
                        onChanged: widget.onQuantity,
                      ),
                    ),
                    SizedBox(width: s(8)),
                    if (line.product.sizes.isNotEmpty)
                      Flexible(
                        child: _SizePill(
                          line: line,
                          onTap: widget.onChooseSize,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
          builder: (BuildContext context, Animation<double> hover) =>
              StitchedCard(
            progress: reveal,
            radius: s(20),
            child: Row(
              children: <Widget>[
                Padding(
                  padding: EdgeInsets.all(s(5)),
                  child: ProductHero(
                    tag: widget.heroTag,
                    product: line.product,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(s(16)),
                      child: SizedBox(
                        width: photo - s(4),
                        height: double.infinity,
                        child: HoverPhoto(
                          image: line.product.image,
                          hover: hover,
                          alignment: Alignment.topCenter,
                        ),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(s(9), s(11), s(48), s(48)),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.topLeft,
                      child: _buildTexts(s, reveal),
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

  Widget _buildTexts(HomeScale s, Animation<double> reveal) {
    final CartLine line = widget.line;
    final String? oldPrice = line.product.oldPrice;
    final double? rating = line.product.rating;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(line.product.name, style: LuxeText.body(s(14))),
        SizedBox(height: s(3)),
        Row(
          children: <Widget>[
            Text(
              line.product.price,
              style: LuxeText.body(s(15), weight: FontWeight.w600),
            ),
            if (oldPrice != null) ...<Widget>[
              SizedBox(width: s(8)),
              Text(
                oldPrice,
                style: LuxeText.body(s(12.5), color: LuxeColors.hint)
                    .copyWith(decoration: TextDecoration.lineThrough),
              ),
            ],
          ],
        ),
        SizedBox(height: s(4)),
        if (rating != null)
          RatingStars(rating: rating, size: s(11.5), reveal: reveal)
        else if (line.color != null)
          Text(
            line.color!,
            style: LuxeText.body(s(11), color: LuxeColors.hint),
          ),
      ],
    );
  }
}

/// The chosen size, or an invitation to choose one.
class _SizePill extends StatelessWidget {
  const _SizePill({required this.line, required this.onTap});

  final CartLine line;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final HomeScale s = HomeScale.of(context);
    final bool missing = line.needsSize;
    final String text = missing
        ? 'Size?'
        : <String>[
            line.size!,
            if (line.color != null) line.color!,
          ].join(' · ');
    return CreamButton(
      onTap: onTap,
      semanticLabel: missing ? 'Choose the size' : 'Change the size, $text',
      height: s(28),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: s(10)),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(
                text,
                style: LuxeText.body(
                  s(11.5),
                  color: missing ? LuxeColors.error : LuxeColors.ink,
                  weight: missing ? FontWeight.w600 : FontWeight.w500,
                ),
              ),
              SizedBox(width: s(2)),
              Icon(
                Icons.expand_more_rounded,
                size: s(14),
                color: LuxeColors.icon,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SwipeBackground extends StatelessWidget {
  const _SwipeBackground({required this.radius});

  final double radius;

  @override
  Widget build(BuildContext context) {
    final HomeScale s = HomeScale.of(context);
    return Container(
      alignment: Alignment.centerRight,
      padding: EdgeInsets.only(right: s(26)),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        gradient: const LinearGradient(
          colors: <Color>[LuxeColors.fieldBottom, LuxeColors.buttonLight],
        ),
      ),
      child: Icon(
        Icons.delete_outline_rounded,
        size: s(26),
        color: LuxeColors.goldWhite,
      ),
    );
  }
}
