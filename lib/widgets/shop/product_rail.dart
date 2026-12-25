import 'package:flutter/material.dart';

import '../home/home_models.dart';
import '../home/home_motion.dart';
import '../home/shop_sections.dart';

/// Horizontal list of small product cards.
class ProductRail extends StatefulWidget {
  const ProductRail({
    super.key,
    required this.products,
    required this.favorites,
    required this.onProduct,
    required this.onToggleFavorite,
    required this.onAddToCart,
  });

  final List<HomeProduct> products;
  final Set<String> favorites;
  final OpenProduct onProduct;
  final ValueChanged<HomeProduct> onToggleFavorite;
  final AddToCart onAddToCart;

  @override
  State<ProductRail> createState() => _ProductRailState();
}

class _ProductRailState extends State<ProductRail> {
  /// Keeps the photo flights of this list apart from other pages.
  final Object _scope = Object();

  @override
  Widget build(BuildContext context) {
    final HomeScale s = HomeScale.of(context);
    return SizedBox(
      height: s(172),
      child: DragWithMouse(
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          clipBehavior: Clip.none,
          physics: const BouncingScrollPhysics(),
          padding: EdgeInsets.symmetric(horizontal: s(16)),
          itemCount: widget.products.length,
          separatorBuilder: (_, __) => SizedBox(width: s(10)),
          itemBuilder: (BuildContext context, int index) {
            final HomeProduct product = widget.products[index];
            final Object tag = (_scope, product.id);
            return SizedBox(
              width: s(142),
              child: Align(
                alignment: Alignment.topCenter,
                child: ProductCard(
                  product: product,
                  heroTag: tag,
                  photoHeight: s(110),
                  delay: (index * 110).clamp(0, 330),
                  favorite: widget.favorites.contains(product.id),
                  onTap: () => widget.onProduct(product, tag),
                  onToggleFavorite: () => widget.onToggleFavorite(product),
                  onAddToCart: widget.onAddToCart,
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
