import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:s_fashion/screens/luxe_categories_screen.dart';
import 'package:s_fashion/screens/luxe_product_screen.dart';
import 'package:s_fashion/services/luxe_shop.dart';
import 'package:s_fashion/widgets/shop/catalog_data.dart';

void main() {
  final LuxeShop shop = LuxeShop.instance;
  setUp(shop.leave);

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
    await tester.pumpWidget(MaterialApp(home: page));
    await run(tester, const Duration(seconds: 5));
  }

  const Map<String, Widget> pages = <String, Widget>{
    'categories': LuxeCategoriesScreen(),
    'product': LuxeProductScreen(product: Catalog.elegantDress),
  };
  const Map<String, Size> screens = <String, Size>{
    'small phone': Size(320, 568),
    'modern phone': Size(393, 852),
    'landscape phone': Size(844, 390),
    'tablet': Size(820, 1180),
  };

  pages.forEach((String name, Widget page) {
    screens.forEach((String label, Size size) {
      for (final double textScale in <double>[1, 2]) {
        testWidgets('$name scrolls without errors on $label, text x$textScale',
            (WidgetTester tester) async {
          await show(tester, page, size, textScale: textScale);
          expect(tester.takeException(), isNull);
          for (int i = 0; i < 5; i++) {
            await tester.drag(
              find.byType(SingleChildScrollView),
              const Offset(0, -300),
              warnIfMissed: false,
            );
            await run(tester, const Duration(milliseconds: 600));
            expect(tester.takeException(), isNull);
          }
        });
      }
    });
  });

  testWidgets('a card opens the page of its product',
      (WidgetTester tester) async {
    await show(tester, const LuxeCategoriesScreen(), const Size(393, 1400));
    await tester.tap(find.bySemanticsLabel(r'Vintage Dress, $59.99').first);
    await run(tester, const Duration(seconds: 4));
    expect(tester.takeException(), isNull);
    expect(find.byType(LuxeProductScreen), findsOneWidget);
  });

  testWidgets('the options go to the cart', (WidgetTester tester) async {
    await show(
      tester,
      const LuxeProductScreen(product: Catalog.elegantDress),
      const Size(393, 1400),
    );
    await tester.tap(find.text('L'));
    await tester.tap(find.bySemanticsLabel('One more').first);
    await run(tester, const Duration(milliseconds: 500));
    await tester.tap(find.bySemanticsLabel('Add 2 to cart').first);
    await run(tester, const Duration(seconds: 3));
    expect(shop.cart.single.size, 'L');
    expect(shop.cart.single.color, 'Cream');
    expect(shop.cartCount, 2);
  });
}
