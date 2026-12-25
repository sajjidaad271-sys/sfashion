import 'package:flutter_test/flutter_test.dart';

import 'package:s_fashion/services/luxe_shop.dart';
import 'package:s_fashion/widgets/shop/catalog_data.dart';

void main() {
  final LuxeShop shop = LuxeShop.instance;

  setUp(() async {
    await shop.leave();

    shop
      ..addToCart(
        Catalog.elegantDress,
        size: 'M',
        color: 'Cream',
      )
      ..addToCart(Catalog.chicBlouse)
      ..addToCart(
        Catalog.vintageDress,
        size: 'L',
      );
  });

  group('S Fashion Cart Tests', () {
    test('products are added to cart', () {
      expect(shop.cart.length, 3);
    });

    test('cart count is correct', () {
      expect(shop.cartCount, 3);
    });

    test('a product is removed from cart', () {
      final line = shop.cart.first;

      shop.removeLine(line);

      expect(shop.cart.length, 2);
      expect(
        shop.cart.any(
          (item) => item.product.id == 'elegant_dress',
        ),
        false,
      );
    });

    test('a removed product can be restored', () {
      final line = shop.cart.first;

      final index = shop.removeLine(line);

      shop.restoreLine(line, index);

      expect(shop.cart.length, 3);
      expect(
        shop.cart.first.product.id,
        'elegant_dress',
      );
    });

    test('changing product size works', () {
      final line = shop.cart.first;

      shop.setSize(line, 'S');

      expect(shop.cart.first.size, 'S');
    });

    test('adding same product with same options increases quantity', () {
      shop.addToCart(
        Catalog.elegantDress,
        size: 'M',
        color: 'Cream',
      );

      expect(shop.cart.first.quantity, 2);
    });

    test('favorites can be toggled', () {
      final product = Catalog.elegantDress;

      shop.toggleFavorite(product);

      expect(
        shop.favoriteIds.contains(product.id),
        false,
      );
    });
  });
}
