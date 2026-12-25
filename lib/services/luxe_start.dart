import 'package:flutter/foundation.dart';

import 'database_auth.dart';
import 'luxe_auth.dart';
import 'luxe_database.dart';
import 'luxe_shop.dart';
import 'product_rows.dart';

/// Opens the database and connects the whole app to it, while the splash
/// screen plays. Returns the user who asked to be remembered, or null.
///
/// sqflite does not work in a browser. There, the app runs with the products
/// of the design and forgets everything when it closes.
Future<LuxeUser?> startShop() async {
  if (kIsWeb) return null;
  try {
    final LuxeDatabase db = await LuxeDatabase.open(
      products: firstProducts(),
      manager: FirstManager.row,
    ).timeout(const Duration(seconds: 12));
    final DatabaseAuth auth = DatabaseAuth(db);
    final LuxeUser? user = await auth.restore();
    await LuxeShop.instance.connect(db, user: user);
    LuxeAuth.instance = auth;
    return user;
  } catch (error, stack) {
    FlutterError.reportError(
      FlutterErrorDetails(
        exception: error,
        stack: stack,
        library: 'S FASHION',
        context: ErrorDescription('while opening the database'),
      ),
    );
    return null;
  }
}
