import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:s_fashion/screens/luxe_favorites_screen.dart';
import 'package:s_fashion/services/luxe_shop.dart';
import 'package:s_fashion/widgets/favorites/favorites_data.dart';

void main() {
  final LuxeShop shop = LuxeShop.instance;

  setUp(() {
    shop.leave();
    for (int i = 0; i < sampleFavorites.length; i++) {
      shop.restoreFavorite(sampleFavorites[i], i);
    }
  });

  Future<void> run(WidgetTester tester, Duration time) async {
    // The page has endless animations, so pumpAndSettle cannot be used.
    const Duration frame = Duration(milliseconds: 50);
    for (Duration t = Duration.zero; t < time; t += frame) {
      await tester.pump(frame);
    }
  }

  Future<void> pumpFavorites(
    WidgetTester tester,
    Size size, {
    double textScale = 1,
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(const MaterialApp(home: LuxeFavoritesScreen()));
    await run(tester, const Duration(seconds: 5));
  }

  const Map<String, Size> screens = <String, Size>{
    'small phone': Size(320, 568),
    'modern phone': Size(393, 852),
    'landscape phone': Size(844, 390),
    'tablet': Size(820, 1180),
  };

  screens.forEach((String label, Size size) {
    for (final double textScale in <double>[1, 2]) {
      testWidgets('scrolls without errors on $label, text x$textScale',
          (WidgetTester tester) async {
        await pumpFavorites(tester, size, textScale: textScale);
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

  testWidgets('a product is removed and brought back',
      (WidgetTester tester) async {
    await pumpFavorites(tester, const Size(393, 1400));
    await tester.tap(find.bySemanticsLabel('Favorite Elegant Dress').first);
    await run(tester, const Duration(seconds: 1));
    expect(shop.favorites.length, 3);
    await tester.tap(find.text('Undo'));
    await run(tester, const Duration(seconds: 1));
    expect(shop.favorites.first.id, 'elegant_dress');
  });

  testWidgets('all products go to the cart', (WidgetTester tester) async {
    await pumpFavorites(tester, const Size(393, 1400));
    await tester.tap(find.bySemanticsLabel('Add all to cart').first);
    await run(tester, const Duration(seconds: 3));
    expect(shop.cartCount, 4);
    expect(tester.takeException(), isNull);
  });
}
