import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../services/luxe_shop.dart';
import '../widgets/home/home_models.dart';
import '../widgets/product/luxe_product_view.dart';
import 'luxe_navigation.dart';

/// Details of a product, fed by [LuxeShop].
class LuxeProductScreen extends StatelessWidget {
  const LuxeProductScreen({super.key, required this.product, this.heroTag});

  final HomeProduct product;

  /// The same tag as the photo of the card that was tapped.
  final Object? heroTag;

  /// Copies the text; to open the share sheet of the phone, call the
  /// `share_plus` package here instead.
  Future<void> _share(BuildContext context) async {
    await Clipboard.setData(
      ClipboardData(text: '${product.name}, ${product.price} at S FASHION'),
    );
    if (context.mounted) {
      showLuxeMessage(context, 'Copied. Paste it to share it.');
    }
  }

  /// The same category first, then the rest of the shop.
  List<HomeProduct> _related() {
    final Iterable<HomeProduct> others = LuxeShop.instance.products
        .where((HomeProduct other) => other.id != product.id);
    return <HomeProduct>[
      ...others.where((HomeProduct p) => p.category == product.category),
      ...others.where((HomeProduct p) => p.category != product.category),
    ].take(6).toList(growable: false);
  }

  @override
  Widget build(BuildContext context) {
    final LuxeShop shop = LuxeShop.instance;
    return ListenableBuilder(
      listenable: shop,
      builder: (BuildContext context, Widget? child) => LuxeProductView(
        product: product,
        heroTag: heroTag,
        related: _related(),
        favorites: shop.favoriteIds,
        cartCount: shop.cartCount,
        onBack: () => Navigator.maybePop(context),
        onShare: () => _share(context),
        onCart: () => openLuxeTab(context, from: 1, to: 3),
        onProduct: (HomeProduct other, Object? tag) =>
            openProduct(context, other, tag),
        onToggleFavorite: shop.toggleFavorite,
        onAddToCart: shop.addToCart,
      ),
    );
  }
}
