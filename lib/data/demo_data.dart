import '../core/pricing.dart';
import '../models/address.dart';
import '../models/cart_item.dart';
import '../models/order.dart';
import 'catalog_repository.dart';

/// Sample content used to make a fresh install feel alive.
abstract final class DemoData {
  static const String defaultName = 'Abisayi';
  static const String defaultEmail = 'abisayi@example.com';
  static const String defaultPhone = '+256 700 123 456';

  static Address defaultAddress({String id = 'addr-home'}) => Address(
    id: id,
    fullName: 'Abisayi Kusasira',
    phone: defaultPhone,
    street: 'Plot 12, Kampala Road',
    city: 'Kampala',
    note: 'Near Shoprite, 2nd floor',
  );

  static List<Order> sampleOrders() {
    final now = DateTime.now();
    final headphones = CatalogRepository.productById('headphones');
    final earbuds = CatalogRepository.productById('earbuds');
    final coffee = CatalogRepository.productById('coffee');
    final honey = CatalogRepository.productById('honey');
    final avocado = CatalogRepository.productById('avocado');

    final orders = <Order>[];

    if (headphones != null && earbuds != null) {
      orders.add(
        _order(
          id: 'DK-DEMO-1042',
          items: [
            CartItem(
              product: headphones,
              quantity: 1,
              color: headphones.colors.first,
            ),
            CartItem(product: earbuds, quantity: 1),
          ],
          placedAt: now.subtract(const Duration(days: 6)),
          status: OrderStatus.delivered,
          payment: PaymentMethod.momo,
          delivery: DeliveryMethod.standard,
        ),
      );
    }

    if (coffee != null && honey != null && avocado != null) {
      orders.add(
        _order(
          id: 'DK-DEMO-1187',
          items: [
            CartItem(product: coffee, quantity: 2),
            CartItem(product: honey, quantity: 1),
            CartItem(product: avocado, quantity: 1),
          ],
          placedAt: now.subtract(const Duration(days: 1, hours: 3)),
          status: OrderStatus.shipped,
          payment: PaymentMethod.airtel,
          delivery: DeliveryMethod.express,
        ),
      );
    }

    return orders;
  }

  static Order _order({
    required String id,
    required List<CartItem> items,
    required DateTime placedAt,
    required OrderStatus status,
    required PaymentMethod payment,
    required DeliveryMethod delivery,
  }) {
    final subtotal = items.fold<double>(
      0,
      (sum, item) => sum + item.lineTotal,
    );
    final totals = PricingCalculator.totals(
      subtotal: subtotal,
      promo: null,
      delivery: delivery,
    );
    return Order(
      id: id,
      items: items.map(OrderItem.fromCartItem).toList(),
      subtotal: totals.subtotal,
      discount: totals.discount,
      shipping: totals.shipping,
      total: totals.total,
      address: defaultAddress(),
      payment: payment,
      delivery: delivery,
      placedAt: placedAt,
      estimatedDelivery: placedAt.add(Duration(days: delivery.days)),
      status: status,
    );
  }
}
