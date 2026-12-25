import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../home/gold_threads.dart';
import '../home/home_controls.dart';
import '../home/home_models.dart';
import '../home/home_motion.dart';
import '../home/shop_sections.dart';
import '../login/luxe_theme.dart';
import '../shop/product_hero.dart';
import '../shop/rating_stars.dart';

/// Large product card, with rating, prices and a wide cart button.
class FavoriteCard extends StatelessWidget {
  const FavoriteCard({
    super.key,
    required this.product,
    required this.height,
    required this.delay,
    required this.onTap,
    required this.onHeart,
    required this.onAddToCart,
    this.favorite = true,
    this.heroTag,
  });

  final HomeProduct product;
  final double height;
  final int delay;
  final VoidCallback onTap;
  final VoidCallback onHeart;
  final AddToCart onAddToCart;
  final bool favorite;

  /// Lets the photo travel to the page of the product.
  final Object? heroTag;

  @override
  Widget build(BuildContext context) {
    final HomeScale s = HomeScale.of(context);
    final String? discount = product.discount;

    return SizedBox(
      height: height,
      child: ScrollReveal(
        delay: delay,
        builder: (BuildContext context, Animation<double> reveal) => LuxeTilt(
          radius: s(20),
          semanticLabel: '${product.name}, ${product.price}',
          onTap: onTap,
          foreground: Stack(
            children: <Widget>[
              if (discount != null)
                Positioned(
                  left: s(8),
                  top: s(8),
                  child: IgnorePointer(
                    child: DiscountSeal(
                      text: discount,
                      size: s(37),
                      reveal: reveal,
                    ),
                  ),
                ),
              Positioned(
                right: 0,
                top: 0,
                child: SizedBox.square(
                  dimension: s(44),
                  child: Stack(
                    alignment: Alignment.center,
                    children: <Widget>[
                      IgnorePointer(
                        child: Container(
                          width: s(29),
                          height: s(29),
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: Color(0xE6FFF3E6),
                          ),
                        ),
                      ),
                      FavoriteButton(
                        active: favorite,
                        productName: product.name,
                        size: s(18),
                        onTap: onHeart,
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                left: s(20),
                right: s(20),
                bottom: s(9),
                child: Builder(
                  builder: (BuildContext context) => GoldButton(
                    label: 'Add to Cart',
                    leading: Icons.shopping_cart_outlined,
                    semanticLabel: 'Add ${product.name} to cart',
                    height: s(27),
                    onTap: () => onAddToCart(product, globalRectOf(context)),
                  ),
                ),
              ),
            ],
          ),
          builder: (BuildContext context, Animation<double> hover) =>
              StitchedCard(
            progress: reveal,
            radius: s(20),
            child: Column(
              children: <Widget>[
                Expanded(
                  child: SizedBox(
                    width: double.infinity,
                    child: ProductHero(
                      tag: heroTag,
                      product: product,
                      child: HoverPhoto(
                        image: product.image,
                        hover: hover,
                        alignment: Alignment.topCenter,
                      ),
                    ),
                  ),
                ),
                SizedBox(
                  height: s(94),
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(s(8), s(5), s(8), s(39)),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: _buildDetails(s, reveal),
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

  Widget _buildDetails(HomeScale s, Animation<double> reveal) {
    final String? oldPrice = product.oldPrice;
    final double? rating = product.rating;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Text(product.name, style: LuxeText.body(s(11.5))),
        SizedBox(height: s(1)),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(
              product.price,
              style: LuxeText.body(s(13), weight: FontWeight.w600),
            ),
            if (oldPrice != null) ...<Widget>[
              SizedBox(width: s(7)),
              Text(
                oldPrice,
                style: LuxeText.body(s(11.5), color: LuxeColors.hint)
                    .copyWith(decoration: TextDecoration.lineThrough),
              ),
            ],
          ],
        ),
        if (rating != null) ...<Widget>[
          SizedBox(height: s(1)),
          RatingStars(rating: rating, size: s(11), reveal: reveal),
        ],
      ],
    );
  }
}

/// Scalloped brown seal with the discount. It spins in when it appears.
class DiscountSeal extends StatelessWidget {
  const DiscountSeal({
    super.key,
    required this.text,
    required this.size,
    required this.reveal,
  });

  final String text;
  final double size;
  final Animation<double> reveal;

  @override
  Widget build(BuildContext context) => SizedBox.square(
        dimension: size,
        child: Stack(
          alignment: Alignment.center,
          children: <Widget>[
            Positioned.fill(
              child: CustomPaint(painter: _SealPainter(reveal)),
            ),
            FadeTransition(
              opacity: reveal,
              child: Padding(
                padding: EdgeInsets.all(size * .12),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    text,
                    style: LuxeText.body(
                      size * .3,
                      color: LuxeColors.goldWhite,
                      weight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      );
}

class _SealPainter extends CustomPainter {
  _SealPainter(this.reveal) : super(repaint: reveal);

  final Animation<double> reveal;

  @override
  void paint(Canvas canvas, Size size) {
    final double t = reveal.value;
    if (t <= 0) return;
    final Offset c = size.center(Offset.zero);
    final double r = size.width / 2 * (.5 + .5 * t);
    final Path edge = Path();
    const int steps = 120;
    for (int i = 0; i <= steps; i++) {
      final double angle = i / steps * math.pi * 2;
      final double reach = r * (.94 + .06 * math.cos(angle * 14));
      final double turn = angle + 2.4 * (1 - t);
      final Offset p = c + Offset(math.cos(turn), math.sin(turn)) * reach;
      i == 0 ? edge.moveTo(p.dx, p.dy) : edge.lineTo(p.dx, p.dy);
    }
    edge.close();
    canvas
      ..drawPath(
        edge,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: <Color>[LuxeColors.buttonLight, LuxeColors.buttonMid],
          ).createShader(Offset.zero & size),
      )
      ..drawCircle(
        c,
        r * .8,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = .8
          ..color = LuxeColors.goldBright,
      );
  }

  @override
  bool shouldRepaint(_SealPainter old) => old.reveal != reveal;
}
