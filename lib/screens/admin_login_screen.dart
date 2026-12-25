import 'package:flutter/material.dart';

import '../services/luxe_auth.dart';
import '../services/luxe_shop.dart';
import '../widgets/admin/admin_login_view.dart';
import '../widgets/home/gold_threads.dart';
import 'admin_screen.dart';
import 'luxe_navigation.dart';

/// Entrance of the manager, opened from the login page.
class AdminLoginScreen extends StatefulWidget {
  const AdminLoginScreen({super.key});

  @override
  State<AdminLoginScreen> createState() => _AdminLoginScreenState();
}

class _AdminLoginScreenState extends State<AdminLoginScreen> {
  final GlobalKey<FormState> _form = GlobalKey<FormState>();
  final TextEditingController _username = TextEditingController();
  final TextEditingController _password = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _username.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (_loading || !_form.currentState!.validate()) return;
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => _loading = true);
    try {
      final LuxeUser user = await LuxeAuth.instance.logInManager(
        _username.text,
        _password.text,
      );
      await LuxeShop.instance.enter(user);
      if (!mounted) return;
      Navigator.pushAndRemoveUntil(
        context,
        GoldLineRoute<void>(builder: (_) => const AdminScreen()),
        (_) => false,
      );
    } catch (error) {
      if (!mounted) return;
      setState(() => _loading = false);
      showLuxeMessage(context, '$error'.replaceFirst('Exception: ', ''));
    }
  }

  @override
  Widget build(BuildContext context) => AdminLoginView(
        formKey: _form,
        username: _username,
        password: _password,
        loading: _loading,
        onLogin: _login,
        onBack: () => Navigator.maybePop(context),
      );
}
