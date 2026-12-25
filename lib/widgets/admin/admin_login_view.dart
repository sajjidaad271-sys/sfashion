import 'package:flutter/material.dart';

import '../home/gold_threads.dart';
import '../home/home_controls.dart';
import '../home/home_motion.dart';
import '../home/page_header.dart';
import '../home/script_text.dart';
import '../login/login_header.dart';
import '../login/luxe_login_button.dart';
import '../login/luxe_painters.dart';
import '../login/luxe_text_field.dart';
import '../login/luxe_theme.dart';
import '../shop/luxe_page.dart';
import '../signup/signup_icons.dart';

/// Entrance of the manager: user name and password.
class AdminLoginView extends StatelessWidget {
  const AdminLoginView({
    super.key,
    required this.formKey,
    required this.username,
    required this.password,
    required this.loading,
    required this.onLogin,
    required this.onBack,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController username;
  final TextEditingController password;
  final bool loading;
  final VoidCallback onLogin;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) => LuxePage(
        assets: const <String>[AnimatedLogo.emblem],
        bottomSpace: 24,
        resizes: true,
        content: _buildContent,
      );

  Widget _buildContent(BuildContext context, LuxePageState page) {
    final HomeScale s = HomeScale.of(context);
    final LuxeMetrics m = LuxeMetrics.of(context);
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: s(22)),
      child: Form(
        key: formKey,
        child: Column(
          children: <Widget>[
            Align(
              alignment: Alignment.centerLeft,
              child: CreamButton(
                onTap: onBack,
                semanticLabel: 'Back',
                width: s(38),
                height: s(38),
                child: Icon(
                  Icons.arrow_back_ios_new_rounded,
                  size: s(18),
                  color: LuxeColors.icon,
                ),
              ),
            ),
            SizedBox(height: s(14)),
            FadeTransition(
              opacity: page.step(0, .24, Curves.easeInOut),
              child: ScaleTransition(
                scale: page
                    .step(0, .34, Curves.easeOutCubic)
                    .drive(Tween<double>(begin: .88, end: 1)),
                child: LuxeLogo(width: s(150)),
              ),
            ),
            SizedBox(height: s(8)),
            SizedBox(
              height: s(54),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: ScriptReveal(
                  text: 'Store Manager',
                  size: s(42),
                  progress: page.step(.14, .9, Curves.easeInOutSine),
                  shimmer: true,
                ),
              ),
            ),
            FadeTransition(
              opacity: page.step(.36, .6, Curves.easeInOut),
              child: Text(
                'This entrance is only for the store team.',
                textAlign: TextAlign.center,
                style: LuxeText.body(s(12.5)),
              ),
            ),
            GoldOrnament(
              width: s(240),
              height: s(30),
              progress: page.step(.3, .7, Curves.linear),
            ),
            ScrollReveal(
              from: const Offset(-34, 0),
              builder: (BuildContext context, Animation<double> reveal) =>
                  LuxeTextField(
                metrics: m,
                controller: username,
                enabled: !loading,
                hint: 'User name',
                icon: const PersonPainter(),
                reveal: reveal,
                textInputAction: TextInputAction.next,
                autofillHints: const <String>[AutofillHints.username],
                validator: (String? value) =>
                    value == null || value.trim().isEmpty
                        ? 'Please enter the user name'
                        : null,
              ),
            ),
            SizedBox(height: s(10)),
            ScrollReveal(
              delay: 120,
              from: const Offset(34, 0),
              builder: (BuildContext context, Animation<double> reveal) =>
                  LuxeTextField(
                metrics: m,
                controller: password,
                enabled: !loading,
                hint: 'Password',
                icon: const PadlockPainter(),
                isPassword: true,
                reveal: reveal,
                textInputAction: TextInputAction.done,
                autofillHints: const <String>[AutofillHints.password],
                onSubmitted: (_) => onLogin(),
                validator: (String? value) => value == null || value.isEmpty
                    ? 'Please enter the password'
                    : null,
              ),
            ),
            SizedBox(height: s(22)),
            ScrollReveal(
              delay: 240,
              builder: (BuildContext context, Animation<double> reveal) =>
                  LuxeLoginButton(
                metrics: m,
                loading: loading,
                label: 'Open Dashboard',
                onPressed: onLogin,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
