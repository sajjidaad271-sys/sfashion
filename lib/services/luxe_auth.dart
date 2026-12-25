/// The signed-in user, as the screens need it.
class LuxeUser {
  const LuxeUser({
    required this.id,
    required this.name,
    required this.contact,
    this.isAdmin = false,
    this.needsNewPassword = false,
  });

  final String id;
  final String name;

  /// Email or phone number.
  final String contact;
  final bool isAdmin;

  /// True while the manager still has the first password of the app.
  final bool needsNewPassword;
}

/// What the screens ask from the accounts of the shop.
///
/// The app uses `DatabaseAuth`. To use a server, write another class that
/// implements this one and give it to [LuxeAuth.instance].
abstract class LuxeAuth {
  static LuxeAuth instance = DemoAuth();

  /// Throws an [Exception] with a readable message when it fails. With
  /// [remember], the next start of the app opens the shop directly.
  Future<LuxeUser> logIn(
    String identifier,
    String password, {
    bool remember = false,
  });

  /// Only accepts an account that manages the shop.
  Future<LuxeUser> logInManager(String username, String password);

  Future<void> register({
    required String fullName,
    required String email,
    required String phone,
    required String password,
  });

  Future<void> changePassword({
    required LuxeUser user,
    required String current,
    required String next,
  });

  Future<void> logOut();
}

/// Accounts in memory, for the tests and the previews of single pages. The app
/// itself uses the database.
class DemoAuth implements LuxeAuth {
  final List<_DemoAccount> _accounts = <_DemoAccount>[
    const _DemoAccount('Sajeda Ejdier', 'demo@sfashion.app', '0910000000', '123456'),
  ];

  static const Duration _delay = Duration(milliseconds: 1400);

  @override
  Future<LuxeUser> logIn(
    String identifier,
    String password, {
    bool remember = false,
  }) async {
    await Future<void>.delayed(_delay);
    final String who = identifier.toLowerCase();
    for (int i = 0; i < _accounts.length; i++) {
      final _DemoAccount account = _accounts[i];
      if ((account.email == who || account.phone == who) &&
          account.password == password) {
        return LuxeUser(
          id: '${i + 1}',
          name: account.name,
          contact: account.email,
        );
      }
    }
    throw Exception('Wrong email, phone or password');
  }

  @override
  Future<void> register({
    required String fullName,
    required String email,
    required String phone,
    required String password,
  }) async {
    await Future<void>.delayed(_delay);
    final String address = email.toLowerCase();
    if (_accounts.any(
      (_DemoAccount a) => a.email == address || a.phone == phone,
    )) {
      throw Exception('This email or phone is already registered');
    }
    _accounts.add(_DemoAccount(fullName, address, phone, password));
  }

  @override
  Future<LuxeUser> logInManager(String username, String password) async {
    await Future<void>.delayed(_delay);
    if (username.toLowerCase() == 'admin' && password == '123456') {
      return const LuxeUser(
        id: 'admin',
        name: 'Store Manager',
        contact: 'admin',
        isAdmin: true,
      );
    }
    throw Exception('Wrong user name or password');
  }

  @override
  Future<void> changePassword({
    required LuxeUser user,
    required String current,
    required String next,
  }) =>
      Future<void>.delayed(_delay);

  @override
  Future<void> logOut() async {}
}

class _DemoAccount {
  const _DemoAccount(this.name, this.email, this.phone, this.password);

  final String name;
  final String email;
  final String phone;
  final String password;
}
