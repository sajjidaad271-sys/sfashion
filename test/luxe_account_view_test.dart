import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:s_fashion/screens/luxe_account_screen.dart';

void main() {
  Future<void> run(WidgetTester tester, Duration time) async {
    // The page has endless animations, so pumpAndSettle cannot be used.
    const Duration frame = Duration(milliseconds: 50);
    for (Duration t = Duration.zero; t < time; t += frame) {
      await tester.pump(frame);
    }
  }

  Future<void> pumpAccount(
    WidgetTester tester,
    Size size, {
    double textScale = 1,
    String? name = 'Sajeda Ejdier',
    VoidCallback? onLogOut,
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(
      MaterialApp(
        home: LuxeAccountScreen(
          name: name,
          contact: 'sajeda@example.com',
          cartCount: 2,
          onLogOut: onLogOut,
        ),
      ),
    );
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
        await pumpAccount(tester, size, textScale: textScale);
        expect(tester.takeException(), isNull);
        for (int i = 0; i < 4; i++) {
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

  testWidgets('a guest sees Sign In and no Log Out',
      (WidgetTester tester) async {
    await pumpAccount(tester, const Size(393, 1400), name: null);
    expect(find.text('Sign In'), findsOneWidget);
    expect(find.text('Log Out'), findsNothing);
  });

  testWidgets('logging out asks first', (WidgetTester tester) async {
    int count = 0;
    await pumpAccount(
      tester,
      const Size(393, 1400),
      onLogOut: () => count++,
    );
    await tester.tap(find.text('Log Out'), warnIfMissed: false);
    await run(tester, const Duration(seconds: 1));
    expect(find.text('Log out?'), findsOneWidget);
    expect(count, 0);
    await tester.tap(find.text('Log Out').last);
    await run(tester, const Duration(seconds: 1));
    expect(count, 1);
  });
}
