import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../account/luxe_account_view.dart';
import '../home/cart_flight.dart';
import '../home/home_models.dart';
import '../home/home_motion.dart';
import '../login/luxe_theme.dart';

/// What every page of the shop needs: the background, the entrance, the
/// scroll and the products flying to the cart.
class LuxePage extends StatefulWidget {
  const LuxePage({
    super.key,
    required this.assets,
    required this.content,
    this.bottom,
    this.bottomSpace = 92,
    this.resizes = false,
  });

  /// Pictures to load before the entrance starts.
  final List<String> assets;
  final Widget Function(BuildContext context, LuxePageState page) content;

  /// Bar that floats above the content.
  final Widget Function(BuildContext context, LuxePageState page)? bottom;

  /// Room left under the content for [bottom].
  final double bottomSpace;

  /// True for a page with fields, which must stay above the keyboard.
  final bool resizes;

  @override
  State<LuxePage> createState() => LuxePageState();
}

class LuxePageState extends State<LuxePage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _intro = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2800),
  )..addListener(_onIntro);

  final ScrollController scroll = ScrollController();
  final ValueNotifier<bool> _ready = ValueNotifier<bool>(false);
  final GlobalKey<CartFlightLayerState> _flights =
      GlobalKey<CartFlightLayerState>();

  /// Give it to the cart icon: the products fly there.
  final GlobalKey cartKey = GlobalKey();

  /// Pieces still flying, not counted on the badge yet.
  int flying = 0;
  bool _started = false;

  /// Entrance of the page, from 0 to 1.
  Animation<double> get intro => _intro;

  /// A part of the entrance.
  Animation<double> step(double from, double to, Curve curve) =>
      _intro.drive(CurveTween(curve: Interval(from, to, curve: curve)));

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
        for (final String asset in <String>[
          LuxeAccountView.background,
          ...widget.assets,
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

  /// Sends the picture of [product] to the cart icon.
  void fly(HomeProduct product, Rect from, {int quantity = 1}) {
    final BuildContext? cart = cartKey.currentContext;
    final CartFlightLayerState? layer = _flights.currentState;
    if (cart == null || layer == null) return;
    setState(() => flying += quantity);
    layer.launch(
      image: product.image,
      from: from,
      to: globalRectOf(cart),
      onLanded: () => setState(() => flying -= quantity),
    );
  }

  @override
  void dispose() {
    _intro.dispose();
    scroll.dispose();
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
            scroll: scroll,
            ready: _ready,
            child: Scaffold(
              backgroundColor: LuxeColors.champagne,
              // Without fields, the keyboard covers the bar.
              resizeToAvoidBottomInset: widget.resizes,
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
                    controller: scroll,
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    physics: const BouncingScrollPhysics(
                      parent: AlwaysScrollableScrollPhysics(),
                    ),
                    padding: EdgeInsets.only(
                      top: safe.top + s(4),
                      bottom: safe.bottom + s(widget.bottomSpace),
                    ),
                    child: Center(
                      child: SizedBox(
                        width: s.contentWidth,
                        child: Builder(
                          builder: (BuildContext context) =>
                              widget.content(context, this),
                        ),
                      ),
                    ),
                  ),
                  if (widget.bottom != null)
                    Align(
                      alignment: Alignment.bottomCenter,
                      child: Padding(
                        padding: EdgeInsets.only(bottom: safe.bottom + s(12)),
                        child: SizedBox(
                          width: s.contentWidth - s(16),
                          child: Builder(
                            builder: (BuildContext context) =>
                                widget.bottom!(context, this),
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
}

/// True when the page is wider than its content, as on a tablet. The flowers
/// cut by the edge of the screen are hidden there.
bool isWiderThanContent(BuildContext context) =>
    MediaQuery.sizeOf(context).width > HomeScale.of(context).contentWidth;
