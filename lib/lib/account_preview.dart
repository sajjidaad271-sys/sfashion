// Shows the account page without the backend:
//   flutter run -t lib/account_preview.dart
import 'package:flutter/material.dart';

import '../screens/luxe_account_screen.dart';

void main() => runApp(
      const MaterialApp(
        debugShowCheckedModeBanner: false,
        home: LuxeAccountScreen(
          name: 'Sajeda Ejdier',
          contact: 'sajeda@example.com',
          cartCount: 2,
        ),
      ),
    );
