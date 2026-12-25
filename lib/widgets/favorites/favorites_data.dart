import '../home/home_models.dart';
import '../shop/catalog_data.dart';

/// Filters of the favorites page. The first one shows everything.
const List<String> favoriteFilters = <String>[
  'All',
  'Dresses',
  'Tops',
  'Pants',
  'Bags',
  'Shoes',
  'Accessories',
];

/// The favorites of the design, for the tests and the previews.
const List<HomeProduct> sampleFavorites = <HomeProduct>[
  Catalog.elegantDress,
  Catalog.chicBlouse,
  Catalog.classicHandbag,
  Catalog.luxuryHeels,
];
