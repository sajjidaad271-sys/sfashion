import 'package:flutter/material.dart';

import '../services/luxe_auth.dart';
import '../services/luxe_start.dart';
import '../widgets/home/gold_threads.dart';
import '../widgets/splash/splash_view.dart';
import 'login_screen.dart';
import 'luxe_home_screen.dart';

/// First page of the app. While the silk is unveiled, the database opens;
/// then it continues to the shop, or to the login page.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key, this.start = startShop});

  /// Prepares the app and returns the remembered user, or null.
  final Future<LuxeUser?> Function() start;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  late final Future<LuxeUser?> _user = widget.start();

  @override
  void initState() {
    super.initState();
    // Starts now, not at the end of the animation.
    _user.ignore();
  }

  Future<void> _continue() async {
    final LuxeUser? user = await _user;
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      GoldLineRoute<void>(
        builder: (_) =>
            user == null ? const LoginScreen() : const LuxeHomeScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => SplashView(onFinished: _continue);
}
