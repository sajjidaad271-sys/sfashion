import 'package:flutter/material.dart';

import 'screens/splash_screen.dart';
import 'services/luxe_auth.dart';
import 'services/luxe_start.dart';
import 'widgets/login/luxe_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const SFashionApp());
}

class SFashionApp extends StatelessWidget {
  const SFashionApp({super.key, this.start = startShop});

  /// Opens the database; the tests replace it.
  final Future<LuxeUser?> Function() start;

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'S FASHION',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          fontFamily: LuxeText.family,
          scaffoldBackgroundColor: LuxeColors.champagne,
          colorScheme: ColorScheme.fromSeed(
            seedColor: LuxeColors.buttonMid,
          ),
        ),
        home: SplashScreen(start: start),
      );
}
