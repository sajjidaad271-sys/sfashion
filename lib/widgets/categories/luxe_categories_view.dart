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
import '../login/luxe_painters.dart';
import '../login/luxe_theme.dart';
import '../shop/catalog_data.dart';
import '../shop/luxe_chip.dart';
import '../shop/luxe_page.dart';
import '../shop/luxe_search_field.dart';
import '../shop/product_grid.dart';
import 'category_tabs.dart';

/// Order of the products. Each tap on the button moves to the next one.
enum _Sort {
  featured('Featured'),
  lowPrice('Price: Low'),
  highPrice('Price: High'),
  rating('Top Rated');

  const _Sort(this.label);

  final String label;
}

/// The complete categories page, without any business logic.
class LuxeCategoriesView extends StatefulWidget {
  const LuxeCategoriesView({
    super.key,
    required this.products,
    required this.favorites,
    required this.cartCount,
    required this.onProduct,
    required this.onToggleFavorite,
    required this.onAddToCart,
    required this.onTab,
    this.category,
    this.search = false,
  });

  final List<HomeProduct> products;
  final Set<String> favorites;
  final int cartCount;
  final OpenProduct onProduct;
  final ValueChanged<HomeProduct> onToggleFavorite;
  final ValueChanged<HomeProduct> onAddToCart;

  /// 0 Home, 1 Categories, 2 Favorites, 3 Cart, 4 Account.
  final ValueChanged<int> onTab;

  /// Category chosen at first.
  final String? category;

  /// True to start with the search field open.
  final bool search;

  @override
  State<LuxeCategoriesView> createState() => _LuxeCategoriesViewState();
}

class _LuxeCategoriesViewState extends State<LuxeCategoriesView> {
  static const String _all = 'All';

  final TextEditingController _query = TextEditingController();
  late ShopCategory _category = shopCategories.firstWhere(
    (ShopCategory category) => category.name == widget.category,
    orElse: () => shopCategories.first,
  );
  String _style = _all;
  _Sort _sort = _Sort.featured;
  late bool _searching = widget.search;

  String get _words => _query.text.trim().toLowerCase();

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  bool _shown(HomeProduct product) {
    if (_words.isEmpty) {
      return product.category == _category.name &&
          (_style == _all || product.styles.contains(_style));
    }
    // Every word must be found somewhere in the product.
    final String text = <String>[
      product.name,
      product.category ?? '',
      ...product.styles,
      for (final ProductColor color in product.colors) color.name,
    ].join(' ').toLowerCase();
    return _words.split(RegExp(r'\s+')).every(text.contains);
  }

  List<HomeProduct> _sorted() {
    final List<HomeProduct> list = <HomeProduct>[...widget.products];
    int place(HomeProduct product) => widget.products.indexOf(product);
    list.sort((HomeProduct a, HomeProduct b) {
      final int order = switch (_sort) {
        _Sort.featured => 0,
        _Sort.lowPrice => a.cents.compareTo(b.cents),
        _Sort.highPrice => b.cents.compareTo(a.cents),
        _Sort.rating => (b.rating ?? 0).compareTo(a.rating ?? 0),
      };
      return order != 0 ? order : place(a).compareTo(place(b));
    });
    return list;
  }

  void _choose(String name) {
    FocusScope.of(context).unfocus();
    setState(() {
      _category = shopCategories.firstWhere(
        (ShopCategory category) => category.name == name,
      );
      _style = _all;
      _query.clear();
      _searching = false;
    });
  }

  void _toggleSearch() {
    if (_searching) FocusScope.of(context).unfocus();
    setState(() {
      _searching = !_searching;
      _query.clear();
    });
  }

  @override
  Widget build(BuildContext context) => LuxePage(
        assets: <String>[
          AccountProfileCard.flowerAsset,
          AnimatedLogo.emblem,
          for (final ShopCategory category in shopCategories)
            if (category.image case AssetImage(:final String assetName))
              assetName,
        ],
        content: _buildContent,
        bottom: (BuildContext context, LuxePageState page) => HomeNavBar(
          index: 1,
          cartCount: (widget.cartCount - page.flying).clamp(0, 9999),
          cartKey: page.cartKey,
          onTab: widget.onTab,
        ),
      );

  Widget _buildContent(BuildContext context, LuxePageState page) {
    final HomeScale s = HomeScale.of(context);
    final bool wide = isWiderThanContent(context);
    final bool empty = !widget.products.any(_shown);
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
            top: s(56),
            width: s(66),
            height: s(141),
            child: const IgnorePointer(
              child: SwayingFlower(AccountProfileCard.flowerAsset),
            ),
          ),
        Column(
          children: <Widget>[
            inset(
              PageHeader(
                intro: page.intro,
                title: 'Categories',
                subtitle: 'Discover your style',
                trailing: Align(
                  alignment: const Alignment(1, -.45),
                  child: FadeTransition(
                    opacity: page.step(.3, .56, Curves.easeInOut),
                    child: ScaleTransition(
                      scale: page.step(.3, .6, Curves.easeOutBack),
                      child: CreamButton(
                        onTap: _toggleSearch,
                        semanticLabel:
                            _searching ? 'Close the search' : 'Search',
                        width: s(38),
                        height: s(38),
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 300),
                          transitionBuilder:
                              (Widget child, Animation<double> animation) =>
                                  RotationTransition(
                            turns: animation.drive(
                              Tween<double>(begin: .75, end: 1),
                            ),
                            child: FadeTransition(
                              opacity: animation,
                              child: child,
                            ),
                          ),
                          child: Icon(
                            _searching
                                ? Icons.close_rounded
                                : Icons.search_rounded,
                            key: ValueKey<bool>(_searching),
                            size: s(21),
                            color: LuxeColors.icon,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            AnimatedSize(
              duration: const Duration(milliseconds: 380),
              curve: Curves.easeInOutCubic,
              alignment: Alignment.topCenter,
              child: _searching
                  ? inset(
                      LuxeSearchField(
                        autofocus: true,
                        controller: _query,
                        onChanged: () => setState(() {}),
                      ),
                    )
                  : const SizedBox(width: double.infinity),
            ),
            SizedBox(height: s(12)),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: s(13)),
              child: CategoryTabs(
                selected: _words.isEmpty ? _category.name : null,
                onSelected: _choose,
              ),
            ),
            SizedBox(height: s(14)),
            inset(_buildFilterTitle(s)),
            SizedBox(height: s(6)),
            _buildStyles(s),
            SizedBox(height: s(12)),
            Stack(
              clipBehavior: Clip.none,
              children: <Widget>[
                inset(
                  ProductGrid(
                    products: _sorted(),
                    isShown: _shown,
                    favorites: widget.favorites,
                    onProduct: widget.onProduct,
                    onHeart: widget.onToggleFavorite,
                    onAddToCart: (HomeProduct product, Rect from) {
                      widget.onAddToCart(product);
                      page.fly(product, from);
                    },
                  ),
                ),
                if (!wide && !empty)
                  Positioned(
                    left: 0,
                    top: s(82),
                    width: s(38),
                    height: s(81),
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
            if (empty) _Empty(searching: _words.isNotEmpty),
            GoldFlourish(height: s(40)),
            inset(const _Motto()),
          ],
        ),
      ],
    );
  }

  Widget _buildFilterTitle(HomeScale s) {
    final bool search = _words.isNotEmpty;
    return ScrollReveal(
      from: const Offset(-26, 0),
      builder: (BuildContext context, Animation<double> reveal) => SizedBox(
        height: s(32),
        child: Row(
          children: <Widget>[
            Icon(Icons.tune_rounded, size: s(21), color: LuxeColors.icon),
            SizedBox(width: s(8)),
            Expanded(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Row(
                  children: <Widget>[
                    Text(
                      search ? 'Results for: ' : 'Filter by: ',
                      style: LuxeText.body(s(16)),
                    ),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 380),
                      switchInCurve: Curves.easeOutCubic,
                      switchOutCurve: Curves.easeInCubic,
                      layoutBuilder: (Widget? current, List<Widget> previous) =>
                          Stack(
                        alignment: Alignment.centerLeft,
                        children: <Widget>[
                          ...previous,
                          if (current != null) current,
                        ],
                      ),
                      transitionBuilder:
                          (Widget child, Animation<double> animation) =>
                              FadeTransition(
                        opacity: animation,
                        child: SlideTransition(
                          position: animation.drive(
                            Tween<Offset>(
                              begin: const Offset(0, .6),
                              end: Offset.zero,
                            ),
                          ),
                          child: child,
                        ),
                      ),
                      child: Text(
                        search ? _query.text.trim() : _category.name,
                        key: ValueKey<String>(search ? '' : _category.name),
                        style: LuxeText.body(s(16), weight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(width: s(8)),
            CreamButton(
              onTap: () => setState(() {
                _sort = _Sort.values[(_sort.index + 1) % _Sort.values.length];
              }),
              semanticLabel: 'Sort by, ${_sort.label}',
              height: s(28),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: s(11)),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    AnimatedRotation(
                      turns: _sort.index / 2,
                      duration: const Duration(milliseconds: 380),
                      curve: Curves.easeOutBack,
                      child: Icon(
                        Icons.swap_vert_rounded,
                        size: s(15),
                        color: LuxeColors.icon,
                      ),
                    ),
                    SizedBox(width: s(4)),
                    Text(_sort.label, style: LuxeText.body(s(11))),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStyles(HomeScale s) {
    final List<String> styles = <String>[_all, ..._category.styles];
    return AnimatedSize(
      duration: const Duration(milliseconds: 380),
      curve: Curves.easeInOutCubic,
      alignment: Alignment.topCenter,
      child: _words.isNotEmpty
          ? const SizedBox(width: double.infinity)
          : ScrollReveal(
              from: const Offset(60, 0),
              builder: (BuildContext context, Animation<double> reveal) =>
                  SizedBox(
                height: s(42),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 420),
                  switchInCurve: Curves.easeOutCubic,
                  switchOutCurve: Curves.easeInCubic,
                  transitionBuilder:
                      (Widget child, Animation<double> animation) =>
                          FadeTransition(
                    opacity: animation,
                    child: SlideTransition(
                      position: animation.drive(
                        Tween<Offset>(
                          begin: const Offset(.12, 0),
                          end: Offset.zero,
                        ),
                      ),
                      child: child,
                    ),
                  ),
                  child: DragWithMouse(
                    key: ValueKey<String>(_category.name),
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      padding: EdgeInsets.symmetric(
                        horizontal: s(14),
                        vertical: s(5),
                      ),
                      physics: const BouncingScrollPhysics(),
                      itemCount: styles.length,
                      separatorBuilder: (_, __) => SizedBox(width: s(8)),
                      itemBuilder: (BuildContext context, int index) =>
                          LuxeChip(
                        label: styles[index],
                        selected: styles[index] == _style,
                        onTap: () => setState(() => _style = styles[index]),
                      ),
                    ),
                  ),
                ),
              ),
            ),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty({required this.searching});

  final bool searching;

  @override
  Widget build(BuildContext context) {
    final HomeScale s = HomeScale.of(context);
    return ScrollReveal(
      builder: (BuildContext context, Animation<double> reveal) => Padding(
        padding: EdgeInsets.symmetric(vertical: s(26)),
        child: Column(
          children: <Widget>[
            WrittenOnReveal(
              text: searching ? 'Nothing found' : 'Coming soon',
              size: s(30),
              reveal: reveal,
            ),
            Text(
              searching
                  ? 'Try another word, for example "dress" or "bag".'
                  : 'New styles are on their way.',
              textAlign: TextAlign.center,
              style: LuxeText.body(s(12)),
            ),
          ],
        ),
      ),
    );
  }
}

/// Golden heart beside the motto of the shop.
class _Motto extends StatelessWidget {
  const _Motto();

  @override
  Widget build(BuildContext context) {
    final HomeScale s = HomeScale.of(context);
    return ScrollReveal(
      builder: (BuildContext context, Animation<double> reveal) => SizedBox(
        height: s(74),
        child: Row(
          children: <Widget>[
            OrbitHeart(width: s(150), reveal: reveal),
            SizedBox(width: s(6)),
            Expanded(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  children: <Widget>[
                    WrittenOnReveal(
                      text: 'Your Style, Our Passion',
                      size: s(24),
                      reveal: reveal,
                    ),
                    LuxeHeart(size: s(16), color: LuxeColors.icon),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
