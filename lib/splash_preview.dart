// Shows the splash screen again and again:
//   flutter run -t lib/splash_preview.dart
import 'package:flutter/material.dart';

import 'widgets/splash/splash_view.dart';

void main() => runApp(
      const MaterialApp(
        debugShowCheckedModeBanner: false,
        home: _SplashLoop(),
      ),
    );

class _SplashLoop extends StatefulWidget {
  const _SplashLoop();

  @override
  State<_SplashLoop> createState() => _SplashLoopState();
}

class _SplashLoopState extends State<_SplashLoop> {
  int _round = 0;

  Future<void> _again() async {
    await Future<void>.delayed(const Duration(milliseconds: 1500));
    if (mounted) setState(() => _round++);
  }

  @override
  Widget build(BuildContext context) =>
      SplashView(key: ValueKey<int>(_round), onFinished: _again);
}
