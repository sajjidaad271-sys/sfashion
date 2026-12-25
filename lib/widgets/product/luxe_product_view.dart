import 'dart:async';

import 'package:flutter/material.dart';

import '../account/account_profile_card.dart';
import '../home/gold_threads.dart';
import '../home/home_controls.dart';
import '../home/home_models.dart';
import '../home/home_motion.dart';
import '../home/page_header.dart';
import '../home/script_text.dart';
import '../login/login_header.dart';
import '../login/luxe_painters.dart';
import '../login/luxe_theme.dart';
import '../shop/luxe_page.dart';
import '../shop/product_rail.dart';
import '../shop/rating_stars.dart';
import 'product_gallery.dart';
import 'product_options.dart';

/// Adds the product with the options chosen on its page.
typedef AddWithOptions = void Function(
  HomeProduct product, {
  String? size,
  String? color,
  int quantity,
});

/// The complete page of a product, without any business logic.
class LuxeProductView extends StatefulWidget {
  const LuxeProductView({
    super.key,
    required this.product,
    required this.related,
    required this.favorites,
    required this.cartCount,
    required this.onBack,
    required this.onShare,
    required this.onCart,
    required this.onProduct,
    required this.onToggleFavorite,
    required this.onAddToCart,
    this.heroTag,
  });

  final HomeProduct product;
  final Object? heroTag;

  /// Shown at the end of the page.
  final List<HomeProduct> related;
  final Set<String> favorites;
  final int cartCount;
  final VoidCallback onBack;
  final VoidCallback onShare;
  final VoidCallback onCart;
  final OpenProduct onProduct;
  final ValueChanged<HomeProduct> onToggleFavorite;
  final AddWithOptions onAddToCart;

  @override
  State<LuxeProductView> createState() => _LuxeProductViewState();
}

class _LuxeProductViewState extends State<LuxeProductView> {
  final GlobalKey _mainButton = GlobalKey();

  int _photo = 0;
  int _quantity = 1;
  late String? _size = _firstSize();
  late ProductColor? _color = widget.product.colors.firstOrNull;

  /// The button says "Added" for a moment.
  bool _added = false;
  Timer? _addedTimer;

  String? _firstSize() {
    final List<String> sizes = widget.product.sizes;
    if (sizes.isEmpty) return null;
    return sizes.contains('M') ? 'M' : sizes[sizes.length ~/ 2];
  }

  @override
  void dispose() {
    _addedTimer?.cancel();
    super.dispose();
  }

  void _chooseColor(ProductColor color) => setState(() {
        _color = color;
        _photo = color.photo ?? _photo;
      });

  void _add(LuxePageState page, Rect from) {
    widget.onAddToCart(
      widget.product,
      size: _size,
      color: _color?.name,
      quantity: _quantity,
    );
    page.fly(widget.product, from, quantity: _quantity);
    _addedTimer?.cancel();
    setState(() => _added = true);
    _addedTimer = Timer(const Duration(milliseconds: 1600), () {
      if (mounted) setState(() => _added = false);
    });
  }

  @override
  Widget build(BuildContext context) => LuxePage(
        assets: const <String>[
          AccountProfileCard.flowerAsset,
          AnimatedLogo.emblem,
        ],
        bottomSpace: 86,
        content: _buildContent,
        bottom: (BuildContext context, LuxePageState page) => _StickyBar(
          product: widget.product,
          scroll: page.scroll,
          intro: page.intro,
          mainButton: _mainButton,
          added: _added,
          price: widget.product.priceOf(_quantity),
          onAdd: (Rect from) => _add(page, from),
        ),
      );

  Widget _buildContent(BuildContext context, LuxePageState page) {
    final HomeScale s = HomeScale.of(context);
    final HomeProduct product = widget.product;
    final bool wide = isWiderThanContent(context);
    Widget inset(Widget child) => Padding(
          padding: EdgeInsets.symmetric(horizontal: s(22)),
          child: child,
        );

    return Column(
      children: <Widget>[
        _buildTopBar(s, page),
        SizedBox(height: s(8)),
        Stack(
          clipBehavior: Clip.none,
          children: <Widget>[
            Padding(
              padding: EdgeInsets.symmetric(horizontal: s(19)),
              child: ProductGallery(
                product: product,
                heroTag: widget.heroTag,
                height: s(289),
                intro: page.intro,
                index: _photo,
                onIndex: (int index) => setState(() => _photo = index),
              ),
            ),
            if (!wide) ...<Widget>[
              Positioned(
                right: 0,
                top: -s(30),
                width: s(84),
                height: s(179),
                child: const IgnorePointer(
                  child: SwayingFlower(AccountProfileCard.flowerAsset),
                ),
              ),
              Positioned(
                left: 0,
                bottom: -s(24),
                width: s(70),
                height: s(149),
                child: IgnorePointer(
                  child: Transform.flip(
                    flipX: true,
                    child: const SwayingFlower(AccountProfileCard.flowerAsset),
                  ),
                ),
              ),
            ],
          ],
        ),
        SizedBox(height: s(4)),
        inset(_buildTitle(s)),
        SizedBox(height: s(2)),
        inset(_buildPrice(s)),
        SizedBox(height: s(4)),
        if (product.description != null)
          inset(
            ScrollReveal(
              builder: (BuildContext context, Animation<double> reveal) =>
                  Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  product.description!,
                  style: LuxeText.body(s(12.5)).copyWith(height: 1.4),
                ),
              ),
            ),
          ),
        GoldFlourish(height: s(16)),
        if (product.sizes.isNotEmpty)
          inset(
            SizePicker(
              sizes: product.sizes,
              selected: _size,
              onSelected: (String size) => setState(() => _size = size),
            ),
          ),
        if (product.colors.isNotEmpty)
          inset(
            ColorPicker(
              colors: product.colors,
              selected: _color,
              onSelected: _chooseColor,
            ),
          ),
        SizedBox(height: s(2)),
        inset(_buildBuyRow(s, page)),
        SizedBox(height: s(16)),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: s(10)),
          child: const PromiseBar(),
        ),
        GoldFlourish(height: s(44)),
        if (widget.related.isNotEmpty) ...<Widget>[
          inset(const SectionTitle(title: 'You May Also Love')),
          SizedBox(height: s(8)),
          ProductRail(
            products: widget.related,
            favorites: widget.favorites,
            onProduct: widget.onProduct,
            onToggleFavorite: widget.onToggleFavorite,
            onAddToCart: (HomeProduct product, Rect from) {
              widget.onAddToCart(product);
              page.fly(product, from);
            },
          ),
        ],
        GoldHeart(height: s(80)),
      ],
    );
  }

  Widget _buildTopBar(HomeScale s, LuxePageState page) {
    Widget enter(double from, Widget child) => FadeTransition(
          opacity: page.step(from, from + .22, Curves.easeInOut),
          child: ScaleTransition(
            scale: page.step(from, from + .28, Curves.easeOutBack),
            child: child,
          ),
        );
    final int count = (widget.cartCount - page.flying).clamp(0, 9999);

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: s(14)),
      child: SizedBox(
        height: s(80),
        child: Row(
          children: <Widget>[
            enter(
              .04,
              CreamButton(
                onTap: widget.onBack,
                semanticLabel: 'Back',
                width: s(38),
                height: s(38),
                child: Icon(
                  Icons.arrow_back_ios_new_rounded,
                  size: s(18),
                  color: LuxeColors.icon,
                ),
              ),
            ),
            SizedBox(width: s(8)),
            enter(.08, LuxeLogo(width: s(74))),
            const Spacer(),
            enter(
              .16,
              Stack(
                key: page.cartKey,
                clipBehavior: Clip.none,
                children: <Widget>[
                  CreamButton(
                    onTap: widget.onCart,
                    semanticLabel: 'Cart, $count items',
                    width: s(36),
                    height: s(36),
                    child: Icon(
                      Icons.shopping_cart_outlined,
                      size: s(18),
                      color: LuxeColors.icon,
                    ),
                  ),
                  Positioned(
                    right: -s(3),
                    top: -s(4),
                    child: IgnorePointer(
                      child: ExcludeSemantics(
                        child: CountBadge(count: count, size: s(16)),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(width: s(8)),
            enter(
              .22,
              CreamButton(
                onTap: widget.onShare,
                semanticLabel: 'Share',
                width: s(36),
                height: s(36),
                child: Icon(
                  Icons.share_outlined,
                  size: s(18),
                  color: LuxeColors.icon,
                ),
              ),
            ),
            SizedBox(width: s(4)),
            enter(
              .28,
              SizedBox.square(
                dimension: s(44),
                child: Stack(
                  alignment: Alignment.center,
                  children: <Widget>[
                    IgnorePointer(
                      child: Container(
                        width: s(36),
                        height: s(36),
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: <Color>[
                              Color(0xFFFFF6EE),
                              LuxeColors.fieldBottom,
                            ],
                          ),
                          boxShadow: <BoxShadow>[
                            BoxShadow(
                              color: Color(0x33925A30),
                              blurRadius: 8,
                              offset: Offset(0, 3),
                            ),
                          ],
                        ),
                        child: const CustomPaint(
                          foregroundPainter:
                              GoldOutlinePainter(strokeWidth: 1.2),
                        ),
                      ),
                    ),
                    FavoriteButton(
                      active: widget.favorites.contains(widget.product.id),
                      productName: widget.product.name,
                      size: s(18),
                      onTap: () => widget.onToggleFavorite(widget.product),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTitle(HomeScale s) => ScrollReveal(
        builder: (BuildContext context, Animation<double> reveal) => Column(
          children: <Widget>[
            SizedBox(
              height: s(44),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Semantics(
                  header: true,
                  child: WrittenOnReveal(
                    text: widget.product.name,
                    size: s(37),
                    reveal: reveal,
                  ),
                ),
              ),
            ),
            GoldOrnament(width: s(210), height: s(12), progress: reveal),
          ],
        ),
      );

  Widget _buildPrice(HomeScale s) {
    final String? oldPrice = widget.product.oldPrice;
    final double? rating = widget.product.rating;
    return ScrollReveal(
      builder: (BuildContext context, Animation<double> reveal) => SizedBox(
        height: s(34),
        child: Row(
          children: <Widget>[
            Expanded(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Row(
                  children: <Widget>[
                    Text(
                      widget.product.price,
                      style: LuxeText.body(s(28), weight: FontWeight.w600),
                    ),
                    if (oldPrice != null) ...<Widget>[
                      SizedBox(width: s(11)),
                      Text(
                        oldPrice,
                        style: LuxeText.body(s(16), color: LuxeColors.hint)
                            .copyWith(decoration: TextDecoration.lineThrough),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            if (rating != null)
              RatingStars(rating: rating, size: s(16), reveal: reveal),
          ],
        ),
      ),
    );
  }

  Widget _buildBuyRow(HomeScale s, LuxePageState page) => ScrollReveal(
        builder: (BuildContext context, Animation<double> reveal) => Row(
          children: <Widget>[
            SizedBox(
              width: s(130),
              child: QuantityStepper(
                value: _quantity,
                height: s(46),
                onChanged: (int value) => setState(() => _quantity = value),
              ),
            ),
            SizedBox(width: s(14)),
            Expanded(
              child: Builder(
                key: _mainButton,
                builder: (BuildContext context) => GoldButton(
                  label: _added
                      ? 'Added'
                      : _quantity == 1
                          ? 'Add to Cart'
                          : 'Add · ${widget.product.priceOf(_quantity)}',
                  leading: _added
                      ? Icons.check_rounded
                      : Icons.shopping_cart_outlined,
                  semanticLabel: 'Add $_quantity to cart',
                  height: s(46),
                  onTap: () => _add(page, globalRectOf(context)),
                ),
              ),
            ),
          ],
        ),
      );
}

/// Small bar that rises while the main button is out of the screen.
class _StickyBar extends StatefulWidget {
  const _StickyBar({
    required this.product,
    required this.scroll,
    required this.intro,
    required this.mainButton,
    required this.added,
    required this.price,
    required this.onAdd,
  });

  final HomeProduct product;
  final ScrollController scroll;
  final Animation<double> intro;
  final GlobalKey mainButton;
  final bool added;
  final String price;
  final ValueChanged<Rect> onAdd;

  @override
  State<_StickyBar> createState() => _StickyBarState();
}

class _StickyBarState extends State<_StickyBar> {
  bool _visible = false;

  @override
  void initState() {
    super.initState();
    widget.scroll.addListener(_check);
    widget.intro.addListener(_check);
  }

  @override
  void dispose() {
    widget.scroll.removeListener(_check);
    widget.intro.removeListener(_check);
    super.dispose();
  }

  void _check() {
    final BuildContext? button = widget.mainButton.currentContext;
    // Until then, the page is still settling in its place.
    if (button == null || widget.intro.value < .6) return;
    final Rect place = globalRectOf(button);
    final EdgeInsets safe = MediaQuery.viewPaddingOf(context);
    final bool visible = place.bottom < safe.top ||
        place.bottom > MediaQuery.sizeOf(context).height - safe.bottom;
    if (visible != _visible) setState(() => _visible = visible);
  }

  @override
  Widget build(BuildContext context) {
    final HomeScale s = HomeScale.of(context);
    return IgnorePointer(
      ignoring: !_visible,
      child: ExcludeSemantics(
        excluding: !_visible,
        child: AnimatedSlide(
          offset: Offset(0, _visible ? 0 : 1.8),
          duration: const Duration(milliseconds: 460),
          curve: _visible ? Curves.easeOutBack : Curves.easeInCubic,
          child: Container(
            height: s(60),
            padding: EdgeInsets.fromLTRB(s(8), 0, s(9), 0),
            decoration: ShapeDecoration(
              shape: const StadiumBorder(
                side: BorderSide(color: LuxeColors.gold, width: 1.2),
              ),
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: <Color>[Color(0xFFFFF6EE), Color(0xFFF8E4D4)],
              ),
              shadows: <BoxShadow>[
                BoxShadow(
                  color: const Color(0x59925A30),
                  blurRadius: s(18),
                  offset: Offset(0, s(6)),
                ),
              ],
            ),
            child: Row(
              children: <Widget>[
                Container(
                  width: s(44),
                  height: s(44),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: LuxeColors.goldBright),
                    image: DecorationImage(
                      image: widget.product.image,
                      fit: BoxFit.cover,
                      alignment: Alignment.topCenter,
                    ),
                  ),
                ),
                SizedBox(width: s(10)),
                Expanded(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          widget.product.name,
                          style: LuxeText.body(s(12.5)),
                        ),
                        SizedBox(height: s(2)),
                        Text(
                          widget.price,
                          style: LuxeText.body(
                            s(15),
                            weight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(width: s(8)),
                Builder(
                  builder: (BuildContext context) => GoldButton(
                    label: widget.added ? 'Added' : 'Add to Cart',
                    leading: widget.added
                        ? Icons.check_rounded
                        : Icons.shopping_cart_outlined,
                    semanticLabel: 'Add ${widget.product.name} to cart',
                    width: s(136),
                    height: s(42),
                    onTap: () => widget.onAdd(globalRectOf(context)),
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
