import 'package:flutter/material.dart';

import '../account/account_profile_card.dart';
import '../favorites/orbit_heart.dart';
import '../home/gold_threads.dart';
import '../home/home_controls.dart';
import '../home/home_models.dart';
import '../home/home_motion.dart';
import '../home/home_nav_bar.dart';
import '../home/page_header.dart';
import '../home/script_text.dart';
import '../login/login_header.dart';
import '../login/luxe_theme.dart';
import '../shop/luxe_page.dart';
import '../shop/product_rail.dart';
import 'cart_item_card.dart';
import 'cart_models.dart';
import 'order_summary.dart';
import 'size_sheet.dart';

/// The complete cart page, without any business logic.
class LuxeCartView extends StatefulWidget {
  const LuxeCartView({
    super.key,
    required this.lines,
    required this.suggestions,
    required this.favorites,
    required this.onProduct,
    required this.onQuantity,
    required this.onSize,
    required this.onRemove,
    required this.onAddToCart,
    required this.onToggleFavorite,
    required this.onCheckout,
    required this.onContinue,
    required this.onTab,
  });

  final List<CartLine> lines;

  /// Products shown under the cart.
  final List<HomeProduct> suggestions;
  final Set<String> favorites;
  final OpenProduct onProduct;
  final void Function(CartLine line, int quantity) onQuantity;
  final void Function(CartLine line, String size) onSize;
  final ValueChanged<CartLine> onRemove;
  final ValueChanged<HomeProduct> onAddToCart;
  final ValueChanged<HomeProduct> onToggleFavorite;

  /// Called once every product has its size.
  final VoidCallback onCheckout;
  final VoidCallback onContinue;

  /// 0 Home, 1 Categories, 2 Favorites, 3 Cart, 4 Account.
  final ValueChanged<int> onTab;

  @override
  State<LuxeCartView> createState() => _LuxeCartViewState();
}

class _LuxeCartViewState extends State<LuxeCartView> {
  /// Keeps the photo flights of this page apart from the others.
  final Object _scope = Object();

  Future<bool> _chooseSize(CartLine line) async {
    final String? size = await showSizeSheet(context, line);
    if (size == null || !mounted) return false;
    widget.onSize(line, size);
    return true;
  }

  Future<void> _checkout() async {
    final List<CartLine> missing =
        widget.lines.where((CartLine line) => line.needsSize).toList();
    for (final CartLine line in missing) {
      if (!await _chooseSize(line)) return;
    }
    if (mounted) widget.onCheckout();
  }

  int get _count => widget.lines
      .fold<int>(0, (int total, CartLine line) => total + line.quantity);

  @override
  Widget build(BuildContext context) => LuxePage(
        assets: const <String>[
          AccountProfileCard.flowerAsset,
          AnimatedLogo.emblem,
          OrbitHeart.asset,
        ],
        content: _buildContent,
        bottom: (BuildContext context, LuxePageState page) => HomeNavBar(
          index: 3,
          cartCount: (_count - page.flying).clamp(0, 9999),
          cartKey: page.cartKey,
          onTab: widget.onTab,
        ),
      );

  Widget _buildContent(BuildContext context, LuxePageState page) {
    final HomeScale s = HomeScale.of(context);
    final bool wide = isWiderThanContent(context);
    final bool empty = widget.lines.isEmpty;
    Widget inset(Widget child) => Padding(
          padding: EdgeInsets.symmetric(horizontal: s(16)),
          child: child,
        );

    return Stack(
      clipBehavior: Clip.none,
      children: <Widget>[
        if (!wide)
          Positioned(
            right: 0,
            top: s(50),
            width: s(62),
            height: s(132),
            child: const IgnorePointer(
              child: SwayingFlower(AccountProfileCard.flowerAsset),
            ),
          ),
        Column(
          children: <Widget>[
            inset(
              PageHeader(
                intro: page.intro,
                title: 'My Cart',
                subtitle: 'Your selected items',
              ),
            ),
            SizedBox(height: s(12)),
            if (empty)
              _Empty(onContinue: widget.onContinue)
            else ...<Widget>[
              for (int i = 0; i < widget.lines.length; i++)
                Stack(
                  key: ValueKey<String>(widget.lines[i].key),
                  clipBehavior: Clip.none,
                  children: <Widget>[
                    inset(_buildLine(widget.lines[i], i)),
                    if (!wide && i.isEven)
                      Positioned(
                        left: 0,
                        bottom: s(4),
                        width: s(34),
                        height: s(72),
                        child: IgnorePointer(
                          child: Transform.flip(
                            flipX: true,
                            child: const SwayingFlower(
                              AccountProfileCard.flowerAsset,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              inset(OrderSummary(totals: CartTotals.of(widget.lines))),
              SizedBox(height: s(14)),
              _buildButtons(s, wide),
            ],
            if (widget.suggestions.isNotEmpty) ...<Widget>[
              GoldFlourish(height: s(44)),
              inset(const SectionTitle(title: 'You May Also Love')),
              SizedBox(height: s(8)),
              ProductRail(
                products: widget.suggestions,
                favorites: widget.favorites,
                onProduct: widget.onProduct,
                onToggleFavorite: widget.onToggleFavorite,
                onAddToCart: (HomeProduct product, Rect from) {
                  widget.onAddToCart(product);
                  page.fly(product, from);
                },
              ),
            ],
            SizedBox(height: s(12)),
          ],
        ),
      ],
    );
  }

  Widget _buildLine(CartLine line, int index) {
    final Object tag = (_scope, line.key);
    return CartItemCard(
      line: line,
      delay: (index * 130).clamp(0, 390),
      heroTag: tag,
      onTap: () => widget.onProduct(line.product, tag),
      onQuantity: (int quantity) => widget.onQuantity(line, quantity),
      onChooseSize: () => _chooseSize(line),
      onRemove: () => widget.onRemove(line),
    );
  }

  Widget _buildButtons(HomeScale s, bool wide) => Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: <Widget>[
          if (!wide)
            for (final bool left in const <bool>[true, false])
              Positioned(
                left: left ? 0 : null,
                right: left ? null : 0,
                top: -s(6),
                width: s(50),
                height: s(107),
                child: IgnorePointer(
                  child: Transform.flip(
                    flipX: left,
                    child: const SwayingFlower(AccountProfileCard.flowerAsset),
                  ),
                ),
              ),
          ScrollReveal(
            builder: (BuildContext context, Animation<double> reveal) =>
                Column(
              children: <Widget>[
                GoldButton(
                  label: 'Proceed to Checkout',
                  leading: Icons.lock_rounded,
                  arrow: true,
                  semanticLabel: 'Proceed to checkout',
                  width: s(300),
                  height: s(44),
                  onTap: _checkout,
                ),
                SizedBox(
                  height: s(26),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      _Hairline(width: s(110), reveal: reveal),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: s(9)),
                        child: Text('or', style: LuxeText.body(s(12.5))),
                      ),
                      _Hairline(width: s(110), reveal: reveal),
                    ],
                  ),
                ),
                CreamButton(
                  onTap: widget.onContinue,
                  semanticLabel: 'Continue shopping',
                  width: s(210),
                  height: s(34),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      Icon(
                        Icons.shopping_bag_rounded,
                        size: s(16),
                        color: LuxeColors.icon,
                      ),
                      SizedBox(width: s(8)),
                      Text(
                        'Continue Shopping',
                        style: LuxeText.body(s(12.5)),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      );
}

class _Hairline extends StatelessWidget {
  const _Hairline({required this.width, required this.reveal});

  final double width;
  final Animation<double> reveal;

  @override
  Widget build(BuildContext context) => ScaleTransition(
        scale: reveal,
        child: Container(
          width: width,
          height: 1,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: <Color>[
                Color(0x00C58B46),
                LuxeColors.gold,
                Color(0x00C58B46),
              ],
            ),
          ),
        ),
      );
}

class _Empty extends StatelessWidget {
  const _Empty({required this.onContinue});

  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    final HomeScale s = HomeScale.of(context);
    return ScrollReveal(
      builder: (BuildContext context, Animation<double> reveal) => Padding(
        padding: EdgeInsets.symmetric(vertical: s(30)),
        child: Column(
          children: <Widget>[
            OrbitHeart(width: s(190), reveal: reveal),
            SizedBox(height: s(10)),
            WrittenOnReveal(
              text: 'Your cart is empty',
              size: s(32),
              reveal: reveal,
            ),
            Text(
              'Choose something beautiful for you.',
              style: LuxeText.body(s(12.5)),
            ),
            SizedBox(height: s(18)),
            GoldButton(
              label: 'Start Shopping',
              semanticLabel: 'Start shopping',
              height: s(38),
              onTap: onContinue,
            ),
          ],
        ),
      ),
    );
  }
}
