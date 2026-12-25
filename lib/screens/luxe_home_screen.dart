import 'package:flutter/material.dart';

import '../services/luxe_shop.dart';
import '../widgets/home/home_models.dart';
import '../widgets/home/luxe_home_view.dart';
import 'luxe_navigation.dart';

/// Home page of the shop. The user, favorites and cart come from [LuxeShop].
class LuxeHomeScreen extends StatefulWidget {
  const LuxeHomeScreen({super.key});

  @override
  State<LuxeHomeScreen> createState() => _LuxeHomeScreenState();
}

class _LuxeHomeScreenState extends State<LuxeHomeScreen> {
  // TODO: give the real end of your offer, or null to hide the countdown.
  final DateTime _offerEndsAt =
      DateTime.now().add(const Duration(days: 2, hours: 14));
  final LuxeShop _shop = LuxeShop.instance;

  void _soon(String page) =>
      showLuxeMessage(context, '$page is not connected yet');

  void _categories({String? category, bool search = false}) => openLuxeTab(
        context,
        from: 0,
        to: 1,
        category: category,
        search: search,
      );

  @override
  Widget build(BuildContext context) {
    // TODO: replace each _soon with the page of your project.
    return ListenableBuilder(
      listenable: _shop,
      builder: (BuildContext context, Widget? child) => LuxeHomeView(
        content: HomeContent.of(_shop.products, offerEndsAt: _offerEndsAt),
        cartCount: _shop.cartCount,
        favorites: _shop.favoriteIds,
        actions: HomeActions(
          onSearch: () => _categories(search: true),
          onFilter: _categories,
          onNotifications: () => _soon('Notifications'),
          onCart: () => openLuxeTab(this.context, from: 0, to: 3),
          onSlide: (HomeSlide slide) =>
              _categories(category: slide.category),
          onCategory: (HomeCategory category) => _categories(
            category: category.name == 'Clothes' ? 'Dresses' : category.name,
          ),
          onAllCategories: _categories,
          onProduct: (HomeProduct product, Object? heroTag) =>
              openProduct(this.context, product, heroTag),
          onAllProducts: _categories,
          onOffers: _categories,
          onAddToCart: _shop.addToCart,
          onToggleFavorite: _shop.toggleFavorite,
          onTab: (int tab) => openLuxeTab(this.context, from: 0, to: tab),
        ),
      ),
    );
  }
}
