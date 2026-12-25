import 'package:flutter/material.dart';

import '../services/luxe_shop.dart';
import '../widgets/categories/luxe_categories_view.dart';
import '../widgets/home/home_models.dart';
import 'luxe_navigation.dart';

/// Categories page, fed by [LuxeShop].
class LuxeCategoriesScreen extends StatelessWidget {
  const LuxeCategoriesScreen({super.key, this.category, this.search = false});

  /// Category chosen at first, for example `Bags`.
  final String? category;

  /// Opens the page with the search field ready.
  final bool search;

  @override
  Widget build(BuildContext context) {
    final LuxeShop shop = LuxeShop.instance;
    return ListenableBuilder(
      listenable: shop,
      builder: (BuildContext context, Widget? child) => LuxeCategoriesView(
        products: shop.products,
        favorites: shop.favoriteIds,
        cartCount: shop.cartCount,
        category: category,
        search: search,
        onProduct: (HomeProduct product, Object? heroTag) =>
            openProduct(context, product, heroTag),
        onToggleFavorite: shop.toggleFavorite,
        onAddToCart: shop.addToCart,
        onTab: (int tab) => openLuxeTab(context, from: 1, to: tab),
      ),
    );
  }
}
