import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:s_fashion/screens/luxe_home_screen.dart';

void main() {
  Future<void> run(WidgetTester tester, Duration time) async {
    // The page has endless animations, so pumpAndSettle cannot be used.
    const Duration frame = Duration(milliseconds: 50);
    for (Duration t = Duration.zero; t < time; t += frame) {
      await tester.pump(frame);
    }
  }

  Future<void> pumpHome(
    WidgetTester tester,
    Size size, {
    double textScale = 1,
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(
      const MaterialApp(home: LuxeHomeScreen()),
    );
    await run(tester, const Duration(seconds: 5));
  }

  const Map<String, Size> screens = <String, Size>{
    'small phone': Size(320, 568),
    'modern phone': Size(393, 852),
    'tall phone': Size(430, 932),
    'landscape phone': Size(844, 390),
    'tablet': Size(820, 1180),
  };

  screens.forEach((String name, Size size) {
    for (final double textScale in <double>[1, 2]) {
      testWidgets('scrolls without errors on $name, text x$textScale',
          (WidgetTester tester) async {
        await pumpHome(tester, size, textScale: textScale);
        expect(tester.takeException(), isNull);
        for (int i = 0; i < 8; i++) {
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

  testWidgets('a product flies to the cart and is counted',
      (WidgetTester tester) async {
    await pumpHome(tester, const Size(393, 852));
    expect(find.text('1'), findsNothing);
    await tester.tap(find.bySemanticsLabel('Add Chocolate Dress to cart').first);
    await run(tester, const Duration(seconds: 2));
    expect(find.text('1'), findsNWidgets(2));
  });

  testWidgets('the heart is switched on', (WidgetTester tester) async {
    await pumpHome(tester, const Size(393, 852));
    await tester.tap(find.bySemanticsLabel('Favorite Chocolate Dress').first);
    await run(tester, const Duration(seconds: 1));
    expect(find.byIcon(Icons.favorite_rounded), findsWidgets);
  });
}
