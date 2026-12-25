import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../home/gold_threads.dart';
import '../login/login_header.dart';
import '../login/login_options_row.dart';
import '../login/luxe_login_button.dart';
import '../login/luxe_motion.dart';
import '../login/luxe_painters.dart';
import '../login/luxe_text_field.dart';
import '../login/luxe_theme.dart';
import '../login/social_login_section.dart';
import 'signup_header.dart';
import 'signup_icons.dart';
import 'signup_motion.dart';
import 'terms_field.dart';

/// Every text of the screen that is not part of the artwork.
abstract final class SignupTexts {
  static const String subtitle =
      'Join us and enjoy a better shopping experience';
  static const String button = 'Sign Up';
  static const String haveAccount = 'Already have an account?';
  static const String logIn = 'Log In';
}

/// The complete sign-up interface, without any business logic.
class LuxeSignupView extends StatefulWidget {
  const LuxeSignupView({
    super.key,
    required this.formKey,
    required this.nameController,
    required this.emailController,
    required this.phoneController,
    required this.passwordController,
    required this.confirmController,
    required this.loading,
    required this.onSignUp,
    required this.onLogIn,
    required this.onOpenTerms,
    required this.onGoogle,
    required this.onApple,
  });

  static const String backgroundAsset = 'images/signup/signup_bg.jpg';

  final GlobalKey<FormState> formKey;
  final TextEditingController nameController;
  final TextEditingController emailController;
  final TextEditingController phoneController;
  final TextEditingController passwordController;
  final TextEditingController confirmController;
  final bool loading;
  final VoidCallback onSignUp;
  final VoidCallback onLogIn;
  final VoidCallback onOpenTerms;
  final VoidCallback onGoogle;
  final VoidCallback onApple;

  @override
  State<LuxeSignupView> createState() => _LuxeSignupViewState();
}

class _LuxeSignupViewState extends State<LuxeSignupView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _entrance = AnimationController(
    vsync: this,
    duration: SignupTimeline.total,
  );
  late final Animation<double> _socialZoom = SignupTimeline.social
      .on(_entrance, Curves.easeOutBack)
      .drive(Tween<double>(begin: .72, end: 1));

  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;

    if (MediaQuery.disableAnimationsOf(context)) {
      _entrance.value = 1;
    } else {
      _startWhenImagesAreReady();
    }
  }

  Future<void> _startWhenImagesAreReady() async {
    await Future.any<void>(<Future<void>>[
      Future.wait<void>(<Future<void>>[
        for (final String asset in const <String>[
          LuxeSignupView.backgroundAsset,
          AnimatedLogo.emblem,
          AnimatedLogo.wordmark,
          AnimatedLogo.ornament,
        ])
          precacheImage(AssetImage(asset), context),
      ]),
      Future<void>.delayed(const Duration(milliseconds: 900)),
    ]);
    if (mounted) _entrance.forward();
  }

  @override
  void dispose() {
    _entrance.dispose();
    super.dispose();
  }

  static String? _required(String? value) =>
      (value == null || value.trim().isEmpty) ? 'Required field' : null;

  String? _validateEmail(String? value) =>
      _required(value) ??
      (value!.contains('@') ? null : 'Enter a valid email');

  String? _validatePassword(String? value) =>
      _required(value) ??
      (value!.length >= 6 ? null : 'Password must be at least 6 characters');

  String? _validateConfirm(String? value) =>
      _required(value) ??
      (value == widget.passwordController.text
          ? null
          : 'Passwords do not match');

  @override
  Widget build(BuildContext context) {
    final LuxeMetrics m = LuxeMetrics.of(context);
    final double height = MediaQuery.sizeOf(context).height;
    final double safeTop = MediaQuery.viewPaddingOf(context).top;
    final double spare =
        math.max(0, height - LuxeMetrics.referenceHeight * m.unit);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.transparent,
      ),
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: MediaQuery.withClampedTextScaling(
          maxScaleFactor: 1.2,
          child: Stack(
            fit: StackFit.expand,
            children: <Widget>[
              // Outside the Scaffold: the keyboard cannot resize it.
              const _SignupBackground(),
              Scaffold(
                backgroundColor: Colors.transparent,
                body: GestureDetector(
                  behavior: HitTestBehavior.translucent,
                  onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
                  child: SingleChildScrollView(
                    physics: const ClampingScrollPhysics(),
                    child: SafeArea(
                      child: Padding(
                        padding: EdgeInsets.only(
                          top: math.max(
                            m(115) + spare * .1 - safeTop,
                            6,
                          ),
                          bottom: m.atLeast(24, 10),
                        ),
                        child: Center(child: _buildContent(m)),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildContent(LuxeMetrics m) {
    final bool enabled = !widget.loading;

    Animation<double> reveal(int index) => SignupTimeline.field(index)
        .later(250)
        .on(_entrance, Curves.easeOutCubic);

    final List<Widget> fields = <Widget>[
      LuxeTextField(
        reveal: reveal(0),
        metrics: m,
        controller: widget.nameController,
        enabled: enabled,
        hint: 'Full Name',
        icon: const PersonPainter(),
        keyboardType: TextInputType.name,
        textInputAction: TextInputAction.next,
        autofillHints: const <String>[AutofillHints.name],
        validator: _required,
      ),
      LuxeTextField(
        reveal: reveal(1),
        metrics: m,
        controller: widget.emailController,
        enabled: enabled,
        hint: 'Email Address',
        icon: const EnvelopePainter(),
        keyboardType: TextInputType.emailAddress,
        textInputAction: TextInputAction.next,
        autofillHints: const <String>[AutofillHints.email],
        validator: _validateEmail,
      ),
      LuxeTextField(
        reveal: reveal(2),
        metrics: m,
        controller: widget.phoneController,
        enabled: enabled,
        hint: 'Phone Number',
        icon: const HandsetPainter(),
        keyboardType: TextInputType.phone,
        textInputAction: TextInputAction.next,
        autofillHints: const <String>[AutofillHints.telephoneNumber],
        validator: _required,
      ),
      LuxeTextField(
        reveal: reveal(3),
        metrics: m,
        controller: widget.passwordController,
        enabled: enabled,
        hint: 'Password',
        icon: const PadlockPainter(),
        isPassword: true,
        textInputAction: TextInputAction.next,
        autofillHints: const <String>[AutofillHints.newPassword],
        validator: _validatePassword,
      ),
      LuxeTextField(
        reveal: reveal(4),
        metrics: m,
        controller: widget.confirmController,
        enabled: enabled,
        hint: 'Confirm Password',
        icon: const PadlockPainter(),
        isPassword: true,
        textInputAction: TextInputAction.done,
        autofillHints: const <String>[AutofillHints.newPassword],
        validator: _validateConfirm,
      ),
    ];

    return Form(
      key: widget.formKey,
      child: AutofillGroup(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            SignupHeader(timeline: _entrance, metrics: m),
            EntranceItem(
              timeline: _entrance,
              step: SignupTimeline.subtitle,
              child: SignupSubtitle(metrics: m, text: SignupTexts.subtitle),
            ),
            GoldOrnament(
              width: m(700),
              height: m(30),
              progress: SignupTimeline.ornamentLine.on(_entrance, Curves.linear),
            ),
            SizedBox(
              width: m(716),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  for (int i = 0; i < fields.length; i++) ...<Widget>[
                    if (i > 0) SizedBox(height: m.atLeast(8, 7)),
                    EntranceItem(
                      timeline: _entrance,
                      step: SignupTimeline.field(i),
                      distance: 0,
                      side: i.isEven ? -34 : 34,
                      child: fields[i],
                    ),
                  ],
                  SizedBox(height: m(5)),
                  EntranceItem(
                    timeline: _entrance,
                    step: SignupTimeline.terms,
                    child: TermsField(
                      metrics: m,
                      enabled: enabled,
                      onOpenTerms: widget.onOpenTerms,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: m(5)),
            EntranceItem(
              timeline: _entrance,
              step: SignupTimeline.button,
              distance: 38,
              curve: Curves.easeOutBack,
              child: LuxeLoginButton(
                metrics: m,
                label: SignupTexts.button,
                loadingLabel: 'Creating your account',
                loading: widget.loading,
                onPressed: widget.onSignUp,
              ),
            ),
            SizedBox(height: m(9)),
            EntranceItem(
              timeline: _entrance,
              step: SignupTimeline.social,
              distance: 14,
              child: ScaleTransition(
                scale: _socialZoom,
                child: SocialLoginSection(
                  metrics: m,
                  reveal: SignupTimeline.social
                      .later(150)
                      .on(_entrance, Curves.easeInOut),
                  onGoogle: enabled ? widget.onGoogle : null,
                  onApple: enabled ? widget.onApple : null,
                ),
              ),
            ),
            SizedBox(height: m(8)),
            EntranceItem(
              timeline: _entrance,
              step: SignupTimeline.signIn,
              child: _LogInRow(metrics: m, onLogIn: widget.onLogIn),
            ),
          ],
        ),
      ),
    );
  }
}

class _SignupBackground extends StatelessWidget {
  const _SignupBackground();

  @override
  Widget build(BuildContext context) {
    return const RepaintBoundary(
      child: ColoredBox(
        color: LuxeColors.champagne,
        child: SizedBox.expand(
          child: Image(
            image: AssetImage(LuxeSignupView.backgroundAsset),
            fit: BoxFit.cover,
            filterQuality: FilterQuality.medium,
            gaplessPlayback: true,
            excludeFromSemantics: true,
          ),
        ),
      ),
    );
  }
}

class _LogInRow extends StatelessWidget {
  const _LogInRow({required this.metrics, required this.onLogIn});

  final LuxeMetrics metrics;
  final VoidCallback onLogIn;

  @override
  Widget build(BuildContext context) {
    final double fontSize = metrics.atLeast(25.5, 12.5);
    return Material(
      type: MaterialType.transparency,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(
              SignupTexts.haveAccount,
              style: LuxeText.body(fontSize, weight: FontWeight.w400),
            ),
            SizedBox(width: fontSize * .2),
            LuxeLink(
              label: SignupTexts.logIn,
              fontSize: fontSize,
              onTap: onLogIn,
            ),
            SizedBox(width: fontSize * .1),
            LuxeHeart(size: fontSize * 1.1),
          ],
        ),
      ),
    );
  }
}
