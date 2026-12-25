import 'package:flutter/material.dart';

import '../login/luxe_theme.dart';
import '../shop/product_hero.dart';
import 'gold_threads.dart';
import 'home_controls.dart';
import 'home_models.dart';
import 'home_motion.dart';
import 'script_text.dart';

/// Adds a product to the cart; [from] is where its picture starts flying.
typedef AddToCart = void Function(HomeProduct product, Rect from);

/// Photo that slowly comes closer while its card is hovered.
class HoverPhoto extends StatelessWidget {
  const HoverPhoto({
    super.key,
    required this.image,
    required this.hover,
    this.alignment = Alignment.center,
  });

  final ImageProvider image;
  final Animation<double> hover;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) => ClipRect(
        child: ScaleTransition(
          scale: hover.drive(Tween<double>(begin: 1.03, end: 1.13)),
          child: ShimmerImage(image: image, alignment: alignment),
        ),
      );
}

class CategorySection extends StatelessWidget {
  const CategorySection({
    super.key,
    required this.categories,
    required this.onCategory,
  });

  final List<HomeCategory> categories;
  final ValueChanged<HomeCategory> onCategory;

  @override
  Widget build(BuildContext context) {
    final HomeScale s = HomeScale.of(context);
    return SizedBox(
      height: s(92),
      child: Row(
        children: <Widget>[
          for (int i = 0; i < categories.length; i++) ...<Widget>[
            if (i > 0) SizedBox(width: s(9)),
            Expanded(
              child: ScrollReveal(
                delay: i * 110,
                builder: (BuildContext context, Animation<double> reveal) =>
                    LuxeTilt(
                  radius: s(17),
                  maxTilt: .2,
                  semanticLabel: categories[i].name,
                  onTap: () => onCategory(categories[i]),
                  builder: (BuildContext context, Animation<double> hover) =>
                      StitchedCard(
                    progress: reveal,
                    radius: s(17),
                    child: Column(
                      children: <Widget>[
                        Expanded(
                          child: SizedBox(
                            width: double.infinity,
                            child: HoverPhoto(
                              image: categories[i].image,
                              hover: hover,
                            ),
                          ),
                        ),
                        SizedBox(
                          height: s(26),
                          child: _UnderlinedLabel(
                            text: categories[i].name,
                            hover: hover,
                            size: s(11.5),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Label with a gold line that is sewn under it on hover.
class _UnderlinedLabel extends StatelessWidget {
  const _UnderlinedLabel({
    required this.text,
    required this.hover,
    required this.size,
  });

  final String text;
  final Animation<double> hover;
  final double size;

  @override
  Widget build(BuildContext context) => FittedBox(
        fit: BoxFit.scaleDown,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: size * .5),
          child: IntrinsicWidth(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Text(
                  text,
                  textAlign: TextAlign.center,
                  style: LuxeText.body(size),
                ),
                AnimatedBuilder(
                  animation: hover,
                  builder: (BuildContext context, Widget? child) =>
                      Transform.scale(scaleX: hover.value, child: child),
                  child: Container(height: 1.4, color: LuxeColors.gold),
                ),
              ],
            ),
          ),
        ),
      );
}

/// The two-column grid of the featured collection.
class FeaturedSection extends StatelessWidget {
  const FeaturedSection({
    super.key,
    required this.products,
    required this.favorites,
    required this.onProduct,
    required this.onToggleFavorite,
    required this.onAddToCart,
  });

  final List<HomeProduct> products;
  final Set<String> favorites;
  final OpenProduct onProduct;
  final ValueChanged<HomeProduct> onToggleFavorite;
  final AddToCart onAddToCart;

  @override
  Widget build(BuildContext context) {
    final HomeScale s = HomeScale.of(context);
    return Column(
      children: <Widget>[
        for (int i = 0; i < products.length; i += 2)
          Padding(
            padding: EdgeInsets.only(top: i == 0 ? 0 : s(11)),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                for (int j = i; j < i + 2; j++) ...<Widget>[
                  if (j > i) SizedBox(width: s(11)),
                  Expanded(
                    child: j < products.length
                        ? ProductCard(
                            product: products[j],
                            photoHeight: s(112),
                            delay: (j - i) * 140,
                            favorite: favorites.contains(products[j].id),
                            heroTag: 'featured-${products[j].id}',
                            onTap: () => onProduct(
                              products[j],
                              'featured-${products[j].id}',
                            ),
                            onToggleFavorite: () =>
                                onToggleFavorite(products[j]),
                            onAddToCart: onAddToCart,
                          )
                        : const SizedBox.shrink(),
                  ),
                ],
              ],
            ),
          ),
      ],
    );
  }
}

class ProductCard extends StatelessWidget {
  const ProductCard({
    super.key,
    required this.product,
    required this.photoHeight,
    required this.favorite,
    required this.onTap,
    required this.onToggleFavorite,
    required this.onAddToCart,
    this.heroTag,
    this.delay = 0,
  });

  final HomeProduct product;

  /// Lets the photo travel to the page of the product.
  final Object? heroTag;
  final double photoHeight;
  final bool favorite;
  final VoidCallback onTap;
  final VoidCallback onToggleFavorite;
  final AddToCart onAddToCart;
  final int delay;

  @override
  Widget build(BuildContext context) {
    final HomeScale s = HomeScale.of(context);
    final double footer = s(48);

    return ScrollReveal(
      delay: delay,
      builder: (BuildContext context, Animation<double> reveal) => LuxeTilt(
        radius: s(18),
        semanticLabel: '${product.name}, ${product.price}',
        onTap: onTap,
        foreground: Stack(
          children: <Widget>[
            Positioned(
              right: 0,
              top: 0,
              child: FavoriteButton(
                active: favorite,
                productName: product.name,
                size: s(17),
                onTap: onToggleFavorite,
              ),
            ),
            Positioned(
              right: s(8),
              bottom: s(9),
              child: Builder(
                builder: (BuildContext context) => GoldButton(
                  icon: Icons.add_shopping_cart_rounded,
                  semanticLabel: 'Add ${product.name} to cart',
                  width: s(42),
                  height: s(29),
                  onTap: () => onAddToCart(product, globalRectOf(context)),
                ),
              ),
            ),
          ],
        ),
        builder: (BuildContext context, Animation<double> hover) =>
            StitchedCard(
          progress: reveal,
          radius: s(18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              SizedBox(
                height: photoHeight,
                child: Stack(
                  fit: StackFit.expand,
                  children: <Widget>[
                    ProductHero(
                      tag: heroTag,
                      product: product,
                      child: HoverPhoto(
                        image: product.image,
                        hover: hover,
                        alignment: Alignment.topCenter,
                      ),
                    ),
                    if (product.badge != null)
                      Positioned(
                        left: s(8),
                        top: s(8),
                        child: _Badge(text: product.badge!, size: s(10)),
                      ),
                  ],
                ),
              ),
              SizedBox(
                height: footer,
                child: Padding(
                  padding: EdgeInsets.fromLTRB(s(11), 0, s(54), 0),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(product.name, style: LuxeText.body(s(11.5))),
                        SizedBox(height: s(2)),
                        Text(
                          product.price,
                          style: LuxeText.body(
                            s(13.5),
                            weight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.text, required this.size});

  final String text;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
        padding: EdgeInsets.symmetric(
          horizontal: size * .7,
          vertical: size * .3,
        ),
        decoration: const ShapeDecoration(
          shape: StadiumBorder(),
          gradient: LinearGradient(
            colors: <Color>[Color(0xFFC98A35), LuxeColors.goldDeep],
          ),
        ),
        child: Text(
          text,
          style: LuxeText.body(size, color: LuxeColors.goldWhite),
        ),
      );
}

/// Filter by colour family. The thread around the chosen shade is animated.
class ShadeSection extends StatefulWidget {
  const ShadeSection({
    super.key,
    required this.products,
    required this.favorites,
    required this.onProduct,
    required this.onToggleFavorite,
    required this.onAddToCart,
  });

  final List<HomeProduct> products;
  final Set<String> favorites;
  final OpenProduct onProduct;
  final ValueChanged<HomeProduct> onToggleFavorite;
  final AddToCart onAddToCart;

  @override
  State<ShadeSection> createState() => _ShadeSectionState();
}

class _ShadeSectionState extends State<ShadeSection> {
  HomeShade? _shade;

  @override
  Widget build(BuildContext context) {
    final HomeScale s = HomeScale.of(context);
    final List<HomeProduct> shown = widget.products
        .where((HomeProduct p) => _shade == null || p.shade == _shade)
        .toList(growable: false);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        ScrollReveal(
          builder: (BuildContext context, Animation<double> reveal) =>
              FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Row(
              children: <Widget>[
                _ShadeChip(
                  label: 'All',
                  colors: const <Color>[
                    Color(0xFFF7EBDD),
                    Color(0xFFC9996B),
                    Color(0xFF5B2E16),
                  ],
                  selected: _shade == null,
                  onTap: () => setState(() => _shade = null),
                ),
                for (final HomeShade shade in HomeShade.values)
                  _ShadeChip(
                    label: shade.label,
                    colors: <Color>[shade.color, shade.color],
                    selected: _shade == shade,
                    onTap: () => setState(() => _shade = shade),
                  ),
              ],
            ),
          ),
        ),
        SizedBox(height: s(10)),
        SizedBox(
          height: s(166),
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 460),
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeInOut,
            transitionBuilder: (Widget child, Animation<double> animation) =>
                FadeTransition(
              opacity: animation,
              child: SlideTransition(
                position: animation.drive(
                  Tween<Offset>(
                    begin: const Offset(.08, 0),
                    end: Offset.zero,
                  ),
                ),
                child: child,
              ),
            ),
            child: DragWithMouse(
              key: ValueKey<HomeShade?>(_shade),
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                clipBehavior: Clip.none,
                physics: const BouncingScrollPhysics(),
                itemCount: shown.length,
                separatorBuilder: (_, __) => SizedBox(width: s(10)),
                itemBuilder: (BuildContext context, int index) => SizedBox(
                  width: s(142),
                  child: Align(
                    alignment: Alignment.topCenter,
                    child: ProductCard(
                      product: shown[index],
                      photoHeight: s(108),
                      delay: (index * 110).clamp(0, 330),
                      favorite: widget.favorites.contains(shown[index].id),
                      heroTag: 'shade-${_shade?.name}-${shown[index].id}',
                      onTap: () => widget.onProduct(
                        shown[index],
                        'shade-${_shade?.name}-${shown[index].id}',
                      ),
                      onToggleFavorite: () =>
                          widget.onToggleFavorite(shown[index]),
                      onAddToCart: widget.onAddToCart,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _ShadeChip extends StatelessWidget {
  const _ShadeChip({
    required this.label,
    required this.colors,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final List<Color> colors;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final HomeScale s = HomeScale.of(context);
    return Padding(
      padding: EdgeInsets.only(right: s(8)),
      child: Semantics(
        button: true,
        selected: selected,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(s(20)),
            splashColor: const Color(0x33C58B46),
            highlightColor: const Color(0x14C58B46),
            hoverColor: const Color(0x1FC58B46),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeOutCubic,
              padding: EdgeInsets.fromLTRB(s(5), s(5), s(12), s(5)),
              decoration: ShapeDecoration(
                shape: StadiumBorder(
                  side: BorderSide(
                    color:
                        selected ? LuxeColors.goldDeep : LuxeColors.divider,
                    width: selected ? 1.6 : 1,
                  ),
                ),
                color: selected
                    ? const Color(0xFFFFF3E6)
                    : const Color(0x00FFF3E6),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  AnimatedScale(
                    scale: selected ? 1 : .82,
                    duration: const Duration(milliseconds: 420),
                    curve: Curves.easeOutBack,
                    child: Container(
                      width: s(20),
                      height: s(20),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(colors: colors),
                        border: Border.all(color: LuxeColors.gold),
                      ),
                    ),
                  ),
                  SizedBox(width: s(6)),
                  Text(label, style: LuxeText.body(s(11.5))),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
