import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;

import '../widgets/cart/cart_models.dart';
import '../widgets/favorites/favorites_data.dart';
import '../widgets/home/home_models.dart';
import '../widgets/shop/catalog_data.dart';
import 'luxe_auth.dart';
import 'luxe_database.dart';
import 'product_rows.dart';

export '../widgets/cart/cart_models.dart' show CartLine, CartTotals;

/// What the pages share: the products, the user, the favorites and the cart.
///
/// The pages read from memory, so they never wait. Every change is also saved
/// in the [LuxeDatabase] given to [connect]; without it, as in the tests,
/// everything is lost when the app closes.
class LuxeShop extends ChangeNotifier {
  LuxeShop();

  static final LuxeShop instance = LuxeShop();

  LuxeDatabase? _db;
  LuxeUser? _user;
  List<HomeProduct> _products = Catalog.all;
  List<HomeProduct> _favorites = <HomeProduct>[...sampleFavorites];
  List<CartLine> _cart = <CartLine>[];

  /// Null for a guest.
  LuxeUser? get user => _user;
  List<HomeProduct> get products => List<HomeProduct>.unmodifiable(_products);
  List<HomeProduct> get favorites => List<HomeProduct>.unmodifiable(_favorites);
  Set<String> get favoriteIds =>
      _favorites.map((HomeProduct product) => product.id).toSet();

  List<CartLine> get cart => List<CartLine>.unmodifiable(_cart);
  int get cartCount =>
      _cart.fold<int>(0, (int total, CartLine line) => total + line.quantity);

  String get _owner => _user?.id ?? LuxeDatabase.guest;

  // ---- Start, sign in and sign out ---------------------------------------

  /// Loads the products, then what belongs to [user].
  Future<void> connect(LuxeDatabase db, {LuxeUser? user}) async {
    _db = db;
    _user = user;
    await _loadProducts();
    await _loadOwner();
    notifyListeners();
  }

  /// Signs in, or continues as a guest when [user] is null. What a guest has
  /// chosen moves to the account.
  Future<void> enter(LuxeUser? user) async {
    final bool wasGuest = _user == null;
    final List<HomeProduct> guestFavorites = _favorites;
    final List<CartLine> guestCart = _cart;
    _user = user;

    final LuxeDatabase? db = _db;
    if (db != null) {
      await _loadOwner();
      if (wasGuest && user != null && !user.isAdmin) {
        for (final HomeProduct product in guestFavorites) {
          if (!favoriteIds.contains(product.id)) _favorites.add(product);
        }
        for (final CartLine line in guestCart) {
          _addLine(line);
        }
        _saveFavorites();
        _saveCart();
        _save(db.saveFavorites(LuxeDatabase.guest, <String>[]));
        _save(db.saveCart(LuxeDatabase.guest, <DbRow>[]));
      }
    }
    notifyListeners();
  }

  Future<void> leave() async {
    _user = null;
    _cart = <CartLine>[];
    if (_db != null) await _loadOwner();
    notifyListeners();
  }

  Future<void> _loadProducts() async {
    final LuxeDatabase db = _db!;
    _products = <HomeProduct>[
      for (final DbRow row in await db.products())
        productOf(row, db.photosFolder),
    ];
  }

  Future<void> _loadOwner() async {
    final LuxeDatabase db = _db!;
    final Map<String, HomeProduct> byId = <String, HomeProduct>{
      for (final HomeProduct product in _products) product.id: product,
    };
    final List<String> ids = await db.favorites(_owner);
    final List<DbRow> lines = await db.cart(_owner);
    _favorites = <HomeProduct>[
      for (final String id in ids)
        if (byId[id] case final HomeProduct product) product,
    ];
    _cart = <CartLine>[
      for (final DbRow row in lines)
        if (byId[row['product_id']] case final HomeProduct product)
          CartLine(
            product: product,
            size: row['size'] as String?,
            color: row['color'] as String?,
            quantity: row['quantity']! as int,
          ),
    ];
  }

  // ---- Favorites ---------------------------------------------------------

  void toggleFavorite(HomeProduct product) {
    final int index = _favorites.indexWhere(
      (HomeProduct other) => other.id == product.id,
    );
    if (index < 0) {
      _favorites.insert(0, product);
    } else {
      _favorites.removeAt(index);
    }
    _saveFavorites();
    notifyListeners();
  }

  /// Puts a product back where it was, for "Undo".
  void restoreFavorite(HomeProduct product, int index) {
    if (favoriteIds.contains(product.id)) return;
    _favorites.insert(index.clamp(0, _favorites.length), product);
    _saveFavorites();
    notifyListeners();
  }

  // ---- Cart --------------------------------------------------------------

  /// The same product with other options takes a line of its own.
  void addToCart(
    HomeProduct product, {
    String? size,
    String? color,
    int quantity = 1,
  }) {
    _addLine(
      CartLine(product: product, size: size, color: color, quantity: quantity),
    );
    _cartChanged();
  }

  int _find(String key) => _cart.indexWhere((CartLine line) => line.key == key);

  /// Joins the line with the same options, if there is one.
  void _addLine(CartLine line, {int? at}) {
    final int index = _find(line.key);
    if (index < 0) {
      _cart.insert((at ?? _cart.length).clamp(0, _cart.length), line);
    } else {
      final int total = _cart[index].quantity + line.quantity;
      _cart[index] =
          line.copyWith(quantity: total.clamp(1, CartLine.maxQuantity));
    }
  }

  void setQuantity(CartLine line, int quantity) {
    final int index = _find(line.key);
    if (index < 0) return;
    _cart[index] =
        line.copyWith(quantity: quantity.clamp(1, CartLine.maxQuantity));
    _cartChanged();
  }

  void setSize(CartLine line, String size) {
    final int index = _find(line.key);
    if (index < 0 || line.size == size) return;
    _cart.removeAt(index);
    _addLine(line.copyWith(size: size), at: index);
    _cartChanged();
  }

  /// Returns the place of the line, to put it back with [restoreLine].
  int removeLine(CartLine line) {
    final int index = _find(line.key);
    if (index < 0) return 0;
    _cart.removeAt(index);
    _cartChanged();
    return index;
  }

  void restoreLine(CartLine line, int index) {
    _addLine(line, at: index);
    _cartChanged();
  }

  void _cartChanged() {
    _saveCart();
    notifyListeners();
  }

  // ---- Products, for the manager -----------------------------------------

  Future<int> customerCount() async => await _db?.customerCount() ?? 0;

  /// Adds [product], or updates the one with the same id. The new [photo] is
  /// copied to the folder of the shop.
  Future<void> saveProduct(HomeProduct product, {Uint8List? photo}) async {
    final LuxeDatabase? db = _db;
    final int index = _products.indexWhere(
      (HomeProduct other) => other.id == product.id,
    );
    HomeProduct saved = product;
    if (photo != null) {
      ImageProvider image = MemoryImage(photo);
      if (db != null) {
        // A new name each time, because the old picture stays in memory.
        final File file = File(
          p.join(
            db.photosFolder,
            '${product.id}_${DateTime.now().millisecondsSinceEpoch}.jpg',
          ),
        );
        await file.writeAsBytes(photo, flush: true);
        image = FileImage(file);
      }
      saved = product.withPhoto(image);
    }
    await db?.saveProduct(rowOf(saved));
    if (photo != null && index >= 0) unawaited(_deletePhoto(_products[index]));

    final List<HomeProduct> next = <HomeProduct>[..._products];
    if (index < 0) {
      next.insert(0, saved);
    } else {
      next[index] = saved;
    }
    _products = next;
    // The favorites and the cart show the new name and price at once.
    _favorites = <HomeProduct>[
      for (final HomeProduct other in _favorites)
        other.id == saved.id ? saved : other,
    ];
    _cart = <CartLine>[
      for (final CartLine line in _cart)
        line.product.id == saved.id
            ? CartLine(
                product: saved,
                size: line.size,
                color: line.color,
                quantity: line.quantity,
              )
            : line,
    ];
    notifyListeners();
  }

  /// Removes the product from the shop, the favorites and the carts.
  Future<void> deleteProduct(HomeProduct product) async {
    await _db?.deleteProduct(product.id);
    bool stays(HomeProduct other) => other.id != product.id;
    _products = _products.where(stays).toList();
    _favorites = _favorites.where(stays).toList();
    _cart = _cart.where((CartLine line) => stays(line.product)).toList();
    notifyListeners();
    unawaited(_deletePhoto(product));
  }

  /// Only photos added by the manager are files; the others belong to the app.
  Future<void> _deletePhoto(HomeProduct product) async {
    final ImageProvider image = product.image;
    if (image is! FileImage) return;
    try {
      await image.file.delete();
    } on FileSystemException catch (error) {
      debugPrint('Old photo not deleted: $error');
    }
  }

  // ---- Saving ------------------------------------------------------------

  void _saveFavorites() {
    final LuxeDatabase? db = _db;
    if (db == null) return;
    _save(
      db.saveFavorites(_owner, <String>[
        for (final HomeProduct product in _favorites) product.id,
      ]),
    );
  }

  void _saveCart() {
    final LuxeDatabase? db = _db;
    if (db == null) return;
    _save(
      db.saveCart(_owner, <DbRow>[
        for (final CartLine line in _cart)
          <String, Object?>{
            'product_id': line.product.id,
            'size': line.size,
            'color': line.color,
            'quantity': line.quantity,
          },
      ]),
    );
  }

  /// The page does not wait for the disk; a problem is written in the console.
  void _save(Future<void> work) => unawaited(
        work.catchError(
          (Object error) => debugPrint('S FASHION, not saved: $error'),
        ),
      );
}
