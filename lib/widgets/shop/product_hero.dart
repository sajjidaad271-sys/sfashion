import 'package:flutter/material.dart';

import '../home/home_models.dart';
import '../home/script_text.dart';

/// The photo of a product, shared by its card and its page.
///
/// While the page opens, the photo leaves the card, grows and settles in the
/// gallery; going back does the opposite.
class ProductHero extends StatelessWidget {
  const ProductHero({
    super.key,
    required this.tag,
    required this.product,
    required this.child,
  });

  /// Null when the photo should stay where it is.
  final Object? tag;
  final HomeProduct product;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final Object? tag = this.tag;
    if (tag == null) return child;
    return Hero(
      tag: tag,
      flightShuttleBuilder: (
        BuildContext context,
        Animation<double> animation,
        HeroFlightDirection direction,
        BuildContext from,
        BuildContext to,
      ) =>
          _TravellingPhoto(product: product, animation: animation),
      child: child,
    );
  }
}

class _TravellingPhoto extends StatelessWidget {
  const _TravellingPhoto({required this.product, required this.animation});

  final HomeProduct product;

  /// 0 on the card, 1 on the page, in both directions.
  final Animation<double> animation;

  @override
  Widget build(BuildContext context) {
    final ImageProvider last =
        product.photos.isEmpty ? product.image : product.photos.first.image;
    return AnimatedBuilder(
      animation: animation,
      builder: (BuildContext context, Widget? child) => ClipRRect(
        borderRadius: BorderRadius.circular(18 + 8 * animation.value),
        child: child,
      ),
      child: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          ShimmerImage(image: product.image, alignment: Alignment.topCenter),
          if (last != product.image)
            FadeTransition(
              opacity: animation.drive(
                CurveTween(curve: const Interval(.35, .9)),
              ),
              child: ShimmerImage(image: last, alignment: Alignment.topCenter),
            ),
          GoldShimmer(progress: animation),
        ],
      ),
    );
  }
}
