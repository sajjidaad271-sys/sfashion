import 'package:flutter/material.dart';

import '../favorites/favorite_card.dart';
import '../home/gold_threads.dart';
import '../home/home_controls.dart';
import '../home/home_models.dart';
import '../home/home_motion.dart';
import '../home/script_text.dart';
import '../login/luxe_theme.dart';
import '../shop/product_hero.dart';

/// Large photo of the product. A swipe moves like a camera to the next view:
/// it glides and comes closer inside one photo, or melts into another one.
/// A tap opens the photo on the whole screen.
class ProductGallery extends StatefulWidget {
  const ProductGallery({
    super.key,
    required this.product,
    required this.height,
    required this.intro,
    required this.index,
    required this.onIndex,
    this.heroTag,
  });

  final HomeProduct product;
  final double height;

  /// Draws the gold border and the seal.
  final Animation<double> intro;
  final int index;
  final ValueChanged<int> onIndex;
  final Object? heroTag;

  /// The photos of [product], or views of its only picture.
  static List<ProductPhoto> photosOf(HomeProduct product) =>
      product.photos.isNotEmpty
          ? product.photos
          : <ProductPhoto>[
              ProductPhoto(product.image),
              ProductPhoto(
                product.image,
                zoom: 1.6,
                focus: const Alignment(0, -.9),
              ),
              ProductPhoto(
                product.image,
                zoom: 1.7,
                focus: const Alignment(0, .8),
              ),
            ];

  @override
  State<ProductGallery> createState() => _ProductGalleryState();
}

class _ProductGalleryState extends State<ProductGallery>
    with SingleTickerProviderStateMixin {
  late final AnimationController _move = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
    value: 1,
  );
  late final Animation<double> _eased =
      _move.drive(CurveTween(curve: Curves.easeInOutCubic));
  late final List<ProductPhoto> _photos =
      ProductGallery.photosOf(widget.product);
  late ProductPhoto _from = _photos[widget.index];

  @override
  void didUpdateWidget(ProductGallery old) {
    super.didUpdateWidget(old);
    if (old.index == widget.index) return;
    // Leaves from where the camera is, even in the middle of a move.
    final ProductPhoto last = _photos[old.index];
    final double t = _eased.value;
    _from = _from.image == last.image
        ? ProductPhoto(
            last.image,
            zoom: _from.zoom + (last.zoom - _from.zoom) * t,
            focus: Alignment.lerp(_from.focus, last.focus, t)!,
          )
        : last;
    if (MediaQuery.disableAnimationsOf(context)) {
      _move.value = 1;
    } else {
      _move.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _move.dispose();
    super.dispose();
  }

  void _swipe(DragEndDetails details) {
    final double speed = details.primaryVelocity ?? 0;
    if (speed.abs() < 80) return;
    final int next = widget.index + (speed < 0 ? 1 : -1);
    if (next >= 0 && next < _photos.length) widget.onIndex(next);
  }

  void _open() => Navigator.push(
        context,
        PageRouteBuilder<void>(
          opaque: false,
          transitionDuration: const Duration(milliseconds: 420),
          reverseTransitionDuration: const Duration(milliseconds: 280),
          pageBuilder: (_, __, ___) =>
              _FullPhoto(image: _photos[widget.index].image),
          transitionsBuilder: (_, Animation<double> animation, __, child) =>
              FadeTransition(
            opacity: animation,
            child: ScaleTransition(
              scale: animation.drive(
                Tween<double>(begin: .94, end: 1)
                    .chain(CurveTween(curve: Curves.easeOutCubic)),
              ),
              child: child,
            ),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final HomeScale s = HomeScale.of(context);
    final String? discount = widget.product.discount;
    final Animation<double> border = widget.intro.drive(
      CurveTween(curve: const Interval(.12, .62, curve: Curves.easeInOut)),
    );

    return SizedBox(
      height: widget.height,
      child: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          StitchedCard(
            progress: border,
            radius: s(26),
            shadow: true,
            child: ProductHero(
              tag: widget.heroTag,
              product: widget.product,
              child: AnimatedBuilder(
                animation: _eased,
                builder: (BuildContext context, Widget? child) => _camera(),
              ),
            ),
          ),
          Positioned.fill(
            child: Semantics(
              button: true,
              label: '${widget.product.name}, photo ${widget.index + 1} '
                  'of ${_photos.length}',
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: _open,
                onHorizontalDragEnd: _swipe,
              ),
            ),
          ),
          if (discount != null)
            Positioned(
              left: s(14),
              top: s(16),
              child: IgnorePointer(
                child: DiscountSeal(
                  text: discount,
                  size: s(54),
                  reveal: widget.intro.drive(
                    CurveTween(
                      curve: const Interval(.3, .7, curve: Curves.easeOutCubic),
                    ),
                  ),
                ),
              ),
            ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                for (int i = 0; i < _photos.length; i++)
                  _Dot(
                    active: i == widget.index,
                    label: 'Photo ${i + 1}',
                    onTap: () => widget.onIndex(i),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _camera() {
    final ProductPhoto to = _photos[widget.index];
    final double t = _eased.value;
    if (_from.image != to.image && t < 1) {
      return Stack(
        fit: StackFit.expand,
        children: <Widget>[
          _view(_from.image, _from.zoom + .06 * t, _from.focus),
          Opacity(
            opacity: t,
            child: _view(to.image, to.zoom + .06 * (1 - t), to.focus),
          ),
        ],
      );
    }
    return _view(
      to.image,
      _from.image == to.image ? _from.zoom + (to.zoom - _from.zoom) * t : to.zoom,
      _from.image == to.image
          ? Alignment.lerp(_from.focus, to.focus, t)!
          : to.focus,
    );
  }

  Widget _view(ImageProvider image, double zoom, Alignment focus) => ClipRect(
        child: Transform.scale(
          scale: zoom,
          alignment: focus,
          child: SizedBox.expand(
            child: ShimmerImage(image: image, alignment: Alignment.topCenter),
          ),
        ),
      );
}

class _Dot extends StatelessWidget {
  const _Dot({required this.active, required this.label, required this.onTap});

  final bool active;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final HomeScale s = HomeScale.of(context);
    return Semantics(
      button: true,
      selected: active,
      label: label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.fromLTRB(s(4), s(16), s(4), s(11)),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 420),
            curve: Curves.easeOutCubic,
            width: s(active ? 20 : 9),
            height: s(9),
            decoration: ShapeDecoration(
              shape: StadiumBorder(
                side: BorderSide(
                  color: active ? LuxeColors.goldBright : LuxeColors.gold,
                  width: .8,
                ),
              ),
              color: active ? LuxeColors.buttonMid : const Color(0xD9FFF3E6),
            ),
          ),
        ),
      ),
    );
  }
}

/// The photo on the whole screen; two fingers bring it closer.
class _FullPhoto extends StatelessWidget {
  const _FullPhoto({required this.image});

  final ImageProvider image;

  @override
  Widget build(BuildContext context) {
    final HomeScale s = HomeScale.of(context);
    return Scaffold(
      backgroundColor: const Color(0xF2F5DDCA),
      body: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          InteractiveViewer(
            maxScale: 4,
            child: ShimmerImage(image: image, fit: BoxFit.contain),
          ),
          SafeArea(
            child: Align(
              alignment: Alignment.topRight,
              child: Padding(
                padding: EdgeInsets.all(s(14)),
                child: CreamButton(
                  onTap: () => Navigator.maybePop(context),
                  semanticLabel: 'Close the photo',
                  width: s(40),
                  height: s(40),
                  child: Icon(
                    Icons.close_rounded,
                    size: s(22),
                    color: LuxeColors.icon,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
