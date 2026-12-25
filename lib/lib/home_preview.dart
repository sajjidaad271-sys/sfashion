// Shows the home page without the backend:
//   flutter run -t lib/home_preview.dart
import 'package:flutter/material.dart';

import '../screens/luxe_home_screen.dart';

void main() => runApp(
      const MaterialApp(
        debugShowCheckedModeBanner: false,
        home: LuxeHomeScreen(),
      ),
    );
