import 'package:flutter/foundation.dart' show ChangeNotifier;

import 'catalog_provider.dart';

/// Which bottom-navigation tab is active, plus one-shot navigation intents
/// (e.g. "open the Explore tab with the search field focused").
class MainShellProvider extends ChangeNotifier {
  MainShellProvider(this.catalog);

  static const int homeIndex = 0;
  static const int exploreIndex = 1;
  static const int favoritesIndex = 2;
  static const int cartIndex = 3;
  static const int profileIndex = 4;

  final CatalogProvider catalog;

  int _index = homeIndex;
  bool _searchRequested = false;

  int get index => _index;

  void setIndex(int index) {
    if (index == _index) {
      return;
    }
    _index = index;
    notifyListeners();
  }

  /// Jumps to Explore and asks it to focus the search box.
  void openSearch() {
    _searchRequested = true;
    _index = exploreIndex;
    notifyListeners();
  }

  /// Jumps to Explore pre-filtered to [categoryId].
  void openCategory(String categoryId) {
    catalog.setQuery('');
    catalog.selectCategory(categoryId);
    _index = exploreIndex;
    notifyListeners();
  }

  /// Called by the Explore screen once it has honoured the focus request.
  bool consumeSearchRequest() {
    if (!_searchRequested) {
      return false;
    }
    _searchRequested = false;
    return true;
  }
}
