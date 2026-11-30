import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart' show ChangeNotifier;

import '../core/formatters.dart';
import '../core/pricing.dart';
import '../core/product_lookup.dart';
import '../data/demo_data.dart';
import '../data/local_stores.dart';
import '../models/address.dart';
import '../models/order.dart';
import 'cart_provider.dart';

/// Order history, persisted locally. New orders start as [OrderStatus.processing].
class OrdersProvider extends ChangeNotifier {
  OrdersProvider({
    required OrdersStore store,
    required ProductLookup lookup,
    this.seedDemoData = true,
  }) : _store = store,
       _lookup = lookup;

  final OrdersStore _store;
  final ProductLookup _lookup;
  final bool seedDemoData;
  final List<Order> _orders = [];
  final Random _random = Random();

  /// Newest first.
  List<Order> get orders => List.unmodifiable(_orders);

  Order? orderById(String id) {
    for (final order in _orders) {
      if (order.id == id) {
        return order;
      }
    }
    return null;
  }

  Future<void> load() async {
    _orders
      ..clear()
      ..addAll(_store.read());
    if (_orders.isEmpty && seedDemoData && !_store.hasSeeded) {
      _orders.addAll(DemoData.sampleOrders());
      await _store.markSeeded();
      await _persist();
    }
    _orders.sort((a, b) => b.placedAt.compareTo(a.placedAt));
    notifyListeners();
  }

  /// Converts the cart into an order and empties the cart.
  Order placeOrder({
    required CartProvider cart,
    required Address address,
    required PaymentMethod payment,
    required DeliveryMethod delivery,
  }) {
    final now = DateTime.now();
    final totals = PricingCalculator.totals(
      subtotal: cart.subtotal,
      promo: cart.promo,
      delivery: delivery,
    );
    final order = Order(
      id: _newOrderId(now),
      items: [for (final item in cart.items) OrderItem.fromCartItem(item)],
      subtotal: totals.subtotal,
      discount: totals.discount,
      shipping: totals.shipping,
      total: totals.total,
      promoCode: cart.promo?.code,
      address: address,
      payment: payment,
      delivery: delivery,
      placedAt: now,
      estimatedDelivery: now.add(Duration(days: delivery.days)),
      status: OrderStatus.processing,
    );
    _orders.insert(0, order);
    cart.clear();
    unawaited(_persist());
    notifyListeners();
    return order;
  }

  /// Only orders that have not shipped yet can be cancelled.
  bool cancelOrder(String id) {
    final index = _orders.indexWhere((order) => order.id == id);
    if (index == -1) {
      return false;
    }
    final order = _orders[index];
    if (!order.canCancel) {
      return false;
    }
    _orders[index] = order.copyWith(status: OrderStatus.cancelled);
    unawaited(_persist());
    notifyListeners();
    return true;
  }

  /// Puts every item of [order] back into the cart.
  void reorder(Order order, CartProvider cart) {
    for (final item in order.items) {
      final product = _lookup(item.productId);
      if (product == null) {
        continue;
      }
      cart.add(
        product,
        color: product.colorNamed(item.color),
        size: item.size,
        quantity: item.quantity,
      );
    }
  }

  void clearAll() {
    _orders.clear();
    unawaited(_store.clear());
    notifyListeners();
  }

  /// Restores the bundled demo orders (used by "Reset demo data").
  Future<void> reseed() async {
    _orders
      ..clear()
      ..addAll(DemoData.sampleOrders());
    await _store.markSeeded();
    await _persist();
    notifyListeners();
  }

  String _newOrderId(DateTime now) {
    final suffix = _random.nextInt(9000) + 1000;
    return 'DK-${now.year}${Formatters.two(now.month)}${Formatters.two(now.day)}-$suffix';
  }

  Future<void> _persist() => _store.write(_orders);
}
