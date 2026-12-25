// Shows the cart alone, with three products:
//   flutter run -t lib/cart_preview.dart
import 'package:flutter/material.dart';

import 'screens/luxe_cart_screen.dart';
import 'services/luxe_shop.dart';
import 'widgets/shop/catalog_data.dart';

void main() {
  LuxeShop.instance
    ..addToCart(Catalog.elegantDress, size: 'M', color: 'Cream')
    ..addToCart(Catalog.chicBlouse)
    ..addToCart(Catalog.vintageDress, size: 'L', color: 'Burgundy');
  runApp(
    const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: LuxeCartScreen(),
    ),
  );
}
