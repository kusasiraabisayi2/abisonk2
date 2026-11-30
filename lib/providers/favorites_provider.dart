import 'dart:async';

import 'package:flutter/foundation.dart' show ChangeNotifier;

import '../core/product_lookup.dart';
import '../data/local_stores.dart';
import '../models/product.dart';

/// Wishlist of product ids, persisted locally.
class FavoritesProvider extends ChangeNotifier {
  FavoritesProvider({required ProductLookup lookup, required FavoritesStore store})
    : _lookup = lookup,
      _store = store;

  final ProductLookup _lookup;
  final FavoritesStore _store;
  final Set<String> _ids = {};

  Set<String> get ids => Set.unmodifiable(_ids);

  int get count => _ids.length;

  bool get isEmpty => _ids.isEmpty;

  List<Product> get products {
    final result = <Product>[];
    for (final id in _ids) {
      final product = _lookup(id);
      if (product != null) {
        result.add(product);
      }
    }
    return result;
  }

  bool isFavorite(String productId) => _ids.contains(productId);

  void toggle(Product product) => toggleById(product.id);

  void toggleById(String productId) {
    if (!_ids.remove(productId)) {
      _ids.add(productId);
    }
    unawaited(_store.write(_ids.toList()));
    notifyListeners();
  }

  void remove(String productId) {
    if (_ids.remove(productId)) {
      unawaited(_store.write(_ids.toList()));
      notifyListeners();
    }
  }

  void clear() {
    if (_ids.isEmpty) {
      return;
    }
    _ids.clear();
    unawaited(_store.clear());
    notifyListeners();
  }

  Future<void> load() async {
    _ids
      ..clear()
      ..addAll(_store.read());
    notifyListeners();
  }
}
