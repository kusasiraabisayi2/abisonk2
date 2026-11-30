import 'product.dart';

/// A product plus the chosen variant and quantity in the shopping cart.
class CartItem {
  const CartItem({
    required this.product,
    required this.quantity,
    this.color,
    this.size,
  });

  final Product product;
  final int quantity;
  final ProductColor? color;
  final String? size;

  /// Unique key for a product + variant combination.
  String get key => keyFor(product.id, color?.name, size);

  static String keyFor(String productId, String? colorName, String? size) =>
      '$productId|${colorName ?? '-'}|${size ?? '-'}';

  double get lineTotal => product.price * quantity;

  /// e.g. "Black · Size 42", or null when the product has no variants.
  String? get variantLabel {
    final parts = <String>[];
    final chosenColor = color;
    if (chosenColor != null) {
      parts.add(chosenColor.name);
    }
    final chosenSize = size;
    if (chosenSize != null) {
      parts.add('Size $chosenSize');
    }
    return parts.isEmpty ? null : parts.join(' · ');
  }

  CartItem copyWith({int? quantity}) => CartItem(
    product: product,
    quantity: quantity ?? this.quantity,
    color: color,
    size: size,
  );

  Map<String, dynamic> toJson() => {
    'productId': product.id,
    'color': color?.name,
    'size': size,
    'quantity': quantity,
  };
}
