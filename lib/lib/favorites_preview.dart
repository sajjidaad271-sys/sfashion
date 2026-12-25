// Shows the favorites page alone:
//   flutter run -t lib/favorites_preview.dart
import 'package:flutter/material.dart';

import '../screens/luxe_favorites_screen.dart';

void main() => runApp(
      const MaterialApp(
        debugShowCheckedModeBanner: false,
        home: LuxeFavoritesScreen(),
      ),
    );
