import '../core/formatters.dart';
import '../models/promo_code.dart';

abstract final class PromoRepository {
  static const List<PromoCode> codes = [
    PromoCode(
      code: 'DUKA10',
      description: '10% off your entire order',
      type: PromoType.percent,
      value: 10,
    ),
    PromoCode(
      code: 'WELCOME5',
      description: 'UGX 5,000 off orders above UGX 50,000',
      type: PromoType.fixed,
      value: 5000,
      minSubtotal: 50000,
    ),
    PromoCode(
      code: 'FREESHIP',
      description: 'Free delivery on any order',
      type: PromoType.freeShipping,
      value: 0,
    ),
  ];

  /// Looks up [code] (case-insensitive) and checks its minimum subtotal.
  static PromoResult validate(String code, double subtotal) {
    final normalized = code.trim().toUpperCase();
    if (normalized.isEmpty) {
      return PromoResult.failure('Enter a promo code');
    }
    for (final promo in codes) {
      if (promo.code == normalized) {
        if (subtotal < promo.minSubtotal) {
          return PromoResult.failure(
            '${promo.code} needs a subtotal of at least '
            '${Formatters.price(promo.minSubtotal)}',
          );
        }
        return PromoResult.success(promo);
      }
    }
    return PromoResult.failure('"$normalized" is not a valid promo code');
  }

  static PromoCode? byCode(String code) {
    final normalized = code.trim().toUpperCase();
    for (final promo in codes) {
      if (promo.code == normalized) {
        return promo;
      }
    }
    return null;
  }
}
