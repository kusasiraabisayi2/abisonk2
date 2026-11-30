import 'dart:ui' show Color;

/// Marketing label shown on a product (e.g. on its card and detail page).
enum ProductTag { none, sale, newArrival, hot, bestSeller }

/// A selectable colour variant for a product.
class ProductColor {
  const ProductColor(this.name, this.value);

  final String name;
  final int value;

  Color get color => Color(value);
}

/// A product in the Duka catalogue.
class Product {
  const Product({
    required this.id,
    required this.name,
    required this.description,
    required this.categoryId,
    required this.categoryName,
    required this.imageAsset,
    required this.price,
    required this.rating,
    required this.reviewCount,
    required this.soldCount,
    required this.stock,
    this.oldPrice,
    this.colors = const [],
    this.sizes = const [],
    this.tags = const [],
    this.tag = ProductTag.none,
    this.isFeatured = false,
    this.ageInDays = 365,
  });

  final String id;
  final String name;
  final String description;
  final String categoryId;
  final String categoryName;
  final String imageAsset;
  final double price;

  /// Original price before the current discount, if any.
  final double? oldPrice;
  final double rating;
  final int reviewCount;
  final int soldCount;
  final int stock;
  final List<ProductColor> colors;
  final List<String> sizes;
  final List<String> tags;
  final ProductTag tag;
  final bool isFeatured;

  /// How many days ago the product was added to the catalogue
  /// (smaller means newer). Used for "Newest first" sorting.
  final int ageInDays;

  bool get hasDiscount => discountPercent > 0;
  bool get hasVariants => colors.isNotEmpty || sizes.isNotEmpty;
  bool get isAvailable => stock > 0;

  int get discountPercent {
    final old = oldPrice;
    if (old == null || old <= price) {
      return 0;
    }
    return ((old - price) / old * 100).round();
  }

  ProductColor? colorNamed(String? name) {
    if (name == null) {
      return null;
    }
    for (final option in colors) {
      if (option.name == name) {
        return option;
      }
    }
    return null;
  }

  /// [normalizedQuery] must already be lower-cased and trimmed.
  bool matchesQuery(String normalizedQuery) {
    final haystack =
        '$name $description $categoryName ${tags.join(' ')}'.toLowerCase();
    return haystack.contains(normalizedQuery);
  }
}
