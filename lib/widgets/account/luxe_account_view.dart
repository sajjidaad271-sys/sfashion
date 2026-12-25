import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../home/gold_threads.dart';
import '../home/home_controls.dart';
import '../home/home_motion.dart';
import '../home/home_nav_bar.dart';
import '../home/page_header.dart';
import '../home/script_text.dart';
import '../login/login_header.dart';
import '../login/luxe_painters.dart';
import '../login/luxe_theme.dart';
import 'account_menu.dart';
import 'account_models.dart';
import 'account_profile_card.dart';

/// The complete account page, without any business logic.
class LuxeAccountView extends StatefulWidget {
  const LuxeAccountView({
    super.key,
    required this.user,
    required this.items,
    required this.moreItems,
    required this.cartCount,
    required this.onEditProfile,
    required this.onChangePhoto,
    required this.onSignIn,
    required this.onLogOut,
    required this.onBanner,
    required this.onTab,
  });

  static const String background = 'images/account/account_bg.jpg';

  /// Null for a guest.
  final AccountUser? user;

  /// The five lines of the design, then the ones under the ornament.
  final List<AccountItem> items;
  final List<AccountItem> moreItems;
  final int cartCount;
  final VoidCallback onEditProfile;
  final VoidCallback onChangePhoto;
  final VoidCallback onSignIn;
  final VoidCallback onLogOut;
  final VoidCallback onBanner;

  /// 0 Home, 1 Categories, 2 Favorites, 3 Cart, 4 Account.
  final ValueChanged<int> onTab;

  @override
  State<LuxeAccountView> createState() => _LuxeAccountViewState();
}

class _LuxeAccountViewState extends State<LuxeAccountView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _intro = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2800),
  )..addListener(_onIntro);

  final ScrollController _scroll = ScrollController();
  final ValueNotifier<bool> _ready = ValueNotifier<bool>(false);
  final GlobalKey _cartKey = GlobalKey();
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
          AccountProfileCard.avatarAsset,
          AccountProfileCard.flowerAsset,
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
                          index: 4,
                          cartCount: widget.cartCount,
                          cartKey: _cartKey,
                          onTab: widget.onTab,
                        ),
                      ),
                    ),
                  ),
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
          padding: EdgeInsets.symmetric(horizontal: s(18)),
          child: child,
        );

    return Column(
      children: <Widget>[
        inset(
          PageHeader(
            intro: _intro,
            title: 'My Account',
            subtitle: 'Manage your account',
          ),
        ),
        SizedBox(height: s(18)),
        AccountProfileCard(
          user: widget.user,
          onEdit: widget.onEditProfile,
          onPhoto: widget.onChangePhoto,
          onSignIn: widget.onSignIn,
        ),
        GoldFlourish(height: s(36)),
        inset(AccountMenu(items: widget.items)),
        if (widget.moreItems.isNotEmpty) ...<Widget>[
          GoldFlourish(height: s(36), style: FlourishStyle.trailingRight),
          inset(AccountMenu(items: widget.moreItems)),
        ],
        SizedBox(height: s(20)),
        inset(_LifestyleBanner(onTap: widget.onBanner)),
        if (widget.user != null) ...<Widget>[
          SizedBox(height: s(18)),
          ScrollReveal(
            builder: (BuildContext context, Animation<double> reveal) =>
                CreamButton(
              onTap: widget.onLogOut,
              semanticLabel: 'Log Out',
              height: s(38),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: s(26)),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Icon(
                      Icons.logout_rounded,
                      size: s(17),
                      color: LuxeColors.icon,
                    ),
                    SizedBox(width: s(8)),
                    Text('Log Out', style: LuxeText.body(s(13.5))),
                  ],
                ),
              ),
            ),
          ),
        ],
        SizedBox(height: s(12)),
      ],
    );
  }
}

/// "Fashion is a lifestyle" picture that leans towards the finger.
class _LifestyleBanner extends StatelessWidget {
  const _LifestyleBanner({required this.onTap});

  static const AssetImage _photo = AssetImage('images/account/banner.jpg');

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final HomeScale s = HomeScale.of(context);
    return ScrollReveal(
      builder: (BuildContext context, Animation<double> reveal) => LuxeTilt(
        radius: s(24),
        maxTilt: .08,
        semanticLabel: 'S FASHION, Fashion is a lifestyle',
        onTap: onTap,
        builder: (BuildContext context, Animation<double> hover) =>
            StitchedCard(
          progress: reveal,
          radius: s(24),
          child: SizedBox(
            height: s(113),
            child: Stack(
              fit: StackFit.expand,
              children: <Widget>[
                ClipRect(
                  child: ScaleTransition(
                    scale: hover.drive(Tween<double>(begin: 1.02, end: 1.08)),
                    child: const ShimmerImage(image: _photo),
                  ),
                ),
                Align(
                  alignment: const Alignment(.44, -.1),
                  child: ExcludeSemantics(
                    child: SizedBox(
                      width: s(172),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            WrittenOnReveal(
                              text: 'S Fashion',
                              size: s(32),
                              reveal: reveal,
                            ),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                WrittenOnReveal(
                                  text: 'Fashion is a lifestyle',
                                  size: s(19),
                                  reveal: reveal,
                                  shimmer: false,
                                ),
                                LuxeHeart(size: s(13), color: LuxeColors.icon),
                              ],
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
