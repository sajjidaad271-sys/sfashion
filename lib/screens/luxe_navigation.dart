import 'package:flutter/material.dart';
import 'package:s_fashion/widgets/home/gold_threads.dart';
import 'package:s_fashion/widgets/home/home_models.dart';
import 'package:s_fashion/widgets/login/luxe_theme.dart';

import 'luxe_account_screen.dart';
import 'luxe_cart_screen.dart';
import 'luxe_categories_screen.dart';
import 'luxe_favorites_screen.dart';
import 'luxe_product_screen.dart';

/// Moves between the tabs of the bottom bar:
/// 0 Home, 1 Categories, 2 Favorites, 3 Cart, 4 Account.
///
/// Home stays below the other tabs, so going back always returns to it.
/// [category] and [search] are only used by the categories.
void openLuxeTab(
  BuildContext context, {
  required int from,
  required int to,
  String? category,
  bool search = false,
}) {
  if (from == to) return;
  if (to == 0) {
    Navigator.maybePop(context);
    return;
  }

  final Widget page = switch (to) {
    1 => LuxeCategoriesScreen(category: category, search: search),
    2 => const LuxeFavoritesScreen(),
    3 => const LuxeCartScreen(),
    _ => const LuxeAccountScreen(),
  };
  final GoldLineRoute<void> route = GoldLineRoute<void>(builder: (_) => page);
  if (from == 0) {
    Navigator.push(context, route);
  } else {
    Navigator.pushReplacement(context, route);
  }
}

/// Opens the details of a product, above the current page.
void openProduct(BuildContext context, HomeProduct product, Object? heroTag) {
  Navigator.push(
    context,
    GoldLineRoute<void>(
      builder: (_) => LuxeProductScreen(product: product, heroTag: heroTag),
    ),
  );
}

/// Brown message above the bottom bar.
void showLuxeMessage(
  BuildContext context,
  String message, {
  String? actionLabel,
  VoidCallback? onAction,
}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 3),
        margin: const EdgeInsets.fromLTRB(20, 0, 20, 110),
        backgroundColor: LuxeColors.script,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: LuxeColors.gold),
        ),
        content: Text(
          message,
          style: LuxeText.body(14, color: LuxeColors.goldWhite),
        ),
        action: actionLabel == null || onAction == null
            ? null
            : SnackBarAction(
                label: actionLabel,
                textColor: LuxeColors.goldLight,
                onPressed: onAction,
              ),
      ),
    );
}
