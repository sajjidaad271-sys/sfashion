import 'package:flutter/material.dart';

import '../home/home_models.dart';

// The products of the design. They fill the database the first time the app
// starts; after that, the manager changes them from the dashboard.
// Prices, texts, sizes and colours are samples.

/// A category of the shop and the filters it offers.
@immutable
class ShopCategory {
  const ShopCategory({
    required this.name,
    required this.image,
    required this.styles,
  });

  /// The same text as [HomeProduct.category].
  final String name;

  /// Cut-out picture, readable on cream and on brown.
  final ImageProvider image;
  final List<String> styles;
}

const List<ShopCategory> shopCategories = <ShopCategory>[
  ShopCategory(
    name: 'Dresses',
    image: AssetImage('images/categories/dresses.png'),
    styles: <String>['Maxi', 'Midi', 'Mini', 'Evening', 'Casual'],
  ),
  ShopCategory(
    name: 'Tops',
    image: AssetImage('images/categories/tops.png'),
    styles: <String>['Blouses', 'Coats'],
  ),
  ShopCategory(
    name: 'Pants',
    image: AssetImage('images/categories/pants.png'),
    styles: <String>['Wide Leg'],
  ),
  ShopCategory(
    name: 'Bags',
    image: AssetImage('images/categories/bags.png'),
    styles: <String>['Handbags', 'Classic'],
  ),
  ShopCategory(
    name: 'Shoes',
    image: AssetImage('images/categories/shoes.png'),
    styles: <String>['Heels', 'Evening'],
  ),
  ShopCategory(
    name: 'Accessories',
    image: AssetImage('images/categories/accessories.png'),
    styles: <String>['Sunglasses'],
  ),
];

/// Sizes offered when a product is added.
const List<String> clothesSizes = <String>['XS', 'S', 'M', 'L', 'XL', 'XXL'];
const List<String> shoeSizes = <String>[
  '35',
  '36',
  '37',
  '38',
  '39',
  '40',
  '41',
];

const List<String> _clothes = <String>['S', 'M', 'L', 'XL'];
const List<String> _shoes = <String>['36', '37', '38', '39', '40'];

const ProductColor _cream = ProductColor('Cream', Color(0xFFE9D0B4));
const ProductColor _ivory = ProductColor('Ivory', Color(0xFFF7EBDD));
const ProductColor _camel = ProductColor('Camel', Color(0xFFC9996B));
const ProductColor _chocolate = ProductColor('Chocolate', Color(0xFF7A3F1C));
const ProductColor _black = ProductColor('Black', Color(0xFF231A18));
const ProductColor _burgundy = ProductColor('Burgundy', Color(0xFF6E1526));
const ProductColor _emerald = ProductColor('Emerald', Color(0xFF17402F));
const ProductColor _rose = ProductColor('Rosewood', Color(0xFF9C5A4C));
const ProductColor _gold = ProductColor('Gold', Color(0xFFC79A4E));
const ProductColor _navy = ProductColor('Navy', Color(0xFF1E2A44));

/// The colours a product can have. The database saves their names.
const List<ProductColor> productColors = <ProductColor>[
  _cream,
  _ivory,
  _camel,
  _chocolate,
  _black,
  _burgundy,
  _emerald,
  _rose,
  _gold,
  _navy,
];

abstract final class Catalog {
  static const AssetImage _elegantPhoto =
      AssetImage('images/categories/elegant_dress.jpg');

  static const HomeProduct elegantDress = HomeProduct(
    id: 'elegant_dress',
    category: 'Dresses',
    styles: <String>{'Midi', 'Casual'},
    name: 'Elegant Dress',
    price: r'$69.99',
    oldPrice: r'$99.99',
    discount: '-30%',
    rating: 4.8,
    image: AssetImage('images/favorites/cream_dress.jpg'),
    description: 'A timeless elegant dress for every occasion. Made from '
        'premium fabric with a flattering fit.',
    // One photo, seen from five distances. Put the real photos here.
    photos: <ProductPhoto>[
      ProductPhoto(_elegantPhoto),
      ProductPhoto(_elegantPhoto, zoom: 2.1, focus: Alignment(.12, -1)),
      ProductPhoto(_elegantPhoto, zoom: 2.1, focus: Alignment(-.1, .4)),
      ProductPhoto(_elegantPhoto, zoom: 2.2, focus: Alignment(.75, .9)),
      ProductPhoto(_elegantPhoto, zoom: 1.7, focus: Alignment(-.5, .1)),
    ],
    sizes: _clothes,
    colors: <ProductColor>[_cream, _chocolate, _black],
  );

  static const HomeProduct vintageDress = HomeProduct(
    id: 'vintage_dress',
    category: 'Dresses',
    styles: <String>{'Midi', 'Evening'},
    name: 'Vintage Dress',
    price: r'$59.99',
    oldPrice: r'$79.99',
    discount: '-25%',
    rating: 4.6,
    image: AssetImage('images/categories/vintage_dress.jpg'),
    description: 'Deep burgundy, puffed sleeves and a belted waist. '
        'A classic shape for evenings to remember.',
    sizes: _clothes,
    colors: <ProductColor>[_burgundy],
  );

  static const HomeProduct classicDress = HomeProduct(
    id: 'classic_dress',
    category: 'Dresses',
    styles: <String>{'Maxi', 'Evening'},
    name: 'Classic Dress',
    price: r'$64.99',
    rating: 4.9,
    image: AssetImage('images/categories/classic_dress.jpg'),
    description: 'Emerald green with a sweetheart neckline and a slim belt. '
        'Elegant from the first look.',
    sizes: _clothes,
    colors: <ProductColor>[_emerald],
  );

  static const HomeProduct chocolateDress = HomeProduct(
    id: 'dress',
    category: 'Dresses',
    styles: <String>{'Mini', 'Evening'},
    name: 'Chocolate Dress',
    price: r'$120',
    image: AssetImage('images/home/dress.jpg'),
    badge: 'New',
    featured: true,
    shade: HomeShade.chocolate,
    description: 'A full skirt and a soft bow at the waist, in a warm '
        'chocolate tone.',
    sizes: _clothes,
    colors: <ProductColor>[_chocolate],
  );

  static const HomeProduct chicBlouse = HomeProduct(
    id: 'chic_blouse',
    category: 'Tops',
    styles: <String>{'Blouses'},
    name: 'Chic Blouse',
    price: r'$49.99',
    rating: 4.7,
    image: AssetImage('images/favorites/brown_blouse.jpg'),
    description: 'An open collar and gathered sleeves. Wear it with cream '
        'trousers and a slim belt.',
    sizes: _clothes,
    colors: <ProductColor>[_chocolate],
  );

  static const HomeProduct ivoryBlouse = HomeProduct(
    id: 'blouse',
    category: 'Tops',
    styles: <String>{'Blouses'},
    name: 'Ivory Blouse',
    price: r'$145',
    image: AssetImage('images/home/blouse.jpg'),
    badge: 'Bestseller',
    featured: true,
    shade: HomeShade.ivory,
    description: 'Long flowing sleeves and a large bow at the collar.',
    sizes: _clothes,
    colors: <ProductColor>[_ivory],
  );

  static const HomeProduct coat = HomeProduct(
    id: 'coat',
    category: 'Tops',
    styles: <String>{'Coats'},
    name: 'Camel Coat',
    price: r'$210',
    image: AssetImage('images/home/coat.jpg'),
    shade: HomeShade.caramel,
    description: 'Clean lines and a wide collar, in a camel tone that goes '
        'with everything.',
    sizes: _clothes,
    colors: <ProductColor>[_camel],
  );

  static const HomeProduct trousers = HomeProduct(
    id: 'wide_trousers',
    category: 'Pants',
    styles: <String>{'Wide Leg'},
    name: 'Wide Trousers',
    price: r'$54.99',
    image: AssetImage('images/categories/wide_trousers.jpg'),
    shade: HomeShade.caramel,
    description: 'A high waist and straight wide legs, easy to match with '
        'any blouse.',
    sizes: _clothes,
    colors: <ProductColor>[_camel],
  );

  static const HomeProduct classicHandbag = HomeProduct(
    id: 'classic_handbag',
    category: 'Bags',
    styles: <String>{'Handbags', 'Classic'},
    name: 'Classic Handbag',
    price: r'$79.99',
    rating: 4.9,
    image: AssetImage('images/favorites/classic_handbag.jpg'),
    description: 'A structured shape with golden details, for every day.',
  );

  static const HomeProduct handbag = HomeProduct(
    id: 'handbag',
    category: 'Bags',
    styles: <String>{'Handbags'},
    name: 'Leather Handbag',
    price: r'$165',
    image: AssetImage('images/home/handbag.jpg'),
    shade: HomeShade.chocolate,
    description: 'Room for everything you need, in a rich chocolate tone.',
    colors: <ProductColor>[_chocolate],
  );

  static const HomeProduct luxuryHeels = HomeProduct(
    id: 'luxury_heels',
    category: 'Shoes',
    styles: <String>{'Heels', 'Evening'},
    name: 'Luxury Heels',
    price: r'$89.99',
    rating: 4.8,
    image: AssetImage('images/favorites/luxury_heels.jpg'),
    description: 'A slender heel and a graceful line for special evenings.',
    sizes: _shoes,
  );

  static const HomeProduct heels = HomeProduct(
    id: 'heels',
    category: 'Shoes',
    styles: <String>{'Heels'},
    name: 'Nude Heels',
    price: r'$95',
    image: AssetImage('images/home/heels.jpg'),
    shade: HomeShade.caramel,
    description: 'A pointed toe and a soft nude tone.',
    sizes: _shoes,
    colors: <ProductColor>[_cream],
  );

  static const HomeProduct sunglasses = HomeProduct(
    id: 'sunglasses',
    category: 'Accessories',
    styles: <String>{'Sunglasses'},
    name: 'Amber Sunglasses',
    price: r'$70',
    image: AssetImage('images/home/sunglasses.jpg'),
    shade: HomeShade.chocolate,
    description: 'Warm amber lenses in a rounded frame.',
    colors: <ProductColor>[_chocolate],
  );

  /// Everything in the shop, in its default order.
  static const List<HomeProduct> all = <HomeProduct>[
    elegantDress,
    chocolateDress,
    vintageDress,
    classicDress,
    chicBlouse,
    ivoryBlouse,
    coat,
    trousers,
    classicHandbag,
    handbag,
    luxuryHeels,
    heels,
    sunglasses,
  ];
}
