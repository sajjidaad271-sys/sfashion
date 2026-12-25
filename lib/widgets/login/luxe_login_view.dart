import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../home/gold_threads.dart';
import 'login_header.dart';
import 'login_options_row.dart';
import 'luxe_background.dart';
import 'luxe_login_button.dart';
import 'luxe_motion.dart';
import 'luxe_painters.dart';
import 'luxe_text_field.dart';
import 'luxe_theme.dart';
import 'sign_up_row.dart';
import 'social_login_section.dart';

/// The complete login interface, without any business logic.
///
/// `LoginScreen` owns the form, the service calls and the navigation.
class LuxeLoginView extends StatefulWidget {
  const LuxeLoginView({
    super.key,
    required this.formKey,
    required this.emailController,
    required this.passwordController,
    required this.loading,
    required this.rememberMe,
    required this.onRememberChanged,
    required this.onLogin,
    required this.onForgotPassword,
    required this.onSignUp,
    required this.onGoogle,
    required this.onApple,
    this.onGuest,
    this.onManager,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController emailController;
  final TextEditingController passwordController;
  final bool loading;
  final bool rememberMe;
  final ValueChanged<bool> onRememberChanged;
  final VoidCallback onLogin;
  final VoidCallback onForgotPassword;
  final VoidCallback onSignUp;
  final VoidCallback onGoogle;
  final VoidCallback onApple;

  /// When null, the "Continue as Guest" link is not shown.
  final VoidCallback? onGuest;

  /// Opens the entrance of the manager. When null, its link is not shown.
  final VoidCallback? onManager;

  @override
  State<LuxeLoginView> createState() => _LuxeLoginViewState();
}

class _LuxeLoginViewState extends State<LuxeLoginView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _entrance = AnimationController(
    vsync: this,
    duration: LuxeTimeline.total,
  );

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

  /// Decodes the artwork first, so the logo never pops in mid-animation.
  Future<void> _startWhenImagesAreReady() async {
    await Future.any<void>(<Future<void>>[
      Future.wait<void>(<Future<void>>[
        for (final String asset in const <String>[
          LuxeBackground.asset,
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

  @override
  Widget build(BuildContext context) {
    final LuxeMetrics metrics = LuxeMetrics.of(context);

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
              const LuxeBackground(),
              Scaffold(
                backgroundColor: Colors.transparent,
                body: GestureDetector(
                  behavior: HitTestBehavior.translucent,
                  onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
                  child: SingleChildScrollView(
                    physics: const ClampingScrollPhysics(),
                    padding: EdgeInsets.only(
                      top: metrics.topPadding,
                      bottom: metrics.bottomPadding,
                    ),
                    child: Center(child: _buildContent(metrics)),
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
    return Form(
      key: widget.formKey,
      child: AutofillGroup(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            // 1. Logo, 2. Welcome Back.
            LoginHeader(timeline: _entrance, metrics: m),
            SizedBox(height: m(6)),

            // 3. Subtitle.
            EntranceItem(
              timeline: _entrance,
              step: LuxeTimeline.subtitle,
              child: LoginSubtitle(metrics: m),
            ),
            GoldOrnament(
              width: m(700),
              height: m(36),
              progress: LuxeTimeline.ornamentLine.on(_entrance, Curves.linear),
            ),

            // 4 to 6. Inputs and options.
            SizedBox(
              width: m(714),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  EntranceItem(
                    timeline: _entrance,
                    step: LuxeTimeline.email,
                    distance: 0,
                    side: -34,
                    child: LuxeTextField(
                      reveal: LuxeTimeline.email
                          .later(250)
                          .on(_entrance, Curves.easeOutCubic),
                      metrics: m,
                      controller: widget.emailController,
                      enabled: !widget.loading,
                      hint: 'Email or Phone Number',
                      icon: const EnvelopePainter(),
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      autofillHints: const <String>[
                        AutofillHints.username,
                        AutofillHints.email,
                      ],
                      validator: (String? value) =>
                          (value == null || value.trim().isEmpty)
                              ? 'Please enter your email or phone'
                              : null,
                    ),
                  ),
                  SizedBox(height: m(17)),
                  EntranceItem(
                    timeline: _entrance,
                    step: LuxeTimeline.password,
                    distance: 0,
                    side: 34,
                    child: LuxeTextField(
                      reveal: LuxeTimeline.password
                          .later(250)
                          .on(_entrance, Curves.easeOutCubic),
                      metrics: m,
                      controller: widget.passwordController,
                      enabled: !widget.loading,
                      hint: 'Password',
                      icon: const PadlockPainter(),
                      isPassword: true,
                      textInputAction: TextInputAction.done,
                      autofillHints: const <String>[AutofillHints.password],
                      onSubmitted: (_) => widget.onLogin(),
                      validator: (String? value) =>
                          (value == null || value.length < 6)
                              ? 'Password must be at least 6 characters'
                              : null,
                    ),
                  ),
                  SizedBox(height: m(14)),
                  EntranceItem(
                    timeline: _entrance,
                    step: LuxeTimeline.options,
                    child: Material(
                      type: MaterialType.transparency,
                      child: LoginOptionsRow(
                        metrics: m,
                        rememberMe: widget.rememberMe,
                        onRememberChanged: widget.onRememberChanged,
                        onForgotPassword: widget.onForgotPassword,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: m(31)),

            // 7. Login button.
            EntranceItem(
              timeline: _entrance,
              step: LuxeTimeline.button,
              distance: 38,
              curve: Curves.easeOutBack,
              child: LuxeLoginButton(
                metrics: m,
                loading: widget.loading,
                onPressed: widget.onLogin,
              ),
            ),
            SizedBox(height: m(12)),

            // 8. Social login.
            EntranceItem(
              timeline: _entrance,
              step: LuxeTimeline.social,
              child: SocialLoginSection(
                metrics: m,
                reveal: LuxeTimeline.social
                    .later(150)
                    .on(_entrance, Curves.easeInOut),
                onGoogle: widget.loading ? null : widget.onGoogle,
                onApple: widget.loading ? null : widget.onApple,
              ),
            ),
            SizedBox(height: m(14)),

            // 9. Sign up, and the existing guest entry.
            EntranceItem(
              timeline: _entrance,
              step: LuxeTimeline.signUp,
              child: Material(
                type: MaterialType.transparency,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    SignUpRow(metrics: m, onSignUp: widget.onSignUp),
                    if (widget.onGuest != null || widget.onManager != null)
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            if (widget.onGuest != null)
                              LuxeLink(
                                label: 'Continue as Guest',
                                fontSize: m.atLeast(23, 12),
                                onTap: widget.onGuest!,
                              ),
                            if (widget.onGuest != null &&
                                widget.onManager != null)
                              Container(
                                width: 1,
                                height: m.atLeast(24, 12),
                                margin:
                                    EdgeInsets.symmetric(horizontal: m(20)),
                                color: LuxeColors.divider,
                              ),
                            if (widget.onManager != null)
                              LuxeLink(
                                label: 'Store Manager',
                                fontSize: m.atLeast(23, 12),
                                onTap: widget.onManager!,
                              ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
