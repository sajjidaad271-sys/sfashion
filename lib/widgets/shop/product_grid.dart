import 'package:flutter/material.dart';

import '../favorites/favorite_card.dart';
import '../home/home_models.dart';
import '../home/home_motion.dart';
import '../home/shop_sections.dart';

/// Two columns whose cards glide to their new place when a product is removed,
/// a filter is chosen or the order changes.
class ProductGrid extends StatefulWidget {
  const ProductGrid({
    super.key,
    required this.products,
    required this.isShown,
    required this.onProduct,
    required this.onHeart,
    required this.onAddToCart,
    this.favorites,
    this.leaveOnHeart = false,
  });

  final List<HomeProduct> products;
  final bool Function(HomeProduct product) isShown;
  final OpenProduct onProduct;
  final ValueChanged<HomeProduct> onHeart;
  final AddToCart onAddToCart;

  /// Ids with a full heart; null when all of them are favorites.
  final Set<String>? favorites;

  /// True when a card disappears once its heart is pressed.
  final bool leaveOnHeart;

  @override
  State<ProductGrid> createState() => _ProductGridState();
}

class _ProductGridState extends State<ProductGrid> {
  static const Duration _leave = Duration(milliseconds: 380);

  /// Keeps the photo flights of this grid apart from other pages.
  final Object _scope = Object();

  /// Products shrinking away before they are really removed.
  final Set<String> _leaving = <String>{};
  final Map<String, int> _slots = <String, int>{};

  Future<void> _heart(HomeProduct product) async {
    if (!widget.leaveOnHeart) {
      widget.onHeart(product);
      return;
    }
    if (!_leaving.add(product.id)) return;
    setState(() {});
    await Future<void>.delayed(_leave);
    if (!mounted) return;
    _leaving.remove(product.id);
    _slots.remove(product.id);
    widget.onHeart(product);
  }

  @override
  Widget build(BuildContext context) {
    final HomeScale s = HomeScale.of(context);
    final double gap = s(11);
    final double height = s(224);

    int next = 0;
    for (final HomeProduct product in widget.products) {
      if (widget.isShown(product)) _slots[product.id] = next++;
    }
    final int rows = (next + 1) ~/ 2;

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints box) {
        final double width = (box.maxWidth - gap) / 2;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 520),
          curve: Curves.easeInOutCubic,
          height: rows == 0 ? 0 : rows * height + (rows - 1) * gap,
          child: Stack(
            clipBehavior: Clip.none,
            children: <Widget>[
              for (final HomeProduct product in widget.products)
                _buildCard(product, width, height, gap),
            ],
          ),
        );
      },
    );
  }

  Widget _buildCard(
    HomeProduct product,
    double width,
    double height,
    double gap,
  ) {
    final int slot = _slots[product.id] ?? 0;
    final bool visible =
        widget.isShown(product) && !_leaving.contains(product.id);
    return AnimatedPositioned(
      key: ValueKey<String>(product.id),
      duration: const Duration(milliseconds: 520),
      curve: Curves.easeInOutCubic,
      left: (slot % 2) * (width + gap),
      top: (slot ~/ 2) * (height + gap),
      width: width,
      height: height,
      child: IgnorePointer(
        ignoring: !visible,
        child: ExcludeSemantics(
          excluding: !visible,
          child: AnimatedOpacity(
            opacity: visible ? 1 : 0,
            duration: _leave,
            child: AnimatedRotation(
              turns: visible ? 0 : (slot.isEven ? -.025 : .025),
              duration: _leave,
              curve: Curves.easeInOut,
              child: AnimatedScale(
                scale: visible ? 1 : .6,
                duration: _leave,
                curve: Curves.easeInOut,
                child: FavoriteCard(
                  product: product,
                  height: height,
                  delay: slot % 2 * 130,
                  favorite: widget.favorites?.contains(product.id) ?? true,
                  heroTag: (_scope, product.id),
                  onTap: () =>
                      widget.onProduct(product, (_scope, product.id)),
                  onHeart: () => _heart(product),
                  onAddToCart: widget.onAddToCart,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
