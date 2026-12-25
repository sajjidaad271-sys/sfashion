import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:s_fashion/main.dart';
import 'package:s_fashion/screens/luxe_home_screen.dart';

void main() {
  Future<void> run(WidgetTester tester, int milliseconds) async {
    // The pages have endless animations, so pumpAndSettle cannot be used.
    for (int t = 0; t < milliseconds; t += 50) {
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  testWidgets('the demo account opens the home page',
      (WidgetTester tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(393, 852);
    addTearDown(tester.view.reset);

    await tester.pumpWidget(SFashionApp(start: () async => null));
    // The splash screen, then the entrance of the login page.
    await run(tester, 14000);
    expect(tester.takeException(), isNull);

    await tester.enterText(find.byType(TextField).first, 'demo@sfashion.app');
    await tester.enterText(find.byType(TextField).last, '123456');
    await tester.tap(find.text('Login'), warnIfMissed: false);
    await run(tester, 8000);
    expect(tester.takeException(), isNull);
    expect(find.byType(LuxeHomeScreen), findsOneWidget);
  });
}
