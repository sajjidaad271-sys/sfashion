import 'package:flutter/material.dart';

import '../services/luxe_auth.dart';
import '../widgets/login/luxe_theme.dart';
import '../widgets/signup/luxe_signup_view.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  final TextEditingController _name = TextEditingController();
  final TextEditingController _email = TextEditingController();
  final TextEditingController _phone = TextEditingController();
  final TextEditingController _password = TextEditingController();
  final TextEditingController _confirm = TextEditingController();

  bool _loading = false;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _createAccount() async {
    if (_loading) return;
    // Checks the five fields, the matching passwords and the terms.
    if (!_formKey.currentState!.validate()) return;

    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => _loading = true);

    try {
      await LuxeAuth.instance.register(
        fullName: _name.text.trim(),
        email: _email.text.trim(),
        phone: _phone.text.trim(),
        password: _password.text,
      );

      if (!mounted) return;
      _showMessage('Account created successfully! Please login.');
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      _showMessage(e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  // TODO: open the real Terms & Conditions page here.
  void _openTerms() => _showMessage('Terms & Conditions are coming soon');

  // TODO: connect these two to LuxeAuth once it supports social sign-up.
  void _signUpWithGoogle() => _showMessage('Google sign-up is coming soon');

  void _signUpWithApple() => _showMessage('Apple sign-up is coming soon');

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
    return LuxeSignupView(
      formKey: _formKey,
      nameController: _name,
      emailController: _email,
      phoneController: _phone,
      passwordController: _password,
      confirmController: _confirm,
      loading: _loading,
      onSignUp: _createAccount,
      onLogIn: () => Navigator.pop(context),
      onOpenTerms: _openTerms,
      onGoogle: _signUpWithGoogle,
      onApple: _signUpWithApple,
    );
  }
}
