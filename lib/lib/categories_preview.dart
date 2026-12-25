// Shows the categories page alone:
//   flutter run -t lib/categories_preview.dart
import 'package:flutter/material.dart';

import '../screens/luxe_categories_screen.dart';

void main() => runApp(
      const MaterialApp(
        debugShowCheckedModeBanner: false,
        home: LuxeCategoriesScreen(),
      ),
    );
