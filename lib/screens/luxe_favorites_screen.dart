import 'package:flutter/material.dart';

import '../services/luxe_shop.dart';
import '../widgets/favorites/luxe_favorites_view.dart';
import '../widgets/home/home_models.dart';
import 'luxe_navigation.dart';

/// Favorites page, fed by [LuxeShop].
class LuxeFavoritesScreen extends StatelessWidget {
  const LuxeFavoritesScreen({super.key});

  void _remove(BuildContext context, HomeProduct product) {
    final LuxeShop shop = LuxeShop.instance;
    final int index = shop.favorites.indexWhere(
      (HomeProduct other) => other.id == product.id,
    );
    if (index < 0) return;
    shop.toggleFavorite(product);
    showLuxeMessage(
      context,
      '${product.name} removed',
      actionLabel: 'Undo',
      onAction: () => shop.restoreFavorite(product, index),
    );
  }

  @override
  Widget build(BuildContext context) {
    final LuxeShop shop = LuxeShop.instance;
    return ListenableBuilder(
      listenable: shop,
      builder: (BuildContext context, Widget? child) => LuxeFavoritesView(
        favorites: shop.favorites,
        cartCount: shop.cartCount,
        onProduct: (HomeProduct product, Object? heroTag) =>
            openProduct(context, product, heroTag),
        onRemove: (HomeProduct product) => _remove(context, product),
        onAddToCart: shop.addToCart,
        onExplore: () => openLuxeTab(context, from: 2, to: 1),
        onTab: (int tab) => openLuxeTab(context, from: 2, to: tab),
      ),
    );
  }
}
