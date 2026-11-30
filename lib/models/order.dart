import 'package:flutter/material.dart';

import 'address.dart';
import 'cart_item.dart';

enum OrderStatus {
  processing('Processing', Icons.hourglass_top_rounded, Color(0xFFD97706)),
  shipped('Shipped', Icons.local_shipping_rounded, Color(0xFF2563EB)),
  delivered('Delivered', Icons.check_circle_rounded, Color(0xFF16A34A)),
  cancelled('Cancelled', Icons.cancel_outlined, Color(0xFFDC2626));

  const OrderStatus(this.label, this.icon, this.color);

  final String label;
  final IconData icon;
  final Color color;
}

enum PaymentMethod {
  momo('MTN Mobile Money', Icons.phone_android_rounded, true),
  airtel('Airtel Money', Icons.phone_iphone_rounded, true),
  card('Debit / credit card', Icons.credit_card_rounded, false),
  cash('Cash on delivery', Icons.payments_rounded, false);

  const PaymentMethod(this.label, this.icon, this.requiresPhone);

  final String label;
  final IconData icon;

  /// Whether the customer must supply a phone number to pay with this method.
  final bool requiresPhone;
}

enum DeliveryMethod {
  standard(
    'Standard delivery',
    '2–3 business days',
    3000.0,
    3,
    Icons.local_shipping_outlined,
  ),
  express(
    'Express delivery',
    'Same day · order before 2 PM',
    7000.0,
    1,
    Icons.bolt_rounded,
  );

  const DeliveryMethod(this.label, this.eta, this.fee, this.days, this.icon);

  final String label;
  final String eta;
  final double fee;
  final int days;
  final IconData icon;
}

/// A snapshot of a cart item at the time an order was placed.
class OrderItem {
  const OrderItem({
    required this.productId,
    required this.name,
    required this.imageAsset,
    required this.unitPrice,
    required this.quantity,
    this.color,
    this.size,
  });

  factory OrderItem.fromCartItem(CartItem item) => OrderItem(
    productId: item.product.id,
    name: item.product.name,
    imageAsset: item.product.imageAsset,
    unitPrice: item.product.price,
    quantity: item.quantity,
    color: item.color?.name,
    size: item.size,
  );

  factory OrderItem.fromJson(Map<String, dynamic> json) => OrderItem(
    productId: json['productId'] as String? ?? '',
    name: json['name'] as String? ?? '',
    imageAsset: json['imageAsset'] as String? ?? '',
    unitPrice: _toDouble(json['unitPrice']),
    quantity: json['quantity'] as int? ?? 1,
    color: json['color'] as String?,
    size: json['size'] as String?,
  );

  final String productId;
  final String name;
  final String imageAsset;
  final double unitPrice;
  final int quantity;
  final String? color;
  final String? size;

  double get lineTotal => unitPrice * quantity;

  String? get variantLabel {
    final parts = <String>[];
    if (color != null) {
      parts.add(color!);
    }
    if (size != null) {
      parts.add('Size ${size!}');
    }
    return parts.isEmpty ? null : parts.join(' · ');
  }

  Map<String, dynamic> toJson() => {
    'productId': productId,
    'name': name,
    'imageAsset': imageAsset,
    'unitPrice': unitPrice,
    'quantity': quantity,
    'color': color,
    'size': size,
  };
}

/// A placed order.
class Order {
  const Order({
    required this.id,
    required this.items,
    required this.subtotal,
    required this.discount,
    required this.shipping,
    required this.total,
    required this.address,
    required this.payment,
    required this.delivery,
    required this.placedAt,
    required this.estimatedDelivery,
    required this.status,
    this.promoCode,
  });

  factory Order.fromJson(Map<String, dynamic> json) => Order(
    id: json['id'] as String? ?? '',
    items:
        (json['items'] as List? ?? const [])
            .whereType<Map<String, dynamic>>()
            .map(OrderItem.fromJson)
            .toList(),
    subtotal: _toDouble(json['subtotal']),
    discount: _toDouble(json['discount']),
    shipping: _toDouble(json['shipping']),
    total: _toDouble(json['total']),
    promoCode: json['promoCode'] as String?,
    address: Address.fromJson(
      json['address'] as Map<String, dynamic>? ?? const <String, dynamic>{},
    ),
    payment: _enumByName(
      PaymentMethod.values,
      json['payment'],
      PaymentMethod.momo,
    ),
    delivery: _enumByName(
      DeliveryMethod.values,
      json['delivery'],
      DeliveryMethod.standard,
    ),
    placedAt: _toDate(json['placedAt']),
    estimatedDelivery: _toDate(json['estimatedDelivery']),
    status: _enumByName(
      OrderStatus.values,
      json['status'],
      OrderStatus.processing,
    ),
  );

  final String id;
  final List<OrderItem> items;
  final double subtotal;
  final double discount;
  final double shipping;
  final double total;
  final String? promoCode;
  final Address address;
  final PaymentMethod payment;
  final DeliveryMethod delivery;
  final DateTime placedAt;
  final DateTime estimatedDelivery;
  final OrderStatus status;

  int get itemCount => items.fold(0, (sum, item) => sum + item.quantity);

  bool get canCancel => status == OrderStatus.processing;

  Order copyWith({OrderStatus? status}) => Order(
    id: id,
    items: items,
    subtotal: subtotal,
    discount: discount,
    shipping: shipping,
    total: total,
    promoCode: promoCode,
    address: address,
    payment: payment,
    delivery: delivery,
    placedAt: placedAt,
    estimatedDelivery: estimatedDelivery,
    status: status ?? this.status,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'items': items.map((item) => item.toJson()).toList(),
    'subtotal': subtotal,
    'discount': discount,
    'shipping': shipping,
    'total': total,
    'promoCode': promoCode,
    'address': address.toJson(),
    'payment': payment.name,
    'delivery': delivery.name,
    'placedAt': placedAt.toIso8601String(),
    'estimatedDelivery': estimatedDelivery.toIso8601String(),
    'status': status.name,
  };
}

double _toDouble(Object? value) => value is num ? value.toDouble() : 0;

DateTime _toDate(Object? value) =>
    value is String ? (DateTime.tryParse(value) ?? DateTime.now()) : DateTime.now();

T _enumByName<T extends Enum>(List<T> values, Object? name, T fallback) {
  if (name is String) {
    for (final value in values) {
      if (value.name == name) {
        return value;
      }
    }
  }
  return fallback;
}
