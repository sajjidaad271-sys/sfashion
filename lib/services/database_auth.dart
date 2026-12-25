import 'dart:isolate';

import 'package:bcrypt/bcrypt.dart';

import 'luxe_auth.dart';
import 'luxe_database.dart';

/// First account of the manager, created together with the database.
///
/// CHANGE THE PASSWORD before publishing the app: the dashboard asks for a new
/// one until it is changed.
abstract final class FirstManager {
  static const String username = 'admin';
  static const String password = 'SFashion@2026';

  static Future<DbRow> row() async => <String, Object?>{
        'full_name': 'Store Manager',
        'username': username,
        'password_hash': await hashPassword(password),
        'is_admin': 1,
        'first_password': 1,
        'created_at': DateTime.now().toIso8601String(),
      };
}

/// The password itself is never stored. The work is slow on purpose, so it is
/// done away from the animations.
Future<String> hashPassword(String password) =>
    Isolate.run(() => BCrypt.hashpw(password, BCrypt.gensalt()));

Future<bool> _matches(String password, String hash) =>
    Isolate.run(() => BCrypt.checkpw(password, hash));

/// Accounts kept in [LuxeDatabase].
class DatabaseAuth implements LuxeAuth {
  DatabaseAuth(this._db);

  static const String _session = 'session';
  static const int _maxAttempts = 5;
  static const Duration _pause = Duration(seconds: 30);

  final LuxeDatabase _db;
  int _failures = 0;
  DateTime? _lockedUntil;

  static LuxeUser _user(DbRow row) => LuxeUser(
        id: '${row['id']}',
        name: row['full_name']! as String,
        contact:
            (row['email'] ?? row['phone'] ?? row['username'] ?? '') as String,
        isAdmin: row['is_admin'] == 1,
        needsNewPassword: row['first_password'] == 1,
      );

  /// The user who asked to be remembered, or null.
  Future<LuxeUser?> restore() async {
    final String? id = await _db.setting(_session);
    if (id == null) return null;
    final DbRow? row = await _db.userById(id);
    return row == null ? null : _user(row);
  }

  Future<LuxeUser> _check(
    String identifier,
    String password,
    String error, {
    bool managerOnly = false,
  }) async {
    final DateTime? locked = _lockedUntil;
    if (locked != null && DateTime.now().isBefore(locked)) {
      final int left = locked.difference(DateTime.now()).inSeconds + 1;
      throw Exception('Too many attempts. Try again in $left seconds');
    }
    final DbRow? row = await _db.findUser(identifier);
    final bool valid = row != null &&
        (!managerOnly || row['is_admin'] == 1) &&
        await _matches(password, row['password_hash']! as String);
    if (!valid) {
      if (++_failures >= _maxAttempts) {
        _failures = 0;
        _lockedUntil = DateTime.now().add(_pause);
      }
      throw Exception(error);
    }
    _failures = 0;
    _lockedUntil = null;
    return _user(row);
  }

  @override
  Future<LuxeUser> logIn(
    String identifier,
    String password, {
    bool remember = false,
  }) async {
    final LuxeUser user = await _check(
      identifier,
      password,
      'Wrong email, phone or password',
    );
    // The manager signs in every time.
    await _db.saveSetting(
      _session,
      remember && !user.isAdmin ? user.id : null,
    );
    return user;
  }

  @override
  Future<LuxeUser> logInManager(String username, String password) => _check(
        username,
        password,
        'Wrong user name or password',
        managerOnly: true,
      );

  @override
  Future<void> register({
    required String fullName,
    required String email,
    required String phone,
    required String password,
  }) async {
    if (await _db.findUser(email) != null ||
        await _db.findUser(phone) != null) {
      throw Exception('This email or phone is already registered');
    }
    await _db.addUser(<String, Object?>{
      'full_name': fullName.trim(),
      'email': email.trim().toLowerCase(),
      'phone': phone.trim(),
      'password_hash': await hashPassword(password),
      'created_at': DateTime.now().toIso8601String(),
    });
  }

  @override
  Future<void> changePassword({
    required LuxeUser user,
    required String current,
    required String next,
  }) async {
    final DbRow? row = await _db.userById(user.id);
    if (row == null ||
        !await _matches(current, row['password_hash']! as String)) {
      throw Exception('The current password is wrong');
    }
    await _db.savePassword(user.id, await hashPassword(next));
  }

  @override
  Future<void> logOut() => _db.saveSetting(_session, null);
}
