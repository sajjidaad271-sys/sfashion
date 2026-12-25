import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../services/luxe_auth.dart';
import '../services/luxe_shop.dart';
import '../widgets/home/gold_threads.dart';
import '../widgets/login/luxe_login_view.dart';
import '../widgets/login/luxe_theme.dart';
import 'admin_login_screen.dart';
import 'admin_screen.dart';
import 'luxe_home_screen.dart';
import 'signup_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, this.showGuestOption = true});

  /// The reference design has no guest entry. Set this to false to hide it.
  final bool showGuestOption;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _email = TextEditingController();
  final TextEditingController _password = TextEditingController();

  bool _loading = false;
  bool _rememberMe = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (_loading) return;
    if (!_formKey.currentState!.validate()) return;

    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => _loading = true);

    try {
      final LuxeUser user = await LuxeAuth.instance.logIn(
        _email.text.trim(),
        _password.text,
        remember: _rememberMe,
      );

      await LuxeShop.instance.enter(user);
      if (!mounted) return;
      TextInput.finishAutofillContext(shouldSave: _rememberMe);
      Navigator.pushReplacement(
        context,
        GoldLineRoute<void>(
          builder: (_) =>
              user.isAdmin ? const AdminScreen() : const LuxeHomeScreen(),
        ),
      );
      // The loading state stays on while the next page fades in.
    } catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      _showMessage(e.toString().replaceFirst('Exception: ', ''));
    }
  }

  void _open(Widget page) {
    Navigator.push(context, GoldLineRoute<void>(builder: (_) => page));
  }

  // TODO: connect these two to LuxeAuth once it supports social sign-in.
  void _loginWithGoogle() => _showMessage('Google sign-in is coming soon');

  void _loginWithApple() => _showMessage('Apple sign-in is coming soon');

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: LuxeColors.script,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: LuxeColors.gold),
          ),
          content: Text(
            message,
            style: LuxeText.body(14, color: LuxeColors.goldWhite),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return LuxeLoginView(
      formKey: _formKey,
      emailController: _email,
      passwordController: _password,
      loading: _loading,
      rememberMe: _rememberMe,
      onRememberChanged: (bool value) => setState(() => _rememberMe = value),
      onLogin: _login,
      // TODO: open your own page here.
      onForgotPassword: () => _showMessage('Password reset is coming soon'),
      onSignUp: () => _open(const SignupScreen()),
      onGoogle: _loginWithGoogle,
      onApple: _loginWithApple,
      onManager: () => _open(const AdminLoginScreen()),
      onGuest: widget.showGuestOption
          ? () {
              LuxeShop.instance.enter(null);
              _open(const LuxeHomeScreen());
            }
          : null,
    );
  }
}
