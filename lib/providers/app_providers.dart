import 'dart:async';

import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/catalog_repository.dart';
import '../data/local_stores.dart';
import 'cart_provider.dart';
import 'catalog_provider.dart';
import 'favorites_provider.dart';
import 'main_shell_provider.dart';
import 'orders_provider.dart';
import 'profile_provider.dart';
import 'theme_provider.dart';

/// Composition root: builds every provider, wires them to storage and
/// restores persisted state.
abstract final class AppProviders {
  static Future<List<SingleChildWidget>> create(
    SharedPreferences prefs, {
    Duration catalogDelay = const Duration(milliseconds: 700),
    bool waitForCatalog = false,
    bool seedDemoData = true,
  }) async {
    final catalog = CatalogProvider(loadDelay: catalogDelay);
    final shell = MainShellProvider(catalog);
    final cart = CartProvider(
      lookup: CatalogRepository.productById,
      store: CartStore(prefs),
    );
    final favorites = FavoritesProvider(
      lookup: CatalogRepository.productById,
      store: FavoritesStore(prefs),
    );
    final orders = OrdersProvider(
      store: OrdersStore(prefs),
      lookup: CatalogRepository.productById,
      seedDemoData: seedDemoData,
    );
    final profile = ProfileProvider(
      store: ProfileStore(prefs),
      seedDemoData: seedDemoData,
    );
    final theme = ThemeProvider(store: ThemeStore(prefs));

    profile.load();
    await Future.wait([cart.load(), favorites.load(), orders.load()]);

    if (waitForCatalog) {
      await catalog.load();
    } else {
      // Let the home screen show its skeleton while the catalogue "loads".
      unawaited(catalog.load());
    }

    return [
      ChangeNotifierProvider<CatalogProvider>.value(value: catalog),
      ChangeNotifierProvider<MainShellProvider>.value(value: shell),
      ChangeNotifierProvider<CartProvider>.value(value: cart),
      ChangeNotifierProvider<FavoritesProvider>.value(value: favorites),
      ChangeNotifierProvider<OrdersProvider>.value(value: orders),
      ChangeNotifierProvider<ProfileProvider>.value(value: profile),
      ChangeNotifierProvider<ThemeProvider>.value(value: theme),
    ];
  }
}
