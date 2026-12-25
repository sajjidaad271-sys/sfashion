// Shows the sign-up interface without the backend:
//   flutter run -t lib/signup_preview.dart
import 'package:flutter/material.dart';

import 'widgets/signup/luxe_signup_view.dart';

void main() => runApp(
      const MaterialApp(
        debugShowCheckedModeBanner: false,
        home: _SignupPreview(),
      ),
    );

class _SignupPreview extends StatefulWidget {
  const _SignupPreview();

  @override
  State<_SignupPreview> createState() => _SignupPreviewState();
}

class _SignupPreviewState extends State<_SignupPreview> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final List<TextEditingController> _controllers =
      List<TextEditingController>.generate(5, (_) => TextEditingController());
  bool _loading = false;

  @override
  void dispose() {
    for (final TextEditingController controller in _controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _fakeSignUp() async {
    if (_loading || !_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    await Future<void>.delayed(const Duration(seconds: 2));
    if (mounted) setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) => LuxeSignupView(
        formKey: _formKey,
        nameController: _controllers[0],
        emailController: _controllers[1],
        phoneController: _controllers[2],
        passwordController: _controllers[3],
        confirmController: _controllers[4],
        loading: _loading,
        onSignUp: _fakeSignUp,
        onLogIn: () {},
        onOpenTerms: () {},
        onGoogle: () {},
        onApple: () {},
      );
}
