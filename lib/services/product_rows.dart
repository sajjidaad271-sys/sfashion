import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;
import 'package:s_fashion/widgets/home/home_models.dart';
import 'package:s_fashion/widgets/shop/catalog_data.dart';
import 'package:s_fashion/widgets/shop/money.dart';

import 'luxe_database.dart';

/// Turns the products of the screens into rows of the database, and back.

/// Photos of the app are saved with their path, `images/...`. Photos added by
/// the manager are saved with their name only, because their folder may move
/// when the app is updated.
String photoName(ImageProvider image) => switch (image) {
      AssetImage(:final String assetName) => assetName,
      FileImage(:final File file) => p.basename(file.path),
      _ => throw ArgumentError('This photo is not saved on the device'),
    };

ImageProvider photoFrom(String name, String folder) =>
    name.startsWith('images/')
        ? AssetImage(name)
        : FileImage(File(p.join(folder, name)));

DbRow rowOf(HomeProduct product) => <String, Object?>{
      'id': product.id,
      'name': product.name,
      'category': product.category ?? shopCategories.first.name,
      'price_cents': product.cents,
      'old_price_cents': product.oldCents,
      'image': photoName(product.image),
      'description': product.description,
      'rating': product.rating,
      'badge': product.badge,
      'styles': jsonEncode(product.styles.toList()),
      'sizes': jsonEncode(product.sizes),
      'colors': jsonEncode(<String>[
        for (final ProductColor color in product.colors) color.name,
      ]),
      'photos': jsonEncode(<Object>[
        for (final ProductPhoto photo in product.photos)
          <String, Object>{
            'image': photoName(photo.image),
            'zoom': photo.zoom,
            'x': photo.focus.x,
            'y': photo.focus.y,
          },
      ]),
      'featured': product.featured ? 1 : 0,
    };

/// The products of the design, for a new database.
List<DbRow> firstProducts() => <DbRow>[
      for (int i = 0; i < Catalog.all.length; i++)
        <String, Object?>{...rowOf(Catalog.all[i]), 'position': i},
    ];

HomeProduct productOf(DbRow row, String folder) {
  List<Object?> list(String column) =>
      jsonDecode(row[column]! as String) as List<Object?>;

  final int cents = row['price_cents']! as int;
  final int? oldCents = row['old_price_cents'] as int?;
  final List<ProductColor> colors = <ProductColor>[
    for (final Object? name in list('colors'))
      ...productColors.where((ProductColor color) => color.name == name),
  ];
  return HomeProduct(
    id: row['id']! as String,
    name: row['name']! as String,
    category: row['category']! as String,
    price: formatCents(cents),
    oldPrice: oldCents == null ? null : formatCents(oldCents),
    discount: discountText(cents, oldCents),
    image: photoFrom(row['image']! as String, folder),
    description: row['description'] as String?,
    rating: (row['rating'] as num?)?.toDouble(),
    badge: row['badge'] as String?,
    shade: shadeOf(colors),
    styles: list('styles').cast<String>().toSet(),
    sizes: list('sizes').cast<String>(),
    colors: colors,
    photos: <ProductPhoto>[
      for (final Map<String, Object?> photo
          in list('photos').cast<Map<String, Object?>>())
        ProductPhoto(
          photoFrom(photo['image']! as String, folder),
          zoom: (photo['zoom']! as num).toDouble(),
          focus: Alignment(
            (photo['x']! as num).toDouble(),
            (photo['y']! as num).toDouble(),
          ),
        ),
    ],
    featured: row['featured'] == 1,
  );
}

/// `-30%`, or null when there is no discount to show.
String? discountText(int cents, int? oldCents) {
  if (oldCents == null || oldCents <= cents) return null;
  final int percent = ((oldCents - cents) * 100 / oldCents).round();
  return percent == 0 ? null : '-$percent%';
}

/// Colour family used by "Find Your Shade" on the home page.
HomeShade? shadeOf(List<ProductColor> colors) =>
    switch (colors.isEmpty ? null : colors.first.name) {
      'Camel' || 'Cream' => HomeShade.caramel,
      'Chocolate' => HomeShade.chocolate,
      'Ivory' => HomeShade.ivory,
      _ => null,
    };
