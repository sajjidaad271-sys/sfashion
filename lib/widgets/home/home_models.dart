import 'package:flutter/material.dart';

import '../shop/catalog_data.dart';
import '../shop/money.dart';

/// Colour family used by the shade filter.
enum HomeShade {
  caramel('Caramel', Color(0xFFC9996B)),
  chocolate('Chocolate', Color(0xFF5B2E16)),
  ivory('Ivory', Color(0xFFF7EBDD));

  const HomeShade(this.label, this.color);

  final String label;
  final Color color;
}

/// One view of a product: a photo, or a closer look at a part of it.
@immutable
class ProductPhoto {
  const ProductPhoto(
    this.image, {
    this.zoom = 1,
    this.focus = Alignment.center,
  });

  final ImageProvider image;
  final double zoom;

  /// The point that stays still while the photo comes closer.
  final Alignment focus;
}

@immutable
class ProductColor {
  const ProductColor(this.name, this.color, {this.photo});

  final String name;
  final Color color;

  /// Number of the photo to show when this colour is chosen.
  final int? photo;
}

@immutable
class HomeProduct {
  const HomeProduct({
    required this.id,
    required this.name,
    required this.price,
    required this.image,
    this.badge,
    this.shade,
    this.category,
    this.oldPrice,
    this.discount,
    this.rating,
    this.styles = const <String>{},
    this.description,
    this.photos = const <ProductPhoto>[],
    this.sizes = const <String>[],
    this.colors = const <ProductColor>[],
    this.featured = false,
  });

  final String id;
  final String name;

  /// Already formatted, for example `$120`.
  final String price;
  final ImageProvider image;
  final String? badge;
  final HomeShade? shade;

  /// Used by the filters of the favorites, for example `Dresses`.
  final String? category;

  /// Price before the discount, already formatted.
  final String? oldPrice;

  /// Text of the round seal, for example `-30%`.
  final String? discount;

  /// From 0 to 5.
  final double? rating;

  /// Used by the filters of the categories, for example `Maxi`.
  final Set<String> styles;
  final String? description;

  /// Photos of the product page. When it is empty, [image] is shown.
  final List<ProductPhoto> photos;
  final List<String> sizes;
  final List<ProductColor> colors;

  /// True when it is shown in the featured collection of the home page.
  final bool featured;

  /// [price] in cents, to sort and to add up.
  int get cents => parseCents(price) ?? 0;

  /// The price before the discount, or null.
  int? get oldCents => oldPrice == null ? null : parseCents(oldPrice!);

  String priceOf(int quantity) => formatCents(cents * quantity);

  /// The same product with [image] as its only photo.
  HomeProduct withPhoto(ImageProvider image) => HomeProduct(
        id: id,
        name: name,
        price: price,
        image: image,
        badge: badge,
        shade: shade,
        category: category,
        oldPrice: oldPrice,
        discount: discount,
        rating: rating,
        styles: styles,
        description: description,
        sizes: sizes,
        colors: colors,
        featured: featured,
      );
}

@immutable
class HomeCategory {
  const HomeCategory({
    required this.id,
    required this.name,
    required this.image,
  });

  final String id;
  final String name;
  final ImageProvider image;
}

@immutable
class HomeSlide {
  const HomeSlide({
    required this.title,
    required this.accent,
    required this.body,
    required this.button,
    required this.image,
    this.category,
    this.fullWidth = false,
  });

  /// First and second line of the handwritten title.
  final String title;
  final String accent;
  final String body;
  final String button;
  final ImageProvider image;

  /// Category opened by the button; null opens the first one.
  final String? category;

  /// True when the photo already leaves room for the text on its right.
  final bool fullWidth;
}

/// A product pinned on the "Shop the Look" photo.
@immutable
class LookPoint {
  const LookPoint({required this.position, required this.product});

  /// From (0, 0) at the top left to (1, 1) at the bottom right.
  final Offset position;
  final HomeProduct product;
}

@immutable
class HomePromise {
  const HomePromise({required this.icon, required this.label});

  final IconData icon;
  final String label;
}

/// Everything the home page shows. Build it from your services.
@immutable
class HomeContent {
  const HomeContent({
    required this.greeting,
    required this.tagline,
    required this.searchHints,
    required this.slides,
    required this.ribbon,
    required this.categories,
    required this.featured,
    required this.lookImage,
    required this.look,
    required this.shades,
    required this.promises,
    this.offerEndsAt,
  });

  /// The texts of the design, with the [products] of the shop.
  factory HomeContent.of(List<HomeProduct> products, {DateTime? offerEndsAt}) {
    // The points of the photo stay on the page while their product exists.
    LookPoint? point(Offset position, HomeProduct product) {
      for (final HomeProduct other in products) {
        if (other.id == product.id) {
          return LookPoint(position: position, product: other);
        }
      }
      return null;
    }

    return HomeContent(
      greeting: 'Hello, Beautiful',
      tagline: 'Discover your perfect style',
      searchHints: const <String>[
        'Search for clothes, shoes, bags...',
        'Try "silk blouse"',
        'Try "evening dress"',
      ],
      slides: const <HomeSlide>[
        HomeSlide(
          title: 'Elegance',
          accent: 'in Every Detail',
          body: 'Discover the latest\nfashion collection.',
          button: 'Explore Now',
          image: AssetImage('images/home/hero.jpg'),
          fullWidth: true,
        ),
        HomeSlide(
          title: 'Timeless',
          accent: 'Evenings',
          body: 'Soft silhouettes in\nrich chocolate tones.',
          button: 'See Dresses',
          category: 'Dresses',
          image: AssetImage('images/home/dress.jpg'),
        ),
        HomeSlide(
          title: 'Quiet',
          accent: 'Luxury',
          body: 'Ivory pieces that\ngo with everything.',
          button: 'See Blouses',
          category: 'Tops',
          image: AssetImage('images/home/blouse.jpg'),
        ),
      ],
      ribbon: const <String>[
        'New Season',
        'Timeless Elegance',
        'Made to Be Loved',
        'S Fashion',
      ],
      categories: const <HomeCategory>[
        HomeCategory(
          id: 'clothes',
          name: 'Clothes',
          image: AssetImage('images/home/coat.jpg'),
        ),
        HomeCategory(
          id: 'shoes',
          name: 'Shoes',
          image: AssetImage('images/home/heels.jpg'),
        ),
        HomeCategory(
          id: 'bags',
          name: 'Bags',
          image: AssetImage('images/home/handbag.jpg'),
        ),
        HomeCategory(
          id: 'accessories',
          name: 'Accessories',
          image: AssetImage('images/home/sunglasses.jpg'),
        ),
      ],
      featured: products
          .where((HomeProduct product) => product.featured)
          .toList(growable: false),
      lookImage: const AssetImage('images/home/look.jpg'),
      look: <LookPoint?>[
        point(const Offset(.56, .17), Catalog.sunglasses),
        point(const Offset(.72, .52), Catalog.coat),
        point(const Offset(.74, .84), Catalog.handbag),
      ].whereType<LookPoint>().toList(growable: false),
      shades: products
          .where((HomeProduct product) => product.shade != null)
          .take(10)
          .toList(growable: false),
      promises: const <HomePromise>[
        HomePromise(icon: Icons.verified_outlined, label: 'Curated\nQuality'),
        HomePromise(icon: Icons.lock_outline, label: 'Secure\nCheckout'),
        HomePromise(
          icon: Icons.local_shipping_outlined,
          label: 'Careful\nDelivery',
        ),
      ],
      offerEndsAt: offerEndsAt,
    );
  }

  final String greeting;
  final String tagline;
  final List<String> searchHints;
  final List<HomeSlide> slides;
  final List<String> ribbon;
  final List<HomeCategory> categories;
  final List<HomeProduct> featured;
  final ImageProvider lookImage;
  final List<LookPoint> look;
  final List<HomeProduct> shades;
  final List<HomePromise> promises;
  final DateTime? offerEndsAt;
}

/// Opens the page of a product. When a [heroTag] is given, the photo of the
/// card grows into the photo of the page.
typedef OpenProduct = void Function(HomeProduct product, Object? heroTag);

/// Everything the home page can ask for.
@immutable
class HomeActions {
  const HomeActions({
    required this.onSearch,
    required this.onFilter,
    required this.onNotifications,
    required this.onCart,
    required this.onSlide,
    required this.onCategory,
    required this.onAllCategories,
    required this.onProduct,
    required this.onAllProducts,
    required this.onOffers,
    required this.onAddToCart,
    required this.onToggleFavorite,
    required this.onTab,
  });

  final VoidCallback onSearch;
  final VoidCallback onFilter;
  final VoidCallback onNotifications;
  final VoidCallback onCart;
  final ValueChanged<HomeSlide> onSlide;
  final ValueChanged<HomeCategory> onCategory;
  final VoidCallback onAllCategories;
  final OpenProduct onProduct;
  final VoidCallback onAllProducts;
  final VoidCallback onOffers;
  final ValueChanged<HomeProduct> onAddToCart;
  final ValueChanged<HomeProduct> onToggleFavorite;

  /// 0 Home, 1 Categories, 2 Favorites, 3 Cart, 4 Account.
  final ValueChanged<int> onTab;
}
