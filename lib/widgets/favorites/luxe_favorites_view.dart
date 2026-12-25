import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../account/account_profile_card.dart';
import '../account/luxe_account_view.dart';
import '../home/cart_flight.dart';
import '../home/gold_threads.dart';
import '../home/home_controls.dart';
import '../home/home_models.dart';
import '../home/home_motion.dart';
import '../home/home_nav_bar.dart';
import '../home/page_header.dart';
import '../home/script_text.dart';
import '../home/shop_sections.dart';
import '../login/login_header.dart';
import '../login/luxe_painters.dart';
import '../login/luxe_theme.dart';
import '../shop/luxe_chip.dart';
import '../shop/product_grid.dart';
import 'favorites_data.dart';
import 'orbit_heart.dart';

/// The complete favorites page, without any business logic.
class LuxeFavoritesView extends StatefulWidget {
  const LuxeFavoritesView({
    super.key,
    required this.favorites,
    required this.cartCount,
    required this.onProduct,
    required this.onRemove,
    required this.onAddToCart,
    required this.onExplore,
    required this.onTab,
  });

  static const AssetImage banner =
      AssetImage('images/favorites/wishlist_banner.jpg');

  final List<HomeProduct> favorites;
  final int cartCount;
  final OpenProduct onProduct;
  final ValueChanged<HomeProduct> onRemove;
  final ValueChanged<HomeProduct> onAddToCart;
  final VoidCallback onExplore;

  /// 0 Home, 1 Categories, 2 Favorites, 3 Cart, 4 Account.
  final ValueChanged<int> onTab;

  @override
  State<LuxeFavoritesView> createState() => _LuxeFavoritesViewState();
}

class _LuxeFavoritesViewState extends State<LuxeFavoritesView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _intro = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2800),
  )..addListener(_onIntro);

  final ScrollController _scroll = ScrollController();
  final ValueNotifier<bool> _ready = ValueNotifier<bool>(false);
  final GlobalKey _cartKey = GlobalKey();
  final GlobalKey<CartFlightLayerState> _flights =
      GlobalKey<CartFlightLayerState>();

  String _filter = favoriteFilters.first;

  /// Products still flying are not counted on the badge yet.
  int _flying = 0;
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (MediaQuery.disableAnimationsOf(context)) {
      _intro.value = 1;
    } else {
      _startWhenImagesAreReady();
    }
  }

  Future<void> _startWhenImagesAreReady() async {
    await Future.any<void>(<Future<void>>[
      Future.wait<void>(<Future<void>>[
        for (final String asset in const <String>[
          LuxeAccountView.background,
          AccountProfileCard.flowerAsset,
          OrbitHeart.asset,
          AnimatedLogo.emblem,
        ])
          precacheImage(AssetImage(asset), context),
      ]),
      Future<void>.delayed(const Duration(milliseconds: 900)),
    ]);
    if (mounted) _intro.forward();
  }

  void _onIntro() {
    if (!_ready.value && _intro.value >= .12) _ready.value = true;
  }

  @override
  void dispose() {
    _intro.dispose();
    _scroll.dispose();
    _ready.dispose();
    super.dispose();
  }

  bool _shown(HomeProduct product) =>
      _filter == favoriteFilters.first || product.category == _filter;

  void _addToCart(HomeProduct product, Rect from) {
    widget.onAddToCart(product);
    final BuildContext? cart = _cartKey.currentContext;
    final CartFlightLayerState? layer = _flights.currentState;
    if (cart == null || layer == null) return;
    setState(() => _flying++);
    layer.launch(
      image: product.image,
      from: from,
      to: globalRectOf(cart),
      onLanded: () => setState(() => _flying--),
    );
  }

  /// One product after the other, so that each flight can be seen.
  Future<void> _addAll(Rect from) async {
    final List<HomeProduct> products =
        widget.favorites.where(_shown).toList(growable: false);
    for (final HomeProduct product in products) {
      if (!mounted) return;
      _addToCart(product, from);
      await Future<void>.delayed(const Duration(milliseconds: 170));
    }
  }

  @override
  Widget build(BuildContext context) {
    final EdgeInsets safe = MediaQuery.viewPaddingOf(context);
    final HomeScale s = HomeScale.of(context);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.transparent,
      ),
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: MediaQuery.withClampedTextScaling(
          maxScaleFactor: 1.2,
          child: HomeMotion(
            scroll: _scroll,
            ready: _ready,
            child: Scaffold(
              backgroundColor: LuxeColors.champagne,
              body: Stack(
                fit: StackFit.expand,
                children: <Widget>[
                  const RepaintBoundary(
                    child: Image(
                      image: AssetImage(LuxeAccountView.background),
                      fit: BoxFit.cover,
                      filterQuality: FilterQuality.medium,
                      gaplessPlayback: true,
                      excludeFromSemantics: true,
                    ),
                  ),
                  SingleChildScrollView(
                    controller: _scroll,
                    physics: const BouncingScrollPhysics(
                      parent: AlwaysScrollableScrollPhysics(),
                    ),
                    padding: EdgeInsets.only(
                      top: safe.top + s(4),
                      bottom: safe.bottom + s(92),
                    ),
                    child: Center(
                      child: SizedBox(
                        width: s.contentWidth,
                        child: _buildContent(s),
                      ),
                    ),
                  ),
                  Align(
                    alignment: Alignment.bottomCenter,
                    child: Padding(
                      padding: EdgeInsets.only(bottom: safe.bottom + s(12)),
                      child: SizedBox(
                        width: s.contentWidth - s(16),
                        child: HomeNavBar(
                          index: 2,
                          cartCount:
                              (widget.cartCount - _flying).clamp(0, 9999),
                          cartKey: _cartKey,
                          onTab: widget.onTab,
                        ),
                      ),
                    ),
                  ),
                  CartFlightLayer(key: _flights),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildContent(HomeScale s) {
    Widget inset(Widget child) => Padding(
          padding: EdgeInsets.symmetric(horizontal: s(16)),
          child: child,
        );
    final int shown = widget.favorites.where(_shown).length;

    return Column(
      children: <Widget>[
        inset(
          PageHeader(
            intro: _intro,
            title: 'My Favorites',
            subtitle: 'Your favorite styles, all in one place.',
          ),
        ),
        _Wishlist(count: widget.favorites.length),
        SizedBox(height: s(14)),
        _FilterRow(
          selected: _filter,
          onSelected: (String filter) => setState(() => _filter = filter),
        ),
        SizedBox(height: s(14)),
        inset(
          ProductGrid(
            products: widget.favorites,
            isShown: _shown,
            onProduct: widget.onProduct,
            onHeart: widget.onRemove,
            leaveOnHeart: true,
            onAddToCart: _addToCart,
          ),
        ),
        if (shown == 0) _Empty(onExplore: widget.onExplore),
        if (shown > 1) ...<Widget>[
          SizedBox(height: s(18)),
          ScrollReveal(
            builder: (BuildContext context, Animation<double> reveal) =>
                Builder(
              builder: (BuildContext context) => CreamButton(
                onTap: () => _addAll(globalRectOf(context)),
                semanticLabel: 'Add all to cart',
                height: s(36),
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: s(22)),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Icon(
                        Icons.shopping_bag_outlined,
                        size: s(17),
                        color: LuxeColors.icon,
                      ),
                      SizedBox(width: s(8)),
                      Text(
                        'Add All to Cart',
                        style: LuxeText.body(s(12.5)),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
        GoldFlourish(height: s(42)),
        inset(_WaitingBanner(onExplore: widget.onExplore)),
        SizedBox(height: s(12)),
      ],
    );
  }
}

/// Heart, handwritten title and the number of saved products.
class _Wishlist extends StatelessWidget {
  const _Wishlist({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final HomeScale s = HomeScale.of(context);
    final bool wide = MediaQuery.sizeOf(context).width > s.contentWidth;

    return SizedBox(
      height: s(186),
      child: Stack(
        clipBehavior: Clip.none,
        children: <Widget>[
          Positioned(
            right: wide ? s(14) : 0,
            top: -s(6),
            width: s(80),
            height: s(170),
            child: const IgnorePointer(
              child: SwayingFlower(AccountProfileCard.flowerAsset),
            ),
          ),
          Align(
            alignment: Alignment.topCenter,
            child: SizedBox(
              width: s(250),
              child: ScrollReveal(
                builder: (BuildContext context, Animation<double> reveal) =>
                    Column(
                  children: <Widget>[
                    OrbitHeart(width: s(172), reveal: reveal),
                    SizedBox(
                      height: s(40),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            WrittenOnReveal(
                              text: 'My Wishlist',
                              size: s(30),
                              reveal: reveal,
                            ),
                            LuxeHeart(size: s(17), color: LuxeColors.icon),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(
                      height: s(20),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          'Keep the styles you love close to you.',
                          style: LuxeText.body(s(12)),
                        ),
                      ),
                    ),
                    SizedBox(height: s(10)),
                    _CountPill(count: count),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// "4 Items"; the number rolls when it changes.
class _CountPill extends StatelessWidget {
  const _CountPill({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final HomeScale s = HomeScale.of(context);
    return Container(
      height: s(30),
      padding: EdgeInsets.symmetric(horizontal: s(20)),
      decoration: const ShapeDecoration(
        shape: StadiumBorder(),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[Color(0xFFFFF6EE), LuxeColors.fieldBottom],
        ),
        shadows: <BoxShadow>[
          BoxShadow(
            color: Color(0x33925A30),
            blurRadius: 8,
            offset: Offset(0, 3),
          ),
        ],
      ),
      foregroundDecoration: const ShapeDecoration(
        shape: StadiumBorder(side: BorderSide(color: LuxeColors.gold)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(Icons.favorite_rounded, size: s(15), color: LuxeColors.icon),
          SizedBox(width: s(7)),
          ClipRect(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 420),
              switchInCurve: Curves.easeOutBack,
              switchOutCurve: Curves.easeInOut,
              transitionBuilder: (Widget child, Animation<double> animation) =>
                  SlideTransition(
                position: animation.drive(
                  Tween<Offset>(begin: const Offset(0, 1), end: Offset.zero),
                ),
                child: child,
              ),
              child: Text(
                '$count',
                key: ValueKey<int>(count),
                style: LuxeText.body(s(12.5), weight: FontWeight.w600),
              ),
            ),
          ),
          SizedBox(width: s(4)),
          Text(
            count == 1 ? 'Item' : 'Items',
            style: LuxeText.body(s(12.5)),
          ),
        ],
      ),
    );
  }
}

class _FilterRow extends StatelessWidget {
  const _FilterRow({required this.selected, required this.onSelected});

  final String selected;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final HomeScale s = HomeScale.of(context);
    return ScrollReveal(
      from: const Offset(60, 0),
      builder: (BuildContext context, Animation<double> reveal) => SizedBox(
        height: s(42),
        child: DragWithMouse(
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.symmetric(horizontal: s(14), vertical: s(5)),
            physics: const BouncingScrollPhysics(),
            itemCount: favoriteFilters.length,
            separatorBuilder: (_, __) => SizedBox(width: s(7)),
            itemBuilder: (BuildContext context, int index) {
              final String label = favoriteFilters[index];
              return LuxeChip(
                label: label,
                selected: label == selected,
                onTap: () => onSelected(label),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty({required this.onExplore});

  final VoidCallback onExplore;

  @override
  Widget build(BuildContext context) {
    final HomeScale s = HomeScale.of(context);
    return ScrollReveal(
      builder: (BuildContext context, Animation<double> reveal) => Padding(
        padding: EdgeInsets.symmetric(vertical: s(24)),
        child: Column(
          children: <Widget>[
            WrittenOnReveal(
              text: 'Nothing here yet',
              size: s(30),
              reveal: reveal,
            ),
            Text(
              'Tap the heart of any style to keep it here.',
              textAlign: TextAlign.center,
              style: LuxeText.body(s(12)),
            ),
            SizedBox(height: s(16)),
            GoldButton(
              label: 'Find Styles',
              semanticLabel: 'Find styles',
              height: s(34),
              onTap: onExplore,
            ),
          ],
        ),
      ),
    );
  }
}

class _WaitingBanner extends StatelessWidget {
  const _WaitingBanner({required this.onExplore});

  final VoidCallback onExplore;

  @override
  Widget build(BuildContext context) {
    final HomeScale s = HomeScale.of(context);
    return ScrollReveal(
      builder: (BuildContext context, Animation<double> reveal) => LuxeTilt(
        radius: s(22),
        maxTilt: .07,
        semanticLabel: 'Your Wishlist is Waiting',
        onTap: onExplore,
        foreground: Align(
          alignment: const Alignment(.82, .8),
          child: GoldButton(
            label: 'Explore Collection',
            semanticLabel: 'Explore the collection',
            height: s(28),
            onTap: onExplore,
          ),
        ),
        builder: (BuildContext context, Animation<double> hover) =>
            StitchedCard(
          progress: reveal,
          radius: s(22),
          child: SizedBox(
            height: s(106),
            child: Stack(
              fit: StackFit.expand,
              children: <Widget>[
                HoverPhoto(
                  image: LuxeFavoritesView.banner,
                  hover: hover,
                  alignment: const Alignment(-.3, 0),
                ),
                Align(
                  alignment: const Alignment(.94, -.75),
                  child: ExcludeSemantics(
                    child: SizedBox(
                      width: s(164),
                      height: s(56),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            WrittenOnReveal(
                              text: 'Your Wishlist is Waiting!',
                              size: s(23),
                              reveal: reveal,
                            ),
                            Text(
                              'Start adding your favorite styles here.',
                              style: LuxeText.body(s(10.5)),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
