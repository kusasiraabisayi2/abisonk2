import '../models/product.dart';

enum SortOption {
  popular('Most popular'),
  newest('Newest first'),
  priceLowToHigh('Price: low to high'),
  priceHighToLow('Price: high to low'),
  rating('Top rated');

  const SortOption(this.label);

  final String label;
}

/// Pure search / filter / sort pipeline used by the Explore screen.
List<Product> filterProducts(
  List<Product> products, {
  required String query,
  required SortOption sort,
  String? categoryId,
  double minRating = 0,
  double? minPrice,
  double? maxPrice,
  bool inStockOnly = false,
}) {
  final normalized = query.trim().toLowerCase();
  final results = <Product>[];

  for (final product in products) {
    if (categoryId != null && product.categoryId != categoryId) {
      continue;
    }
    if (inStockOnly && !product.isAvailable) {
      continue;
    }
    if (product.rating < minRating) {
      continue;
    }
    if (minPrice != null && product.price < minPrice) {
      continue;
    }
    if (maxPrice != null && product.price > maxPrice) {
      continue;
    }
    if (normalized.isNotEmpty && !product.matchesQuery(normalized)) {
      continue;
    }
    results.add(product);
  }

  switch (sort) {
    case SortOption.popular:
      results.sort((a, b) => b.soldCount.compareTo(a.soldCount));
    case SortOption.newest:
      results.sort((a, b) => a.ageInDays.compareTo(b.ageInDays));
    case SortOption.priceLowToHigh:
      results.sort((a, b) => a.price.compareTo(b.price));
    case SortOption.priceHighToLow:
      results.sort((a, b) => b.price.compareTo(a.price));
    case SortOption.rating:
      results.sort(
        (a, b) => b.rating != a.rating
            ? b.rating.compareTo(a.rating)
            : b.reviewCount.compareTo(a.reviewCount),
      );
  }

  return results;
}
