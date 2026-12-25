import 'package:flutter/material.dart';

import '../home/gold_threads.dart';
import '../home/home_controls.dart';
import '../home/home_models.dart';
import '../home/home_motion.dart';
import '../home/page_header.dart';
import '../home/script_text.dart';
import '../login/login_header.dart';
import '../login/luxe_theme.dart';
import '../shop/catalog_data.dart';
import '../shop/fold_away.dart';
import '../shop/luxe_chip.dart';
import '../shop/luxe_dialog.dart';
import '../shop/luxe_page.dart';
import '../shop/luxe_search_field.dart';
import 'admin_product_row.dart';

/// Dashboard of the manager: figures, search and the list of the products.
class AdminView extends StatefulWidget {
  const AdminView({
    super.key,
    required this.products,
    required this.customers,
    required this.needsNewPassword,
    required this.onAdd,
    required this.onEdit,
    required this.onDelete,
    required this.onStore,
    required this.onPassword,
    required this.onLogOut,
  });

  final List<HomeProduct> products;

  /// Number of customer accounts.
  final int customers;

  /// True while the first password of the app is still in use.
  final bool needsNewPassword;
  final VoidCallback onAdd;
  final ValueChanged<HomeProduct> onEdit;

  /// Called after the manager confirms. False when it could not be deleted.
  final Future<bool> Function(HomeProduct product) onDelete;
  final VoidCallback onStore;
  final VoidCallback onPassword;
  final VoidCallback onLogOut;

  @override
  State<AdminView> createState() => _AdminViewState();
}

class _AdminViewState extends State<AdminView> {
  static const String _all = 'All';

  final TextEditingController _query = TextEditingController();
  String _category = _all;

  /// Products folding away.
  final Set<String> _leaving = <String>{};

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  bool _shown(HomeProduct product) =>
      (_category == _all || product.category == _category) &&
      product.name.toLowerCase().contains(_query.text.trim().toLowerCase());

  Future<void> _delete(HomeProduct product) async {
    final bool sure = await confirmLuxe(
      context,
      title: 'Delete ${product.name}?',
      message: 'It leaves the shop, the favorites and the carts. '
          'This cannot be undone.',
      accept: 'Delete',
    );
    if (sure && mounted) setState(() => _leaving.add(product.id));
  }

  Future<void> _folded(HomeProduct product) async {
    final bool deleted = await widget.onDelete(product);
    // Comes back when it could not be deleted.
    if (mounted && !deleted) setState(() => _leaving.remove(product.id));
  }

  @override
  Widget build(BuildContext context) => LuxePage(
        assets: const <String>[AnimatedLogo.emblem],
        bottomSpace: 84,
        content: _buildContent,
        bottom: (BuildContext context, LuxePageState page) {
          final HomeScale s = HomeScale.of(context);
          return Center(
            heightFactor: 1,
            child: GoldButton(
              label: 'Add Product',
              leading: Icons.add_rounded,
              semanticLabel: 'Add a product',
              width: s(250),
              height: s(50),
              onTap: widget.onAdd,
            ),
          );
        },
      );

  Widget _buildContent(BuildContext context, LuxePageState page) {
    final HomeScale s = HomeScale.of(context);
    final List<HomeProduct> shown =
        widget.products.where(_shown).toList(growable: false);
    Widget inset(Widget child) => Padding(
          padding: EdgeInsets.symmetric(horizontal: s(16)),
          child: child,
        );

    return Column(
      children: <Widget>[
        inset(
          PageHeader(
            intro: page.intro,
            title: 'Dashboard',
            subtitle: 'Manage your store',
          ),
        ),
        SizedBox(height: s(10)),
        inset(_buildActions(s)),
        if (widget.needsNewPassword) inset(_buildWarning(s)),
        SizedBox(height: s(14)),
        inset(
          Row(
            children: <Widget>[
              _Figure(
                icon: Icons.checkroom_rounded,
                label: 'Products',
                value: widget.products.length,
                delay: 0,
              ),
              SizedBox(width: s(9)),
              _Figure(
                icon: Icons.home_rounded,
                label: 'On Home',
                value: widget.products
                    .where((HomeProduct product) => product.featured)
                    .length,
                delay: 110,
              ),
              SizedBox(width: s(9)),
              _Figure(
                icon: Icons.people_alt_rounded,
                label: 'Customers',
                value: widget.customers,
                delay: 220,
              ),
            ],
          ),
        ),
        SizedBox(height: s(6)),
        inset(
          LuxeSearchField(
            controller: _query,
            hint: 'Search a product...',
            onChanged: () => setState(() {}),
          ),
        ),
        SizedBox(height: s(6)),
        SizedBox(
          height: s(42),
          child: DragWithMouse(
            child: ListView(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              padding: EdgeInsets.symmetric(horizontal: s(14), vertical: s(5)),
              children: <Widget>[
                for (final String name in <String>[
                  _all,
                  for (final ShopCategory category in shopCategories)
                    category.name,
                ])
                  Padding(
                    padding: EdgeInsets.only(right: s(8)),
                    child: LuxeChip(
                      label: name,
                      selected: name == _category,
                      onTap: () => setState(() => _category = name),
                    ),
                  ),
              ],
            ),
          ),
        ),
        SizedBox(height: s(8)),
        for (int i = 0; i < shown.length; i++)
          FoldAway(
            key: ValueKey<String>(shown[i].id),
            folded: _leaving.contains(shown[i].id),
            onFolded: () => _folded(shown[i]),
            child: inset(
              AdminProductRow(
                product: shown[i],
                delay: (i * 90).clamp(0, 450),
                onEdit: () => widget.onEdit(shown[i]),
                onDelete: () => _delete(shown[i]),
              ),
            ),
          ),
        if (shown.isEmpty)
          ScrollReveal(
            builder: (BuildContext context, Animation<double> reveal) =>
                Padding(
              padding: EdgeInsets.symmetric(vertical: s(26)),
              child: WrittenOnReveal(
                text: 'No products here',
                size: s(28),
                reveal: reveal,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildActions(HomeScale s) {
    Widget action(IconData icon, String label, VoidCallback onTap) => Expanded(
          child: CreamButton(
            onTap: onTap,
            semanticLabel: label,
            height: s(34),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: s(8)),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  children: <Widget>[
                    Icon(icon, size: s(16), color: LuxeColors.icon),
                    SizedBox(width: s(6)),
                    Text(label, style: LuxeText.body(s(12))),
                  ],
                ),
              ),
            ),
          ),
        );
    return Row(
      children: <Widget>[
        action(Icons.storefront_rounded, 'View Store', widget.onStore),
        SizedBox(width: s(8)),
        action(Icons.lock_rounded, 'Password', widget.onPassword),
        SizedBox(width: s(8)),
        action(Icons.logout_rounded, 'Log Out', widget.onLogOut),
      ],
    );
  }

  Widget _buildWarning(HomeScale s) => Padding(
        padding: EdgeInsets.only(top: s(12)),
        child: Material(
          color: const Color(0xFFFFEBD0),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(s(16)),
            side: const BorderSide(color: LuxeColors.gold),
          ),
          child: InkWell(
            onTap: widget.onPassword,
            borderRadius: BorderRadius.circular(s(16)),
            child: Padding(
              padding: EdgeInsets.all(s(11)),
              child: Row(
                children: <Widget>[
                  Icon(
                    Icons.shield_outlined,
                    size: s(20),
                    color: LuxeColors.error,
                  ),
                  SizedBox(width: s(9)),
                  Expanded(
                    child: Text(
                      'You still use the first password. Change it now to '
                      'protect the store.',
                      style: LuxeText.body(s(12)).copyWith(height: 1.35),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
}

/// A number that counts up to its value.
class _Figure extends StatelessWidget {
  const _Figure({
    required this.icon,
    required this.label,
    required this.value,
    required this.delay,
  });

  final IconData icon;
  final String label;
  final int value;
  final int delay;

  @override
  Widget build(BuildContext context) {
    final HomeScale s = HomeScale.of(context);
    return Expanded(
      child: ScrollReveal(
        delay: delay,
        builder: (BuildContext context, Animation<double> reveal) =>
            StitchedCard(
          progress: reveal,
          radius: s(18),
          shadow: true,
          child: SizedBox(
            height: s(78),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Column(
                children: <Widget>[
                  Icon(icon, size: s(19), color: LuxeColors.buttonLight),
                  SizedBox(height: s(3)),
                  TweenAnimationBuilder<double>(
                    tween: Tween<double>(begin: 0, end: value.toDouble()),
                    duration: const Duration(milliseconds: 1300),
                    curve: Curves.easeOutCubic,
                    builder:
                        (BuildContext context, double shown, Widget? child) =>
                            Text(
                      '${shown.round()}',
                      style: LuxeText.body(s(21), weight: FontWeight.w600),
                    ),
                  ),
                  Text(
                    label,
                    style: LuxeText.body(s(11), color: LuxeColors.hint),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
