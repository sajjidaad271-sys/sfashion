import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:s_fashion/widgets/signup/luxe_signup_view.dart';

void main() {
  Future<void> pumpSignup(
    WidgetTester tester, {
    required Size size,
    double textScale = 1,
    double keyboard = 0,
    VoidCallback? onSignUp,
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    tester.view.viewInsets = FakeViewPadding(bottom: keyboard);
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    final GlobalKey<FormState> formKey = GlobalKey<FormState>();
    final List<TextEditingController> c =
        List<TextEditingController>.generate(5, (_) => TextEditingController());
    for (final TextEditingController controller in c) {
      addTearDown(controller.dispose);
    }

    await tester.pumpWidget(
      MaterialApp(
        home: LuxeSignupView(
          formKey: formKey,
          nameController: c[0],
          emailController: c[1],
          phoneController: c[2],
          passwordController: c[3],
          confirmController: c[4],
          loading: false,
          onSignUp: () {
            if (formKey.currentState!.validate()) onSignUp?.call();
          },
          onLogIn: () {},
          onOpenTerms: () {},
          onGoogle: () {},
          onApple: () {},
        ),
      ),
    );
    // The button shine repeats forever, so pumpAndSettle cannot be used.
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(milliseconds: 2500)); // Mid-writing.
    await tester.pump(const Duration(seconds: 4));
    await tester.pump(const Duration(milliseconds: 100));
  }

  const Map<String, Size> screens = <String, Size>{
    'small phone': Size(320, 568),
    '9:16 phone': Size(360, 640),
    'modern phone': Size(390, 844),
    'tall phone': Size(412, 915),
    'landscape phone': Size(844, 390),
    'tablet': Size(800, 1280),
  };

  screens.forEach((String name, Size size) {
    testWidgets('no overflow on $name', (WidgetTester tester) async {
      await pumpSignup(tester, size: size);
      expect(tester.takeException(), isNull);
    });

    testWidgets('no overflow on $name with large text and keyboard',
        (WidgetTester tester) async {
      await pumpSignup(tester, size: size, textScale: 2, keyboard: 260);
      expect(tester.takeException(), isNull);
    });
  });

  testWidgets('needs matching passwords and accepted terms',
      (WidgetTester tester) async {
    int submitted = 0;
    // Tall enough to keep every element on screen, errors included.
    await pumpSignup(
      tester,
      size: const Size(412, 1100),
      onSignUp: () => submitted++,
    );

    Future<void> submit() async {
      await tester.tap(find.text('Sign Up'), warnIfMissed: false);
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump(const Duration(milliseconds: 500));
    }

    final Finder fields = find.byType(TextField);
    await tester.enterText(fields.at(0), 'Sara Ali');
    await tester.enterText(fields.at(1), 'sara@example.com');
    await tester.enterText(fields.at(2), '0910000000');
    await tester.enterText(fields.at(3), 'secret1');
    await tester.enterText(fields.at(4), 'secret2');
    await submit();
    expect(find.text('Passwords do not match'), findsOneWidget);
    expect(
      find.text('Please accept the Terms & Conditions to continue'),
      findsOneWidget,
    );
    expect(submitted, 0);

    await tester.enterText(fields.at(4), 'secret1');
    await tester.tap(find.text('I agree to the'));
    await tester.pump(const Duration(milliseconds: 500));
    await submit();
    expect(submitted, 1);
  });
}
