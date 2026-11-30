import 'dart:async';

import 'package:flutter/foundation.dart' show ChangeNotifier;

import '../core/pricing.dart';
import '../core/product_lookup.dart';
import '../data/local_stores.dart';
import '../data/promo_repository.dart';
import '../models/cart_item.dart';
import '../models/order.dart';
import '../models/product.dart';
import '../models/promo_code.dart';

/// Shopping cart: items, quantities, promo code and totals.
class CartProvider extends ChangeNotifier {
  CartProvider({required ProductLookup lookup, required CartStore store})
    : _lookup = lookup,
      _store = store;

  final ProductLookup _lookup;
  final CartStore _store;

  /// Insertion-ordered so the cart lists items in the order they were added.
  final Map<String, CartItem> _items = {};
  PromoCode? _promo;
  String? _promoError;

  List<CartItem> get items => List.unmodifiable(_items.values);
  bool get isEmpty => _items.isEmpty;
  bool get isNotEmpty => _items.isNotEmpty;

  int get itemCount => _items.values.fold(
    0,
    (sum, item) => sum + item.quantity,
  );

  double get subtotal => _items.values.fold(
    0.0,
    (sum, item) => sum + item.lineTotal,
  );

  PromoCode? get promo => _promo;
  String? get promoError => _promoError;

  double get discount => PricingCalculator.discountFor(
    subtotal: subtotal,
    promo: _promo,
  );

  double get payableSubtotal => subtotal - discount;

  double get freeShippingThreshold => PricingCalculator.freeShippingThreshold;

  double get amountToFreeShipping =>
      (freeShippingThreshold - payableSubtotal).clamp(0, freeShippingThreshold).toDouble();

  double get freeShippingProgress => freeShippingThreshold == 0
      ? 1
      : (payableSubtotal / freeShippingThreshold).clamp(0, 1).toDouble();

  double shippingFor(DeliveryMethod delivery) => PricingCalculator.shippingFor(
    payableSubtotal: payableSubtotal,
    delivery: delivery,
    promo: _promo,
  );

  double totalFor(DeliveryMethod delivery) => PricingCalculator.totals(
    subtotal: subtotal,
    promo: _promo,
    delivery: delivery,
  ).total;

  bool contains(Product product) => _items.keys.any(
    (key) => key.startsWith('${product.id}|'),
  );

  void add(
    Product product, {
    ProductColor? color,
    String? size,
    int quantity = 1,
  }) {
    final key = CartItem.keyFor(product.id, color?.name, size);
    final existing = _items[key];
    if (existing != null) {
      _items[key] = existing.copyWith(quantity: existing.quantity + quantity);
    } else {
      _items[key] = CartItem(
        product: product,
        quantity: quantity,
        color: color,
        size: size,
      );
    }
    unawaited(_persist());
    notifyListeners();
  }

  void setQuantity(String key, int quantity) {
    final item = _items[key];
    if (item == null) {
      return;
    }
    if (quantity <= 0) {
      _items.remove(key);
    } else {
      _items[key] = item.copyWith(quantity: quantity);
    }
    unawaited(_persist());
    notifyListeners();
  }

  void remove(String key) {
    if (_items.remove(key) != null) {
      unawaited(_persist());
      notifyListeners();
    }
  }

  void clear() {
    if (_items.isEmpty && _promo == null) {
      return;
    }
    _items.clear();
    _promo = null;
    _promoError = null;
    unawaited(_persist());
    notifyListeners();
  }

  PromoResult applyPromo(String code) {
    final result = PromoRepository.validate(code, subtotal);
    if (result.isSuccess) {
      _promo = result.promo;
      _promoError = null;
    } else {
      _promo = null;
      _promoError = result.message;
    }
    notifyListeners();
    return result;
  }

  void removePromo() {
    if (_promo == null && _promoError == null) {
      return;
    }
    _promo = null;
    _promoError = null;
    notifyListeners();
  }

  Future<void> load() async {
    final stored = await _store.read();
    _items.clear();
    for (final entry in stored) {
      final product = _lookup(entry['productId'] as String? ?? '');
      if (product == null) {
        continue;
      }
      final color = product.colorNamed(entry['color'] as String?);
      final size = entry['size'] as String?;
      final quantity = entry['quantity'] as int? ?? 1;
      final key = CartItem.keyFor(product.id, color?.name, size);
      final existing = _items[key];
      _items[key] = existing == null
          ? CartItem(product: product, quantity: quantity, color: color, size: size)
          : existing.copyWith(quantity: existing.quantity + quantity);
    }
    notifyListeners();
  }

  Future<void> _persist() => _store.write([
    for (final item in _items.values) item.toJson(),
  ]);
}
