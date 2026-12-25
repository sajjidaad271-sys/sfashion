// Shows the page of a product alone:
//   flutter run -t lib/product_preview.dart
import 'package:flutter/material.dart';

import 'screens/luxe_product_screen.dart';
import 'widgets/shop/catalog_data.dart';

void main() => runApp(
      const MaterialApp(
        debugShowCheckedModeBanner: false,
        home: LuxeProductScreen(product: Catalog.elegantDress),
      ),
    );
