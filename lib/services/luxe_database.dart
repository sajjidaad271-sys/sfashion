import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart'
    show databaseFactoryFfi, sqfliteFfiInit;

/// A row of a table.
typedef DbRow = Map<String, Object?>;

/// The sqflite database of the shop.
///
/// It lives on this device only: a product added here is not seen on another
/// phone. To share the shop between phones, keep these methods and make them
/// call your server.
class LuxeDatabase {
  LuxeDatabase._(this._db, this.photosFolder);

  static const String fileName = 's_fashion_store.db';

  /// Owner of the favorites and the cart of somebody who has not signed in.
  static const String guest = 'guest';

  final Database _db;

  /// Where the photos added by the manager are kept.
  final String photosFolder;

  /// Opens the database. The first time, it creates the tables and fills them
  /// with [products] and the account of the manager.
  static Future<LuxeDatabase> open({
    required List<DbRow> products,
    required Future<DbRow> Function() manager,
    DatabaseFactory? factory,
    String? folder,
  }) async {
    final DatabaseFactory source = factory ?? _deviceFactory();
    final String place = folder ?? await source.getDatabasesPath();
    final Directory photos = Directory(p.join(place, 'product_photos'));
    await photos.create(recursive: true);

    final Database db = await source.openDatabase(
      p.join(place, fileName),
      options: OpenDatabaseOptions(
        version: 1,
        // Deletes the favorites and cart lines of a deleted product.
        onConfigure: (Database db) => db.execute('PRAGMA foreign_keys = ON'),
        onCreate: (Database db, int version) async {
          await _createTables(db);
          for (final DbRow row in products) {
            await db.insert('products', row);
          }
          await db.insert('users', await manager());
        },
      ),
    );
    return LuxeDatabase._(db, photos.path);
  }

  /// Windows and Linux have no sqflite of their own.
  static DatabaseFactory _deviceFactory() {
    if (Platform.isWindows || Platform.isLinux) {
      sqfliteFfiInit();
      return databaseFactoryFfi;
    }
    return databaseFactory;
  }

  static Future<void> _createTables(Database db) async {
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        full_name TEXT NOT NULL,
        username TEXT UNIQUE,
        email TEXT UNIQUE,
        phone TEXT UNIQUE,
        password_hash TEXT NOT NULL,
        is_admin INTEGER NOT NULL DEFAULT 0,
        first_password INTEGER NOT NULL DEFAULT 0,
        created_at TEXT NOT NULL
      )''');
    // Prices are whole cents, so that sums are always exact.
    await db.execute('''
      CREATE TABLE products (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        category TEXT NOT NULL,
        price_cents INTEGER NOT NULL CHECK (price_cents > 0),
        old_price_cents INTEGER,
        image TEXT NOT NULL,
        description TEXT,
        rating REAL,
        badge TEXT,
        styles TEXT NOT NULL,
        sizes TEXT NOT NULL,
        colors TEXT NOT NULL,
        photos TEXT NOT NULL,
        featured INTEGER NOT NULL DEFAULT 0,
        position INTEGER NOT NULL
      )''');
    await db.execute('''
      CREATE TABLE favorites (
        owner TEXT NOT NULL,
        product_id TEXT NOT NULL REFERENCES products (id) ON DELETE CASCADE,
        position INTEGER NOT NULL,
        PRIMARY KEY (owner, product_id)
      )''');
    await db.execute('''
      CREATE TABLE cart (
        owner TEXT NOT NULL,
        product_id TEXT NOT NULL REFERENCES products (id) ON DELETE CASCADE,
        size TEXT,
        color TEXT,
        quantity INTEGER NOT NULL CHECK (quantity > 0),
        position INTEGER NOT NULL
      )''');
    await db.execute('CREATE INDEX cart_owner ON cart (owner)');
    await db.execute(
      'CREATE TABLE settings (name TEXT PRIMARY KEY, value TEXT NOT NULL)',
    );
  }

  Future<void> close() => _db.close();

  // ---- Accounts ----------------------------------------------------------

  /// Finds an account by user name, email or phone number.
  Future<DbRow?> findUser(String identifier) async {
    final String who = identifier.trim().toLowerCase();
    if (who.isEmpty) return null;
    final List<DbRow> rows = await _db.query(
      'users',
      where: 'username = ? OR email = ? OR phone = ?',
      whereArgs: <Object?>[who, who, who],
      limit: 1,
    );
    return rows.isEmpty ? null : rows.first;
  }

  Future<DbRow?> userById(String id) async {
    final List<DbRow> rows = await _db.query(
      'users',
      where: 'id = ?',
      whereArgs: <Object?>[int.tryParse(id)],
      limit: 1,
    );
    return rows.isEmpty ? null : rows.first;
  }

  Future<int> addUser(DbRow user) => _db.insert('users', user);

  Future<void> savePassword(String userId, String hash) => _db.update(
        'users',
        <String, Object?>{'password_hash': hash, 'first_password': 0},
        where: 'id = ?',
        whereArgs: <Object?>[int.parse(userId)],
      );

  Future<int> customerCount() async {
    final List<DbRow> rows = await _db.rawQuery(
      'SELECT COUNT(*) AS total FROM users WHERE is_admin = 0',
    );
    return rows.first['total']! as int;
  }

  // ---- Products ----------------------------------------------------------

  Future<List<DbRow>> products() => _db.query('products', orderBy: 'position');

  /// Adds a product before the others, or updates the one with the same id.
  Future<void> saveProduct(DbRow product) => _db.transaction((
        Transaction db,
      ) async {
        final int changed = await db.update(
          'products',
          product,
          where: 'id = ?',
          whereArgs: <Object?>[product['id']],
        );
        if (changed > 0) return;
        final List<DbRow> first = await db.rawQuery(
          'SELECT COALESCE(MIN(position), 0) - 1 AS place FROM products',
        );
        await db.insert('products', <String, Object?>{
          ...product,
          'position': first.first['place'],
        });
      });

  /// Also removes it from every cart and every list of favorites.
  Future<void> deleteProduct(String id) =>
      _db.delete('products', where: 'id = ?', whereArgs: <Object?>[id]);

  // ---- Favorites and cart ------------------------------------------------

  Future<List<String>> favorites(String owner) async {
    final List<DbRow> rows = await _db.query(
      'favorites',
      where: 'owner = ?',
      whereArgs: <Object?>[owner],
      orderBy: 'position',
    );
    return <String>[for (final DbRow row in rows) row['product_id']! as String];
  }

  Future<void> saveFavorites(String owner, List<String> productIds) =>
      _replace('favorites', owner, <DbRow>[
        for (final String id in productIds) <String, Object?>{'product_id': id},
      ]);

  Future<List<DbRow>> cart(String owner) => _db.query(
        'cart',
        where: 'owner = ?',
        whereArgs: <Object?>[owner],
        orderBy: 'position',
      );

  /// Each line has `product_id`, `size`, `color` and `quantity`.
  Future<void> saveCart(String owner, List<DbRow> lines) =>
      _replace('cart', owner, lines);

  Future<void> _replace(String table, String owner, List<DbRow> rows) =>
      _db.transaction((Transaction db) async {
        await db.delete(
          table,
          where: 'owner = ?',
          whereArgs: <Object?>[owner],
        );
        for (int i = 0; i < rows.length; i++) {
          await db.insert(table, <String, Object?>{
            ...rows[i],
            'owner': owner,
            'position': i,
          });
        }
      });

  // ---- Settings ----------------------------------------------------------

  Future<String?> setting(String name) async {
    final List<DbRow> rows = await _db.query(
      'settings',
      where: 'name = ?',
      whereArgs: <Object?>[name],
    );
    return rows.isEmpty ? null : rows.first['value']! as String;
  }

  /// A null [value] forgets the setting.
  Future<void> saveSetting(String name, String? value) async {
    if (value == null) {
      await _db.delete('settings', where: 'name = ?', whereArgs: <Object?>[name]);
      return;
    }
    await _db.insert(
      'settings',
      <String, Object?>{'name': name, 'value': value},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }
}
