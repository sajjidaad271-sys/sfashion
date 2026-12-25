import 'package:flutter/material.dart';

import '../services/luxe_auth.dart';
import '../services/luxe_shop.dart';
import '../widgets/admin/admin_view.dart';
import '../widgets/home/gold_threads.dart';
import '../widgets/home/home_models.dart';
import '../widgets/shop/password_sheet.dart';
import 'admin_product_screen.dart';
import 'login_screen.dart';
import 'luxe_home_screen.dart';
import 'luxe_navigation.dart';

/// Dashboard of the manager. Anybody else is sent to the login page.
class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  final LuxeShop _shop = LuxeShop.instance;
  int _customers = 0;
  late bool _needsNewPassword = _shop.user?.needsNewPassword ?? false;

  bool get _allowed => _shop.user?.isAdmin ?? false;

  @override
  void initState() {
    super.initState();
    if (_allowed) {
      _count();
    } else {
      WidgetsBinding.instance.addPostFrameCallback((_) => _toLogin());
    }
  }

  Future<void> _count() async {
    final int customers = await _shop.customerCount();
    if (mounted) setState(() => _customers = customers);
  }

  void _toLogin() {
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      GoldLineRoute<void>(builder: (_) => const LoginScreen()),
      (_) => false,
    );
  }

  Future<void> _form([HomeProduct? product]) async {
    final String? saved = await Navigator.push<String>(
      context,
      GoldLineRoute<String>(
        builder: (_) => AdminProductScreen(product: product),
      ),
    );
    if (saved != null && mounted) showLuxeMessage(context, '$saved saved');
  }

  Future<bool> _delete(HomeProduct product) async {
    try {
      await _shop.deleteProduct(product);
      if (mounted) showLuxeMessage(context, '${product.name} deleted');
      return true;
    } catch (error) {
      debugPrint('Product not deleted: $error');
      if (mounted) {
        showLuxeMessage(context, '${product.name} was not deleted');
      }
      return false;
    }
  }

  Future<void> _password() async {
    final LuxeUser user = _shop.user!;
    final bool changed = await showPasswordSheet(
      context,
      onSave: (String current, String next) => LuxeAuth.instance.changePassword(
        user: user,
        current: current,
        next: next,
      ),
    );
    if (!changed || !mounted) return;
    setState(() => _needsNewPassword = false);
    showLuxeMessage(context, 'Password changed');
  }

  Future<void> _logOut() async {
    await LuxeAuth.instance.logOut();
    await _shop.leave();
    _toLogin();
  }

  @override
  Widget build(BuildContext context) {
    if (!_allowed) return const Scaffold();
    return ListenableBuilder(
      listenable: _shop,
      builder: (BuildContext context, Widget? child) => AdminView(
        products: _shop.products,
        customers: _customers,
        needsNewPassword: _needsNewPassword,
        onAdd: _form,
        onEdit: _form,
        onDelete: _delete,
        onStore: () => Navigator.push(
          this.context,
          GoldLineRoute<void>(builder: (_) => const LuxeHomeScreen()),
        ),
        onPassword: _password,
        onLogOut: _logOut,
      ),
    );
  }
}
