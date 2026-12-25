import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:s_fashion/screens/admin_login_screen.dart';
import 'package:s_fashion/screens/admin_product_screen.dart';
import 'package:s_fashion/screens/admin_screen.dart';
import 'package:s_fashion/services/luxe_auth.dart';
import 'package:s_fashion/services/luxe_shop.dart';
import 'package:s_fashion/widgets/shop/catalog_data.dart';

void main() {
  final LuxeShop shop = LuxeShop.instance;
  const LuxeUser manager = LuxeUser(
    id: 'admin',
    name: 'Store Manager',
    contact: 'admin',
    isAdmin: true,
    needsNewPassword: true,
  );

  Future<void> run(WidgetTester tester, Duration time) async {
    // The pages have endless animations, so pumpAndSettle cannot be used.
    const Duration frame = Duration(milliseconds: 50);
    for (Duration t = Duration.zero; t < time; t += frame) {
      await tester.pump(frame);
    }
  }

  Future<void> show(
    WidgetTester tester,
    Widget page,
    Size size, {
    double textScale = 1,
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await shop.enter(manager);
    await tester.pumpWidget(MaterialApp(home: page));
    await run(tester, const Duration(seconds: 5));
  }

  const Map<String, Widget> pages = <String, Widget>{
    'login': AdminLoginScreen(),
    'dashboard': AdminScreen(),
    'form': AdminProductScreen(product: Catalog.elegantDress),
  };

  pages.forEach((String name, Widget page) {
    for (final Size size in const <Size>[
      Size(320, 568),
      Size(393, 852),
      Size(820, 1180),
    ]) {
      testWidgets('$name has no errors on $size', (WidgetTester tester) async {
        for (final double textScale in <double>[1, 2]) {
          await show(tester, page, size, textScale: textScale);
          expect(tester.takeException(), isNull);
        }
      });
    }
  });

  testWidgets('a product is deleted after confirming',
      (WidgetTester tester) async {
    await show(tester, const AdminScreen(), const Size(393, 1500));
    final int before = shop.products.length;
    await tester.tap(find.bySemanticsLabel('Delete Vintage Dress').first);
    await run(tester, const Duration(milliseconds: 600));
    await tester.tap(find.text('Delete'));
    await run(tester, const Duration(seconds: 2));
    expect(shop.products.length, before - 1);
    expect(find.text('Vintage Dress'), findsNothing);
  });
}
