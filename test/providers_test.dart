import 'dart:convert';

import 'package:duka/core/catalog_filter.dart';
import 'package:duka/data/catalog_repository.dart';
import 'package:duka/data/demo_data.dart';
import 'package:duka/data/local_stores.dart';
import 'package:duka/models/address.dart';
import 'package:duka/models/order.dart';
import 'package:duka/models/product.dart';
import 'package:duka/providers/cart_provider.dart';
import 'package:duka/providers/catalog_provider.dart';
import 'package:duka/providers/favorites_provider.dart';
import 'package:duka/providers/orders_provider.dart';
import 'package:duka/providers/profile_provider.dart';
import 'package:duka/providers/theme_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/test_providers.dart';

void main() {
  late SharedPreferences prefs;

  setUp(() async {
    prefs = await mockPrefs();
  });

  Product product(String id) => CatalogRepository.productById(id)!;

  CartProvider createCart() =>
      CartProvider(lookup: CatalogRepository.productById, store: CartStore(prefs));

  OrdersProvider createOrders({bool seed = false}) => OrdersProvider(
    store: OrdersStore(prefs),
    lookup: CatalogRepository.productById,
    seedDemoData: seed,
  );

  /// Lets un-awaited SharedPreferences writes finish before re-reading.
  Future<void> settle() => Future<void>.delayed(Duration.zero);

  group('CartProvider', () {
    test('adding the same product twice merges quantities', () {
      final cart = createCart();
      cart.add(product('speaker'));
      cart.add(product('speaker'), quantity: 2);
      expect(cart.items, hasLength(1));
      expect(cart.itemCount, 3);
      expect(cart.subtotal, 95000 * 3);
      expect(cart.contains(product('speaker')), isTrue);
    });

    test('different variants become separate lines', () {
      final cart = createCart();
      final sneakers = product('sneakers');
      cart.add(sneakers, color: sneakers.colors.first, size: '42');
      cart.add(sneakers, color: sneakers.colors.last, size: '42');
      cart.add(sneakers, color: sneakers.colors.first, size: '43');
      expect(cart.items, hasLength(3));
      expect(cart.items.map((item) => item.variantLabel), contains('White · Size 42'));
      expect(cart.items.map((item) => item.variantLabel), contains('White · Size 43'));
    });

    test('quantity updates and removal keep totals in sync', () {
      final cart = createCart();
      cart.add(product('coffee'), quantity: 2);
      final key = cart.items.single.key;
      cart.setQuantity(key, 5);
      expect(cart.subtotal, 42000 * 5);
      cart.setQuantity(key, 0);
      expect(cart.isEmpty, isTrue);
      expect(cart.subtotal, 0);

      cart.add(product('coffee'));
      cart.remove(cart.items.single.key);
      expect(cart.isEmpty, isTrue);
      cart.remove('unknown-key'); // no-op
    });

    test('promo codes change the discount and expose errors', () {
      final cart = createCart();
      cart.add(product('headphones'));
      expect(cart.applyPromo('duka10').isSuccess, isTrue);
      expect(cart.discount, 28900);
      expect(cart.payableSubtotal, 260100);
      expect(cart.promoError, isNull);
      expect(cart.amountToFreeShipping, 0);
      expect(cart.freeShippingProgress, 1);

      expect(cart.applyPromo('NOPE').isSuccess, isFalse);
      expect(cart.promo, isNull);
      expect(cart.promoError, contains('NOPE'));

      cart.removePromo();
      expect(cart.discount, 0);
    });

    test('shipping follows the free-delivery threshold', () {
      final cart = createCart();
      cart.add(product('candle')); // 25,000
      expect(cart.amountToFreeShipping, 75000);
      expect(cart.freeShippingProgress, closeTo(0.25, 1e-9));
      expect(cart.shippingFor(DeliveryMethod.standard), 3000);
      expect(cart.shippingFor(DeliveryMethod.express), 7000);
      expect(cart.totalFor(DeliveryMethod.standard), 28000);

      cart.applyPromo('FREESHIP');
      expect(cart.shippingFor(DeliveryMethod.express), 0);
    });

    test('clear removes items and promo codes', () {
      final cart = createCart();
      cart.add(product('honey'), quantity: 3);
      cart.applyPromo('DUKA10');
      cart.clear();
      expect(cart.isEmpty, isTrue);
      expect(cart.promo, isNull);
      expect(cart.discount, 0);
    });

    test('persists and restores variants', () async {
      final cart = createCart();
      final sneakers = product('sneakers');
      cart.add(sneakers, color: sneakers.colors.first, size: '42', quantity: 2);
      cart.add(product('coffee'));
      await settle();

      final restored = createCart();
      await restored.load();
      expect(restored.items, hasLength(2));
      final line = restored.items.first;
      expect(line.product.id, 'sneakers');
      expect(line.quantity, 2);
      expect(line.size, '42');
      expect(line.color?.name, sneakers.colors.first.name);
      expect(restored.subtotal, cart.subtotal);
    });

    test('skips stored lines that no longer resolve to a product', () async {
      await prefs.setString(
        PrefKeys.cart,
        jsonEncode([
          {'productId': 'ghost', 'quantity': 4},
          {'productId': 'honey', 'quantity': 1},
        ]),
      );
      final cart = createCart();
      await cart.load();
      expect(cart.items.map((item) => item.product.id), ['honey']);
    });
  });

  group('CatalogProvider', () {
    test('loads the catalogue and derives sections', () async {
      final catalog = CatalogProvider(loadDelay: Duration.zero, initialLoading: false);
      expect(catalog.isLoading, isFalse);
      await catalog.load();
      expect(catalog.isLoading, isFalse);
      expect(catalog.hasLoaded, isTrue);
      expect(catalog.products, hasLength(24));
      expect(catalog.featuredProducts, isNotEmpty);
      expect(catalog.featuredProducts.every((product) => product.isFeatured), isTrue);
      expect(catalog.newArrivals.every((product) => product.tag == ProductTag.newArrival), isTrue);
      expect(catalog.flashSaleProducts.every((product) => product.hasDiscount), isTrue);
      expect(catalog.flashSaleProducts.first.discountPercent,
          greaterThanOrEqualTo(catalog.flashSaleProducts.last.discountPercent));
      expect(catalog.popularProducts(limit: 3), hasLength(3));
      expect(catalog.minPrice, 18000);
      expect(catalog.maxPrice, 1150000);
      expect(catalog.flashSaleEndsAt.isAfter(DateTime.now()), isTrue);
      expect(catalog.flashSaleEndsAt.hour, 0);
    });

    test('explore state drives the filtered list', () async {
      final catalog = CatalogProvider(loadDelay: Duration.zero);
      await catalog.load();
      expect(catalog.filteredProducts, hasLength(24));

      catalog.setQuery('ankara');
      expect(catalog.filteredProducts.single.id, 'ankara-dress');

      catalog.selectCategory('electronics');
      expect(catalog.filteredProducts, isEmpty);

      catalog.setQuery('');
      expect(catalog.filteredProducts, hasLength(5));

      catalog.setSort(SortOption.priceHighToLow);
      expect(catalog.filteredProducts.first.id, 'phone');

      catalog.setMinRating(4.8);
      expect(
        catalog.filteredProducts.map((item) => item.id),
        unorderedEquals(['phone', 'headphones']),
      );

      catalog.setPriceRange(100000, 200000);
      expect(catalog.activeFilterCount, 2);
      expect(catalog.filteredProducts, isEmpty);

      catalog.setMinRating(0);
      expect(
        catalog.filteredProducts.map((item) => item.id),
        unorderedEquals(['smartwatch', 'earbuds']),
      );
      catalog.setInStockOnly(true);
      expect(catalog.filteredProducts, hasLength(2));
      expect(catalog.activeFilterCount, 2);

      expect(
        catalog.countFor(
          minPrice: catalog.minPrice,
          maxPrice: catalog.maxPrice,
          minRating: 0,
          inStockOnly: false,
        ),
        5,
      );

      catalog.resetFilters();
      expect(catalog.filteredProducts, hasLength(24));
      expect(catalog.activeFilterCount, 0);
    });
  });

  group('OrdersProvider', () {
    test('placing an order snapshots the cart and empties it', () async {
      final orders = createOrders();
      await orders.load();
      final cart = createCart();
      await cart.load();
      cart.add(product('headphones'));
      cart.add(product('candle'), quantity: 2);
      cart.applyPromo('DUKA10');

      final order = orders.placeOrder(
        cart: cart,
        address: DemoData.defaultAddress(),
        payment: PaymentMethod.momo,
        delivery: DeliveryMethod.standard,
      );

      expect(order.id, startsWith('DK-'));
      expect(order.status, OrderStatus.processing);
      expect(order.canCancel, isTrue);
      expect(order.items, hasLength(2));
      expect(order.itemCount, 3);
      expect(order.subtotal, 339000);
      expect(order.discount, 33900);
      expect(order.shipping, 0);
      expect(order.total, 305100);
      expect(order.promoCode, 'DUKA10');
      expect(order.estimatedDelivery.difference(order.placedAt).inDays, 3);
      expect(orders.orders.single.id, order.id);
      expect(orders.orderById(order.id), isNotNull);
      expect(cart.isEmpty, isTrue);
    });

    test('orders survive a JSON round trip and reload', () async {
      final orders = createOrders();
      await orders.load();
      final cart = createCart();
      cart.add(product('coffee'), quantity: 2);
      final order = orders.placeOrder(
        cart: cart,
        address: DemoData.defaultAddress(),
        payment: PaymentMethod.airtel,
        delivery: DeliveryMethod.express,
      );
      await settle();

      final decoded = Order.fromJson(order.toJson());
      expect(decoded.id, order.id);
      expect(decoded.total, order.total);
      expect(decoded.placedAt, order.placedAt);
      expect(decoded.payment, PaymentMethod.airtel);
      expect(decoded.delivery, DeliveryMethod.express);
      expect(decoded.address.summary, DemoData.defaultAddress().summary);
      expect(decoded.items.single.name, order.items.single.name);

      final restored = createOrders();
      await restored.load();
      expect(restored.orders.single.id, order.id);
      expect(restored.orders.single.total, 84000 + 7000);
    });

    test('only processing orders can be cancelled', () async {
      final orders = createOrders(seed: true);
      await orders.load();
      final shipped = orders.orders.firstWhere((order) => order.status == OrderStatus.shipped);
      expect(orders.cancelOrder(shipped.id), isFalse);
      expect(orders.cancelOrder('missing'), isFalse);

      final cart = createCart();
      cart.add(product('honey'));
      final placed = orders.placeOrder(
        cart: cart,
        address: DemoData.defaultAddress(),
        payment: PaymentMethod.cash,
        delivery: DeliveryMethod.standard,
      );
      expect(orders.cancelOrder(placed.id), isTrue);
      expect(orders.orderById(placed.id)!.status, OrderStatus.cancelled);
    });

    test('reorder puts the same items and quantities back in the cart', () async {
      final orders = createOrders(seed: true);
      await orders.load();
      final cart = createCart();
      final demo = orders.orders.firstWhere((order) => order.items.length == 3);
      orders.reorder(demo, cart);
      expect(cart.items.map((item) => item.product.id), ['coffee', 'honey', 'avocado']);
      expect(cart.itemCount, 4);
      expect(cart.subtotal, demo.subtotal);
    });

    test('demo orders are seeded exactly once', () async {
      final first = createOrders(seed: true);
      await first.load();
      expect(first.orders, hasLength(2));
      await settle();

      final second = createOrders(seed: true);
      await second.load();
      expect(second.orders, hasLength(2));
      expect(second.orders.map((order) => order.id), ['DK-DEMO-1187', 'DK-DEMO-1042']);

      first.clearAll();
      expect(first.orders, isEmpty);
      await settle();
      final third = createOrders(seed: true);
      await third.load();
      expect(third.orders, isEmpty); // already seeded before

      await first.reseed();
      expect(first.orders, hasLength(2));
    });
  });

  group('FavoritesProvider', () {
    FavoritesProvider create() => FavoritesProvider(
      lookup: CatalogRepository.productById,
      store: FavoritesStore(prefs),
    );

    test('toggles, persists and resolves products', () async {
      final favorites = create();
      favorites.toggle(product('coffee'));
      favorites.toggleById('honey');
      favorites.toggleById('coffee');
      expect(favorites.ids, {'honey'});
      expect(favorites.count, 1);
      await settle();

      final restored = create();
      await restored.load();
      expect(restored.isFavorite('honey'), isTrue);
      expect(restored.products.single.id, 'honey');

      restored.remove('honey');
      expect(restored.isEmpty, isTrue);
    });

    test('ignores stale ids when resolving products', () async {
      await prefs.setString(PrefKeys.favorites, jsonEncode(['ghost', 'serum']));
      final favorites = create();
      await favorites.load();
      expect(favorites.ids, {'ghost', 'serum'});
      expect(favorites.products.map((item) => item.id), ['serum']);
    });
  });

  group('ProfileProvider', () {
    test('updates and persists profile fields and addresses', () async {
      final profile = ProfileProvider(
        store: ProfileStore(prefs),
        seedDemoData: false,
      );
      profile.load();
      expect(profile.name, DemoData.defaultName);
      expect(profile.addresses, isEmpty);

      profile.updateProfile(name: '  Grace  ', phone: '+256 712 000 111');
      expect(profile.name, 'Grace');
      expect(profile.phone, '+256 712 000 111');
      expect(profile.email, DemoData.defaultEmail);

      profile.addAddress(
        const Address(
          id: 'a1',
          fullName: 'Grace',
          phone: '0',
          street: '1 Street',
          city: 'Jinja',
        ),
      );
      profile.setNotificationsEnabled(false);
      expect(profile.defaultAddress?.city, 'Jinja');
      await settle();

      final restored = ProfileProvider(store: ProfileStore(prefs));
      restored.load();
      expect(restored.name, 'Grace');
      expect(restored.notificationsEnabled, isFalse);
      expect(restored.addressById('a1')?.city, 'Jinja');

      restored.removeAddress('a1');
      expect(restored.addresses, isEmpty);
    });

    test('seeds a default address only on the first launch', () {
      final first = ProfileProvider(store: ProfileStore(prefs), seedDemoData: true);
      first.load();
      expect(first.addresses, hasLength(1));
      first.removeAddress(first.defaultAddress!.id);
      expect(first.addresses, isEmpty);

      final second = ProfileProvider(store: ProfileStore(prefs), seedDemoData: true);
      second.load();
      expect(second.addresses, isEmpty);
    });
  });

  group('ThemeProvider', () {
    test('defaults to system and persists changes', () {
      final theme = ThemeProvider(store: ThemeStore(prefs));
      expect(theme.mode, ThemeMode.system);
      var notified = 0;
      theme.addListener(() => notified++);
      theme.setMode(ThemeMode.dark);
      theme.setMode(ThemeMode.dark);
      expect(theme.mode, ThemeMode.dark);
      expect(notified, 1);

      final restored = ThemeProvider(store: ThemeStore(prefs));
      expect(restored.mode, ThemeMode.dark);
    });

    test('clearAll wipes every Duka key', () async {
      final cart = createCart();
      cart.add(product('honey'));
      ThemeProvider(store: ThemeStore(prefs)).setMode(ThemeMode.light);
      await settle();
      expect(prefs.getString(PrefKeys.cart), isNotNull);
      await AppPreferences.clearAll(prefs);
      expect(prefs.getString(PrefKeys.cart), isNull);
      expect(prefs.getString(PrefKeys.theme), isNull);
    });
  });
}
