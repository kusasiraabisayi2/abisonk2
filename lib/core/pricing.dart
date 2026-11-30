import '../models/order.dart';
import '../models/promo_code.dart';

/// Immutable breakdown of what an order costs.
class OrderTotals {
  const OrderTotals({
    required this.subtotal,
    required this.discount,
    required this.shipping,
  });

  final double subtotal;
  final double discount;
  final double shipping;

  double get payableSubtotal => subtotal - discount;
  double get total => payableSubtotal + shipping;
}

/// Pure pricing rules shared by the cart, checkout and order placement.
abstract final class PricingCalculator {
  /// Orders at or above this amount ship for free (unless a promo says so).
  static const double freeShippingThreshold = 100000;

  static double discountFor({
    required double subtotal,
    required PromoCode? promo,
  }) => promo?.discountFor(subtotal) ?? 0;

  static double shippingFor({
    required double payableSubtotal,
    required DeliveryMethod delivery,
    required PromoCode? promo,
  }) {
    if (promo != null && promo.isFreeShipping) {
      return 0;
    }
    if (payableSubtotal >= freeShippingThreshold) {
      return 0;
    }
    return delivery.fee;
  }

  static OrderTotals totals({
    required double subtotal,
    required PromoCode? promo,
    required DeliveryMethod delivery,
  }) {
    final discount = discountFor(subtotal: subtotal, promo: promo);
    final shipping = shippingFor(
      payableSubtotal: subtotal - discount,
      delivery: delivery,
      promo: promo,
    );
    return OrderTotals(
      subtotal: subtotal,
      discount: discount,
      shipping: shipping,
    );
  }
}
