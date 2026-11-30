enum PromoType { percent, fixed, freeShipping }

/// A discount code that can be applied to a cart.
class PromoCode {
  const PromoCode({
    required this.code,
    required this.description,
    required this.type,
    required this.value,
    this.minSubtotal = 0,
  });

  final String code;
  final String description;
  final PromoType type;

  /// Percentage (e.g. 10) or amount in UGX (e.g. 5000), depending on [type].
  final double value;
  final double minSubtotal;

  bool get isFreeShipping => type == PromoType.freeShipping;

  double discountFor(double subtotal) {
    switch (type) {
      case PromoType.percent:
        return subtotal * value / 100;
      case PromoType.fixed:
        return value.clamp(0, subtotal).toDouble();
      case PromoType.freeShipping:
        return 0;
    }
  }
}

/// Outcome of validating a promo code against a cart subtotal.
class PromoResult {
  const PromoResult._(this.promo, this.message);

  final PromoCode? promo;
  final String? message;

  bool get isSuccess => promo != null;

  static PromoResult success(PromoCode promo) => PromoResult._(promo, null);

  static PromoResult failure(String message) => PromoResult._(null, message);
}
