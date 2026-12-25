// Shows the login interface without the backend:
//   flutter run -t lib/login_preview.dart
import 'package:flutter/material.dart';

import 'widgets/login/luxe_login_view.dart';

void main() => runApp(
      const MaterialApp(
        debugShowCheckedModeBanner: false,
        home: _LoginPreview(),
      ),
    );

class _LoginPreview extends StatefulWidget {
  const _LoginPreview();

  @override
  State<_LoginPreview> createState() => _LoginPreviewState();
}

class _LoginPreviewState extends State<_LoginPreview> {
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

  Future<void> _fakeLogin() async {
    if (_loading || !_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    await Future<void>.delayed(const Duration(seconds: 2));
    if (mounted) setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) => LuxeLoginView(
        formKey: _formKey,
        emailController: _email,
        passwordController: _password,
        loading: _loading,
        rememberMe: _rememberMe,
        onRememberChanged: (bool value) => setState(() => _rememberMe = value),
        onLogin: _fakeLogin,
        onForgotPassword: () {},
        onSignUp: () {},
        onGoogle: () {},
        onApple: () {},
        onGuest: () {},
      );
}
