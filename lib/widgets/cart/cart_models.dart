import 'package:flutter/foundation.dart';

import '../home/home_models.dart';

/// A product in the cart, with the chosen options.
@immutable
class CartLine {
  const CartLine({
    required this.product,
    required this.quantity,
    this.size,
    this.color,
  });

  static const int maxQuantity = 20;

  final HomeProduct product;
  final int quantity;

  /// Null when the product was added from a card, without choosing.
  final String? size;
  final String? color;

  /// Different for each product and each choice of options.
  String get key => '${product.id}|${size ?? ''}|${color ?? ''}';

  bool get needsSize => size == null && product.sizes.isNotEmpty;

  int get cents => product.cents * quantity;

  /// The price before the discounts.
  int get fullCents => (product.oldCents ?? product.cents) * quantity;

  CartLine copyWith({int? quantity, String? size}) => CartLine(
        product: product,
        quantity: quantity ?? this.quantity,
        size: size ?? this.size,
        color: color,
      );
}

/// The amounts at the end of the cart.
@immutable
class CartTotals {
  const CartTotals({required this.subtotal, required this.discount});

  factory CartTotals.of(List<CartLine> lines) {
    int full = 0;
    int now = 0;
    for (final CartLine line in lines) {
      full += line.fullCents;
      now += line.cents;
    }
    return CartTotals(subtotal: full, discount: full - now);
  }

  /// Sum of the prices before the discounts.
  final int subtotal;

  /// What the reduced prices save.
  final int discount;

  int get total => subtotal - discount;
}
