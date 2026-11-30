import 'package:flutter/foundation.dart' show ChangeNotifier;

import '../core/catalog_filter.dart';
import '../data/catalog_repository.dart';
import '../models/category.dart';
import '../models/product.dart';

/// Catalogue state: the product list plus the Explore screen's
/// search / filter / sort controls.
class CatalogProvider extends ChangeNotifier {
  CatalogProvider({
    this.loadDelay = const Duration(milliseconds: 700),
    bool initialLoading = true,
  }) : _isLoading = initialLoading;

  /// Simulated network latency on first load (skeleton screens show meanwhile).
  final Duration loadDelay;

  bool _isLoading;
  bool _hasLoaded = false;
  List<Product> _products = const [];
  String _query = '';
  String? _categoryId;
  SortOption _sort = SortOption.popular;
  double _minRating = 0;
  double _minPrice = 0;
  double _maxPrice = 0;
  bool _inStockOnly = false;

  bool get isLoading => _isLoading;
  bool get hasLoaded => _hasLoaded;

  List<Category> get categories => CatalogRepository.categories;
  List<Product> get products => _products;

  List<Product> get featuredProducts =>
      _products.where((product) => product.isFeatured).toList();

  List<Product> get newArrivals => _products
      .where((product) => product.tag == ProductTag.newArrival)
      .toList();

  /// Discounted products, biggest discount first.
  List<Product> get flashSaleProducts {
    final discounted = _products.where((product) => product.hasDiscount).toList()
      ..sort(
        (a, b) => b.discountPercent.compareTo(a.discountPercent),
      );
    return discounted;
  }

  /// Top sellers, at most [limit].
  List<Product> popularProducts({int limit = 6}) {
    final sorted = [..._products]..sort(
      (a, b) => b.soldCount.compareTo(a.soldCount),
    );
    return sorted.take(limit).toList();
  }

  /// Tonight at midnight — a stable, human-friendly deadline for flash sales.
  DateTime get flashSaleEndsAt {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day + 1);
  }

  double get minPrice => _products.isEmpty
      ? 0
      : _products.map((product) => product.price).reduce(
          (a, b) => a < b ? a : b,
        );

  double get maxPrice => _products.isEmpty
      ? 0
      : _products.map((product) => product.price).reduce(
          (a, b) => a > b ? a : b,
        );

  Product? productById(String id) => CatalogRepository.productById(id);

  Future<void> load() async {
    _isLoading = true;
    notifyListeners();
    _products = await CatalogRepository.fetchProducts(
      delay: _hasLoaded ? Duration.zero : loadDelay,
    );
    _isLoading = false;
    _hasLoaded = true;
    if (_maxPrice == 0) {
      _minPrice = minPrice;
      _maxPrice = maxPrice;
    }
    notifyListeners();
  }

  // ---- Explore screen state -------------------------------------------

  String get query => _query;
  String? get categoryId => _categoryId;
  SortOption get sort => _sort;
  double get minRating => _minRating;
  double get minPriceFilter => _minPrice;
  double get maxPriceFilter => _maxPrice;
  bool get inStockOnly => _inStockOnly;

  /// Number of active non-search filters (shown as a badge).
  int get activeFilterCount {
    var count = 0;
    if (_minRating > 0) count++;
    if (_inStockOnly) count++;
    if (_minPrice > minPrice || _maxPrice < maxPrice) count++;
    return count;
  }

  List<Product> get filteredProducts => filterProducts(
    _products,
    query: _query,
    categoryId: _categoryId,
    sort: _sort,
    minRating: _minRating,
    minPrice: _minPrice,
    maxPrice: _maxPrice,
    inStockOnly: _inStockOnly,
  );

  void setQuery(String query) {
    if (query == _query) {
      return;
    }
    _query = query;
    notifyListeners();
  }

  void selectCategory(String? categoryId) {
    _categoryId = categoryId;
    notifyListeners();
  }

  void setSort(SortOption sort) {
    if (sort == _sort) {
      return;
    }
    _sort = sort;
    notifyListeners();
  }

  void setMinRating(double rating) {
    _minRating = rating;
    notifyListeners();
  }

  void setPriceRange(double min, double max) {
    _minPrice = min;
    _maxPrice = max;
    notifyListeners();
  }

  void setInStockOnly(bool value) {
    _inStockOnly = value;
    notifyListeners();
  }

  void resetFilters() {
    _query = '';
    _categoryId = null;
    _sort = SortOption.popular;
    _minRating = 0;
    _minPrice = minPrice;
    _maxPrice = maxPrice;
    _inStockOnly = false;
    notifyListeners();
  }

  /// Preview of result count for a draft set of filters (filter sheet).
  int countFor({
    required double minPrice,
    required double maxPrice,
    required double minRating,
    required bool inStockOnly,
  }) => filterProducts(
    _products,
    query: _query,
    categoryId: _categoryId,
    sort: _sort,
    minRating: minRating,
    minPrice: minPrice,
    maxPrice: maxPrice,
    inStockOnly: inStockOnly,
  ).length;
}
