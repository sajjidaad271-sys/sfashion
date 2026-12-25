import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../login/login_header.dart';
import '../login/luxe_theme.dart';
import 'cart_flight.dart';
import 'gold_threads.dart';
import 'hero_section.dart';
import 'home_controls.dart';
import 'home_header.dart';
import 'home_models.dart';
import 'home_motion.dart';
import 'home_nav_bar.dart';
import 'look_section.dart';
import 'offer_section.dart';
import 'script_text.dart';
import 'shop_sections.dart';

/// The complete home page, without any business logic.
class LuxeHomeView extends StatefulWidget {
  const LuxeHomeView({
    super.key,
    required this.content,
    required this.actions,
    required this.cartCount,
    required this.favorites,
    this.tab = 0,
  });

  static const String background = 'images/home/home_bg.jpg';

  final HomeContent content;
  final HomeActions actions;
  final int cartCount;

  /// Ids of the favorite products.
  final Set<String> favorites;
  final int tab;

  @override
  State<LuxeHomeView> createState() => _LuxeHomeViewState();
}

class _LuxeHomeViewState extends State<LuxeHomeView>
    with SingleTickerProviderStateMixin {
  /// Moment of the entrance when the sections start to appear.
  static const double _readyAt = .14;

  late final AnimationController _intro = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3400),
  )..addListener(_onIntro);

  final ScrollController _scroll = ScrollController();
  final ValueNotifier<bool> _ready = ValueNotifier<bool>(false);
  final ValueNotifier<bool> _compact = ValueNotifier<bool>(false);

  final GlobalKey _cartKey = GlobalKey();
  final GlobalKey<CartFlightLayerState> _flights =
      GlobalKey<CartFlightLayerState>();

  /// Products still flying are not counted on the badge yet.
  int _flying = 0;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
  }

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
        for (final ImageProvider image in <ImageProvider>[
          const AssetImage(LuxeHomeView.background),
          const AssetImage(AnimatedLogo.emblem),
          const AssetImage(AnimatedLogo.wordmark),
          const AssetImage(AnimatedLogo.ornament),
          if (widget.content.slides.isNotEmpty)
            widget.content.slides.first.image,
        ])
          precacheImage(image, context),
      ]),
      Future<void>.delayed(const Duration(milliseconds: 900)),
    ]);
    if (mounted) _intro.forward();
  }

  void _onIntro() {
    if (!_ready.value && _intro.value >= _readyAt) _ready.value = true;
  }

  void _onScroll() => _compact.value = _scroll.offset > 150;

  @override
  void dispose() {
    _intro.dispose();
    _scroll.dispose();
    _ready.dispose();
    _compact.dispose();
    super.dispose();
  }

  void _addToCart(HomeProduct product, Rect from) {
    widget.actions.onAddToCart(product);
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

  @override
  Widget build(BuildContext context) {
    final EdgeInsets safe = MediaQuery.viewPaddingOf(context);
    final HomeScale s = HomeScale.of(context);
    final int cartCount = (widget.cartCount - _flying).clamp(0, 9999);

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
                      image: AssetImage(LuxeHomeView.background),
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
                        child: _buildSections(s, cartCount),
                      ),
                    ),
                  ),
                  Align(
                    alignment: Alignment.topCenter,
                    child: ValueListenableBuilder<bool>(
                      valueListenable: _compact,
                      builder:
                          (BuildContext context, bool visible, Widget? child) =>
                              CompactBar(
                        visible: visible,
                        hints: widget.content.searchHints,
                        onSearch: widget.actions.onSearch,
                        onFilter: widget.actions.onFilter,
                        onLogo: () => _scroll.animateTo(
                          0,
                          duration: const Duration(milliseconds: 900),
                          curve: Curves.easeInOutCubic,
                        ),
                      ),
                    ),
                  ),
                  Align(
                    alignment: Alignment.bottomCenter,
                    child: Padding(
                      padding: EdgeInsets.only(bottom: safe.bottom + s(12)),
                      child: SlideTransition(
                        position: _intro.drive(
                          Tween<Offset>(
                            begin: const Offset(0, 2.4),
                            end: Offset.zero,
                          ).chain(
                            CurveTween(
                              curve: const Interval(
                                .22,
                                .55,
                                curve: Curves.easeOutBack,
                              ),
                            ),
                          ),
                        ),
                        child: SizedBox(
                          width: s.contentWidth - s(16),
                          child: HomeNavBar(
                            index: widget.tab,
                            cartCount: cartCount,
                            cartKey: _cartKey,
                            onTab: widget.actions.onTab,
                          ),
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

  Widget _buildSections(HomeScale s, int cartCount) {
    final HomeContent content = widget.content;
    final HomeActions actions = widget.actions;
    final EdgeInsets side = EdgeInsets.symmetric(horizontal: s(14));
    Widget inset(Widget child) => Padding(padding: side, child: child);

    return Column(
      children: <Widget>[
        inset(
          HomeHeader(
            intro: _intro,
            greeting: content.greeting,
            tagline: content.tagline,
            cartCount: cartCount,
            onNotifications: actions.onNotifications,
            onCart: actions.onCart,
          ),
        ),
        SizedBox(height: s(6)),
        inset(
          ScrollReveal(
            builder: (BuildContext context, Animation<double> reveal) =>
                HomeSearchBar(
              hints: content.searchHints,
              onSearch: actions.onSearch,
              onFilter: actions.onFilter,
            ),
          ),
        ),
        SizedBox(height: s(10)),
        inset(HeroSection(slides: content.slides, onSlide: actions.onSlide)),

        GoldFlourish(
          height: s(44),
        ),
        inset(
          SectionTitle(
            title: 'Explore Categories',
            onViewAll: actions.onAllCategories,
          ),
        ),
        SizedBox(height: s(7)),
        inset(
          CategorySection(
            categories: content.categories,
            onCategory: actions.onCategory,
          ),
        ),

        GoldFlourish(
          height: s(44),
          style: FlourishStyle.trailingRight,
        ),
        inset(
          SectionTitle(
            title: 'Featured Collection',
            onViewAll: actions.onAllProducts,
          ),
        ),
        SizedBox(height: s(7)),
        inset(
          FeaturedSection(
            products: content.featured,
            favorites: widget.favorites,
            onProduct: actions.onProduct,
            onToggleFavorite: actions.onToggleFavorite,
            onAddToCart: _addToCart,
          ),
        ),

        GoldFlourish(
          height: s(46),
        ),
        RibbonMarquee(words: content.ribbon),
        SizedBox(height: s(26)),
        inset(const SectionTitle(title: 'Shop the Look')),
        SizedBox(height: s(7)),
        inset(
          LookSection(
            image: content.lookImage,
            points: content.look,
            onProduct: actions.onProduct,
            onAddToCart: _addToCart,
          ),
        ),

        GoldFlourish(
          height: s(46),
          style: FlourishStyle.trailingLeft,
        ),
        inset(const SectionTitle(title: 'Find Your Shade')),
        SizedBox(height: s(7)),
        inset(
          ShadeSection(
            products: content.shades,
            favorites: widget.favorites,
            onProduct: actions.onProduct,
            onToggleFavorite: actions.onToggleFavorite,
            onAddToCart: _addToCart,
          ),
        ),

        GoldFlourish(
          height: s(46),
        ),
        inset(
          OfferSection(endsAt: content.offerEndsAt, onTap: actions.onOffers),
        ),

        GoldFlourish(
          height: s(50),
          style: FlourishStyle.trailingRight,
        ),
        inset(PromiseSection(promises: content.promises)),

        GoldHeart(height: s(100)),
        ScrollReveal(
          builder: (BuildContext context, Animation<double> reveal) =>
              WrittenOnReveal(
            text: 'Sewn with love, for you',
            size: s(27),
            reveal: reveal,
            shimmer: false,
          ),
        ),
        Text(
          'S FASHION',
          style: LuxeText.body(s(10.5), color: LuxeColors.goldDeep)
              .copyWith(letterSpacing: s(3)),
        ),
      ],
    );
  }
}
