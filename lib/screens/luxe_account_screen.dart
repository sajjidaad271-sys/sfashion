import 'package:flutter/material.dart';

import '../services/luxe_auth.dart';
import '../services/luxe_shop.dart';
import '../widgets/account/account_models.dart';
import '../widgets/account/luxe_account_view.dart';
import '../widgets/home/gold_threads.dart';
import '../widgets/shop/luxe_dialog.dart';
import '../widgets/shop/password_sheet.dart';
import 'admin_screen.dart';
import 'login_screen.dart';
import 'luxe_navigation.dart';

/// Account page. The user comes from [LuxeShop] unless [name] is given; with
/// neither of them, the page is shown for a guest.
class LuxeAccountScreen extends StatefulWidget {
  const LuxeAccountScreen({
    super.key,
    this.name,
    this.contact,
    this.photo,
    this.cartCount,
    this.onSignIn,
    this.onLogOut,
  });

  final String? name;

  /// Email or phone number.
  final String? contact;
  final ImageProvider? photo;
  final int? cartCount;

  /// Replaces the login page that is opened by default.
  final VoidCallback? onSignIn;

  /// Replaces the default log out. Called after the user confirms.
  final VoidCallback? onLogOut;

  @override
  State<LuxeAccountScreen> createState() => _LuxeAccountScreenState();
}

class _LuxeAccountScreenState extends State<LuxeAccountScreen> {
  // TODO: read and save this choice with shared_preferences.
  bool _notifications = true;

  void _soon(String page) =>
      showLuxeMessage(context, '$page is not connected yet');

  void _toLogin() {
    Navigator.pushAndRemoveUntil(
      context,
      GoldLineRoute<void>(builder: (_) => const LoginScreen()),
      (_) => false,
    );
  }

  Future<void> _leave() async {
    await LuxeAuth.instance.logOut();
    await LuxeShop.instance.leave();
    if (mounted) _toLogin();
  }

  Future<void> _confirmLogOut() async {
    final bool leave = await confirmLuxe(
      context,
      title: 'Log out?',
      message: 'You can sign in again at any time.',
      accept: 'Log Out',
      refuse: 'Stay',
    );
    if (!mounted || !leave) return;
    final VoidCallback? logOut = widget.onLogOut;
    logOut == null ? _leave() : logOut();
  }

  Future<void> _changePassword() async {
    final LuxeUser? user = LuxeShop.instance.user;
    if (user == null) return _soon('Change Password');
    final bool changed = await showPasswordSheet(
      context,
      onSave: (String current, String next) => LuxeAuth.instance.changePassword(
        user: user,
        current: current,
        next: next,
      ),
    );
    if (changed && mounted) showLuxeMessage(context, 'Password changed');
  }

  void _openDashboard() => Navigator.pushAndRemoveUntil(
        context,
        GoldLineRoute<void>(builder: (_) => const AdminScreen()),
        (_) => false,
      );

  AccountItem _item(IconData icon, String label) =>
      AccountItem(icon: icon, label: label, onTap: () => _soon(label));

  @override
  Widget build(BuildContext context) {
    final LuxeShop shop = LuxeShop.instance;
    final String? name = widget.name ?? shop.user?.name;
    final bool signedIn = name != null;

    // TODO: replace each _soon with the page of your project.
    return LuxeAccountView(
      user: signedIn
          ? AccountUser(
              name: name,
              contact: widget.contact ?? shop.user?.contact ?? '',
              photo: widget.photo,
            )
          : null,
      cartCount: widget.cartCount ?? shop.cartCount,
      items: <AccountItem>[
        if (shop.user?.isAdmin ?? false)
          AccountItem(
            icon: Icons.dashboard_rounded,
            label: 'Dashboard',
            onTap: _openDashboard,
          ),
        if (signedIn) ...<AccountItem>[
          _item(Icons.person_rounded, 'Personal Information'),
          AccountItem(
            icon: Icons.lock_rounded,
            label: 'Change Password',
            onTap: _changePassword,
          ),
          _item(Icons.credit_card_rounded, 'Payment Methods'),
        ],
        _item(Icons.verified_user_rounded, 'Privacy & Security'),
        _item(Icons.support_agent_rounded, 'Help & Support'),
      ],
      moreItems: <AccountItem>[
        if (signedIn) ...<AccountItem>[
          _item(Icons.shopping_bag_rounded, 'My Orders'),
          _item(Icons.location_on_rounded, 'Shipping Addresses'),
        ],
        AccountItem.toggle(
          icon: Icons.notifications_rounded,
          label: 'Notifications',
          value: _notifications,
          onTap: () => setState(() => _notifications = !_notifications),
        ),
      ],
      onEditProfile: () => _soon('Edit Profile'),
      onChangePhoto: () => _soon('Change photo'),
      onSignIn: widget.onSignIn ?? _toLogin,
      onLogOut: _confirmLogOut,
      onBanner: () => _soon('S FASHION'),
      onTab: (int tab) => openLuxeTab(context, from: 4, to: tab),
    );
  }
}
