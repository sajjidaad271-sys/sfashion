import 'package:flutter/material.dart';

import '../services/luxe_shop.dart';
import '../widgets/cart/luxe_cart_view.dart';
import '../widgets/home/home_models.dart';
import 'luxe_navigation.dart';

/// Cart page, fed by [LuxeShop].
class LuxeCartScreen extends StatelessWidget {
  const LuxeCartScreen({super.key});

  void _remove(BuildContext context, CartLine line) {
    final LuxeShop shop = LuxeShop.instance;
    final int index = shop.removeLine(line);
    showLuxeMessage(
      context,
      '${line.product.name} removed',
      actionLabel: 'Undo',
      onAction: () => shop.restoreLine(line, index),
    );
  }

  /// Products that are not in the cart yet.
  List<HomeProduct> _suggestions(LuxeShop shop) {
    final Set<String> inCart = <String>{
      for (final CartLine line in shop.cart) line.product.id,
    };
    return shop.products
        .where((HomeProduct product) => !inCart.contains(product.id))
        .take(6)
        .toList(growable: false);
  }

  @override
  Widget build(BuildContext context) {
    final LuxeShop shop = LuxeShop.instance;
    return ListenableBuilder(
      listenable: shop,
      builder: (BuildContext context, Widget? child) => LuxeCartView(
        lines: shop.cart,
        suggestions: _suggestions(shop),
        favorites: shop.favoriteIds,
        onProduct: (HomeProduct product, Object? heroTag) =>
            openProduct(context, product, heroTag),
        onQuantity: shop.setQuantity,
        onSize: shop.setSize,
        onRemove: (CartLine line) => _remove(context, line),
        onAddToCart: shop.addToCart,
        onToggleFavorite: shop.toggleFavorite,
        // TODO: open your checkout page here, with shop.cart.
        onCheckout: () =>
            showLuxeMessage(context, 'Checkout is not connected yet'),
        onContinue: () => openLuxeTab(context, from: 3, to: 1),
        onTab: (int tab) => openLuxeTab(context, from: 3, to: tab),
      ),
    );
  }
}
