import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:s_fashion/widgets/login/luxe_login_view.dart';

void main() {
  Future<void> pumpLogin(
    WidgetTester tester, {
    required Size size,
    double textScale = 1,
    double keyboard = 0,
    VoidCallback? onLogin,
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    tester.view.viewInsets = FakeViewPadding(bottom: keyboard);
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    final GlobalKey<FormState> formKey = GlobalKey<FormState>();
    final TextEditingController email = TextEditingController();
    final TextEditingController password = TextEditingController();
    addTearDown(email.dispose);
    addTearDown(password.dispose);
    bool remember = false;

    await tester.pumpWidget(
      MaterialApp(
        home: StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) =>
              LuxeLoginView(
            formKey: formKey,
            emailController: email,
            passwordController: password,
            loading: false,
            rememberMe: remember,
            onRememberChanged: (bool value) =>
                setState(() => remember = value),
            onLogin: () {
              if (formKey.currentState!.validate()) onLogin?.call();
            },
            onForgotPassword: () {},
            onSignUp: () {},
            onGoogle: () {},
            onApple: () {},
            onGuest: () {},
          ),
        ),
      ),
    );
    // The button shine repeats forever, so pumpAndSettle cannot be used.
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 5));
    await tester.pump(const Duration(milliseconds: 100));
  }

  const Map<String, Size> screens = <String, Size>{
    'small phone': Size(320, 568),
    '9:16 phone': Size(360, 640),
    'modern phone': Size(390, 844),
    'tall phone': Size(412, 915),
    'landscape phone': Size(844, 390),
    'tablet': Size(800, 1280),
    'landscape tablet': Size(1366, 1024),
  };

  screens.forEach((String name, Size size) {
    testWidgets('no overflow on $name', (WidgetTester tester) async {
      await pumpLogin(tester, size: size);
      expect(tester.takeException(), isNull);
    });

    testWidgets('no overflow on $name with large text and keyboard',
        (WidgetTester tester) async {
      await pumpLogin(tester, size: size, textScale: 2, keyboard: 260);
      expect(tester.takeException(), isNull);
    });
  });

  testWidgets('shows errors, then submits valid input',
      (WidgetTester tester) async {
    int submitted = 0;
    await pumpLogin(
      tester,
      size: const Size(390, 844),
      onLogin: () => submitted++,
    );

    await tester.tap(find.text('Login'), warnIfMissed: false);
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Please enter your email or phone'), findsOneWidget);
    expect(submitted, 0);

    await tester.enterText(find.byType(TextField).first, 'a@b.com');
    await tester.enterText(find.byType(TextField).last, 'secret1');
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(find.text('Login'), warnIfMissed: false);
    await tester.pump(const Duration(milliseconds: 500));
    expect(submitted, 1);
  });

  testWidgets('the eye shows and hides the password',
      (WidgetTester tester) async {
    await pumpLogin(tester, size: const Size(390, 844));
    bool obscured() =>
        tester.widget<TextField>(find.byType(TextField).last).obscureText;

    expect(obscured(), isTrue);
    await tester.tap(find.bySemanticsLabel('Show password'));
    await tester.pump(const Duration(milliseconds: 500));
    expect(obscured(), isFalse);
  });
}
