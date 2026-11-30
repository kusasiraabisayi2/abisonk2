import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/category.dart';
import '../models/product.dart';
import '../models/promo_banner.dart';
import '../models/review.dart';

/// In-memory "backend" for the catalogue. Swapping this for a real API
/// only requires keeping the same public surface.
abstract final class CatalogRepository {
  static const List<Category> categories = [
    Category(
      id: 'electronics',
      name: 'Electronics',
      imageAsset: 'assets/images/categories/electronics.jpg',
      icon: Icons.headphones_rounded,
      color: Color(0xFF2563EB),
    ),
    Category(
      id: 'fashion',
      name: 'Fashion',
      imageAsset: 'assets/images/categories/fashion.jpg',
      icon: Icons.checkroom_rounded,
      color: Color(0xFFDB2777),
    ),
    Category(
      id: 'home',
      name: 'Home & Living',
      imageAsset: 'assets/images/categories/home.jpg',
      icon: Icons.chair_rounded,
      color: Color(0xFFD97706),
    ),
    Category(
      id: 'beauty',
      name: 'Beauty',
      imageAsset: 'assets/images/categories/beauty.jpg',
      icon: Icons.spa_rounded,
      color: Color(0xFFEC4899),
    ),
    Category(
      id: 'sports',
      name: 'Sports',
      imageAsset: 'assets/images/categories/sports.jpg',
      icon: Icons.fitness_center_rounded,
      color: Color(0xFF059669),
    ),
    Category(
      id: 'grocery',
      name: 'Grocery',
      imageAsset: 'assets/images/categories/grocery.jpg',
      icon: Icons.shopping_basket_rounded,
      color: Color(0xFF65A30D),
    ),
  ];

  static const List<PromoBanner> banners = [
    PromoBanner(
      eyebrow: 'Mega Sale',
      title: 'Up to 20% off electronics',
      subtitle: 'Headphones, smartwatches & more — this week only.',
      imageAsset: 'assets/images/banners/electronics-sale.jpg',
      ctaLabel: 'Shop electronics',
      categoryId: 'electronics',
    ),
    PromoBanner(
      eyebrow: 'New in',
      title: 'Fresh looks for the season',
      subtitle: 'Discover the latest arrivals in fashion & home.',
      imageAsset: 'assets/images/banners/new-arrivals.jpg',
      ctaLabel: 'Explore new in',
    ),
    PromoBanner(
      eyebrow: 'Duka Delivery',
      title: 'Free delivery over UGX 100,000',
      subtitle: 'Fast, tracked shipping across Kampala & Uganda.',
      imageAsset: 'assets/images/banners/delivery.jpg',
      ctaLabel: 'Start shopping',
    ),
  ];

  static const List<Product> products = [
    // ------------------------------------------------------------------
    // Electronics
    // ------------------------------------------------------------------
    Product(
      id: 'headphones',
      name: 'Aura Wireless Headphones',
      description:
          'Over-ear wireless headphones with active noise cancellation, '
          '40-hour battery life and plush memory-foam ear cushions. '
          'Foldable design with a travel case included.',
      categoryId: 'electronics',
      categoryName: 'Electronics',
      imageAsset: 'assets/images/products/headphones.jpg',
      price: 289000,
      oldPrice: 349000,
      rating: 4.8,
      reviewCount: 1240,
      soldCount: 3100,
      stock: 24,
      colors: [
        ProductColor('Black', 0xFF1F2937),
        ProductColor('Silver', 0xFFCBD5E1),
      ],
      tags: ['headphones', 'audio', 'wireless', 'bluetooth', 'anc', 'music'],
      tag: ProductTag.sale,
      isFeatured: true,
      ageInDays: 420,
    ),
    Product(
      id: 'smartwatch',
      name: 'Pulse Smart Watch',
      description:
          'AMOLED always-on display, heart-rate and SpO2 tracking, 14-day '
          'battery and 5 ATM water resistance. Works with Android and iOS.',
      categoryId: 'electronics',
      categoryName: 'Electronics',
      imageAsset: 'assets/images/products/smartwatch.jpg',
      price: 185000,
      oldPrice: 220000,
      rating: 4.6,
      reviewCount: 860,
      soldCount: 1900,
      stock: 31,
      colors: [
        ProductColor('Midnight', 0xFF111827),
        ProductColor('Forest', 0xFF0E7C66),
      ],
      tags: ['watch', 'smartwatch', 'fitness', 'tracker'],
      tag: ProductTag.sale,
      isFeatured: true,
      ageInDays: 300,
    ),
    Product(
      id: 'speaker',
      name: 'Boom Portable Speaker',
      description:
          '360° sound in a compact, IPX7 waterproof body. 20 hours of playtime, '
          'built-in microphone and pair-two stereo mode.',
      categoryId: 'electronics',
      categoryName: 'Electronics',
      imageAsset: 'assets/images/products/speaker.jpg',
      price: 95000,
      rating: 4.5,
      reviewCount: 540,
      soldCount: 1420,
      stock: 40,
      colors: [
        ProductColor('Charcoal', 0xFF374151),
        ProductColor('Teal', 0xFF0E7C66),
      ],
      tags: ['speaker', 'audio', 'bluetooth', 'portable', 'music'],
      tag: ProductTag.bestSeller,
      isFeatured: true,
      ageInDays: 540,
    ),
    Product(
      id: 'phone',
      name: 'Nova 5G Smartphone (128 GB)',
      description:
          '6.6" 120 Hz display, 50 MP triple camera, 5000 mAh battery with '
          '33 W fast charging and 128 GB of storage.',
      categoryId: 'electronics',
      categoryName: 'Electronics',
      imageAsset: 'assets/images/products/phone.jpg',
      price: 1150000,
      rating: 4.9,
      reviewCount: 2310,
      soldCount: 5200,
      stock: 12,
      colors: [
        ProductColor('Stellar Black', 0xFF111827),
        ProductColor('Ocean Blue', 0xFF1D4ED8),
      ],
      tags: ['phone', 'smartphone', '5g', 'mobile', 'android'],
      tag: ProductTag.newArrival,
      isFeatured: true,
      ageInDays: 21,
    ),
    Product(
      id: 'earbuds',
      name: 'Buds Pro Wireless Earbuds',
      description:
          'True wireless earbuds with hybrid noise cancellation, wireless '
          'charging case and 28 hours of total listening time.',
      categoryId: 'electronics',
      categoryName: 'Electronics',
      imageAsset: 'assets/images/products/earbuds.jpg',
      price: 120000,
      oldPrice: 145000,
      rating: 4.4,
      reviewCount: 1980,
      soldCount: 6100,
      stock: 55,
      colors: [ProductColor('White', 0xFFF8FAFC)],
      tags: ['earbuds', 'audio', 'wireless', 'bluetooth', 'music'],
      tag: ProductTag.hot,
      ageInDays: 260,
    ),

    // ------------------------------------------------------------------
    // Fashion
    // ------------------------------------------------------------------
    Product(
      id: 'sneakers',
      name: 'Court Leather Sneakers',
      description:
          'Minimal white leather sneakers with a cushioned insole and '
          'durable rubber sole. Pairs with everything, built to last.',
      categoryId: 'fashion',
      categoryName: 'Fashion',
      imageAsset: 'assets/images/products/sneakers.jpg',
      price: 145000,
      oldPrice: 180000,
      rating: 4.7,
      reviewCount: 760,
      soldCount: 2100,
      stock: 18,
      colors: [
        ProductColor('White', 0xFFF8FAFC),
        ProductColor('Black', 0xFF1F2937),
      ],
      sizes: ['39', '40', '41', '42', '43', '44', '45'],
      tags: ['sneakers', 'shoes', 'leather', 'white'],
      tag: ProductTag.sale,
      isFeatured: true,
      ageInDays: 380,
    ),
    Product(
      id: 'denim-jacket',
      name: 'Classic Denim Jacket',
      description:
          'Timeless trucker-style jacket in 100% cotton denim with brass '
          'buttons and two chest pockets. Gets better with every wash.',
      categoryId: 'fashion',
      categoryName: 'Fashion',
      imageAsset: 'assets/images/products/denim-jacket.jpg',
      price: 110000,
      rating: 4.5,
      reviewCount: 320,
      soldCount: 890,
      stock: 26,
      colors: [
        ProductColor('Indigo', 0xFF1E3A8A),
        ProductColor('Washed Blue', 0xFF60A5FA),
      ],
      sizes: ['S', 'M', 'L', 'XL'],
      tags: ['jacket', 'denim', 'jeans', 'men', 'women'],
      ageInDays: 600,
    ),
    Product(
      id: 'ankara-dress',
      name: 'Ankara Print Maxi Dress',
      description:
          'Vibrant Ankara cotton maxi dress with a flattering wrap silhouette, '
          'pockets and a matching belt. Made in Kampala.',
      categoryId: 'fashion',
      categoryName: 'Fashion',
      imageAsset: 'assets/images/products/ankara-dress.jpg',
      price: 85000,
      rating: 4.8,
      reviewCount: 410,
      soldCount: 1300,
      stock: 22,
      colors: [
        ProductColor('Sunset', 0xFFEA580C),
        ProductColor('Royal', 0xFF7C3AED),
      ],
      sizes: ['S', 'M', 'L', 'XL'],
      tags: ['dress', 'ankara', 'print', 'african', 'women', 'kitenge'],
      tag: ProductTag.newArrival,
      isFeatured: true,
      ageInDays: 12,
    ),
    Product(
      id: 'tote-bag',
      name: 'Canvas Tote Bag',
      description:
          'Heavy-duty 16 oz canvas tote with reinforced handles and an '
          'inner pocket. Perfect for market runs and laptops alike.',
      categoryId: 'fashion',
      categoryName: 'Fashion',
      imageAsset: 'assets/images/products/tote-bag.jpg',
      price: 35000,
      rating: 4.3,
      reviewCount: 220,
      soldCount: 760,
      stock: 60,
      colors: [
        ProductColor('Natural', 0xFFE7E5E4),
        ProductColor('Olive', 0xFF4D7C0F),
      ],
      tags: ['bag', 'tote', 'canvas'],
      ageInDays: 700,
    ),
    Product(
      id: 'sunglasses',
      name: 'Aviator Sunglasses',
      description:
          'Polarised UV400 aviator sunglasses with a lightweight metal frame '
          'and adjustable nose pads. Comes with a hard case.',
      categoryId: 'fashion',
      categoryName: 'Fashion',
      imageAsset: 'assets/images/products/sunglasses.jpg',
      price: 60000,
      oldPrice: 75000,
      rating: 4.6,
      reviewCount: 530,
      soldCount: 1700,
      stock: 35,
      tags: ['sunglasses', 'glasses', 'aviator', 'uv'],
      tag: ProductTag.sale,
      ageInDays: 330,
    ),

    // ------------------------------------------------------------------
    // Home & Living
    // ------------------------------------------------------------------
    Product(
      id: 'dinner-set',
      name: 'Ceramic Dinner Set (16 pcs)',
      description:
          'Service for four: dinner plates, side plates, pasta bowls and '
          'cereal bowls in a smooth cream glaze. Dishwasher and microwave safe.',
      categoryId: 'home',
      categoryName: 'Home & Living',
      imageAsset: 'assets/images/products/dinner-set.jpg',
      price: 180000,
      rating: 4.7,
      reviewCount: 290,
      soldCount: 640,
      stock: 14,
      tags: ['dinner', 'plates', 'ceramic', 'kitchen', 'crockery'],
      tag: ProductTag.bestSeller,
      isFeatured: true,
      ageInDays: 450,
    ),
    Product(
      id: 'candle',
      name: 'Scented Soy Candle — Mandarin & Patchouli',
      description:
          'Hand-poured soy wax candle in an amber glass jar with a brass lid. '
          '45 hours of burn time with bright mandarin, earthy patchouli and '
          'ylang ylang notes.',
      categoryId: 'home',
      categoryName: 'Home & Living',
      imageAsset: 'assets/images/products/candle.jpg',
      price: 25000,
      rating: 4.6,
      reviewCount: 150,
      soldCount: 520,
      stock: 80,
      tags: ['candle', 'scented', 'home', 'decor', 'soy'],
      ageInDays: 500,
    ),
    Product(
      id: 'duvet',
      name: 'Linen Duvet Cover (Queen)',
      description:
          '100% stone-washed linen duvet cover with coconut-shell buttons and '
          'hidden zipper. Breathable, soft and pre-shrunk.',
      categoryId: 'home',
      categoryName: 'Home & Living',
      imageAsset: 'assets/images/products/duvet.jpg',
      price: 160000,
      oldPrice: 195000,
      rating: 4.5,
      reviewCount: 180,
      soldCount: 410,
      stock: 16,
      colors: [
        ProductColor('Oat', 0xFFEDE9E3),
        ProductColor('Sage', 0xFF9CAF88),
      ],
      tags: ['duvet', 'bedding', 'linen', 'bedroom'],
      tag: ProductTag.sale,
      ageInDays: 290,
    ),
    Product(
      id: 'lamp',
      name: 'Minimalist Table Lamp',
      description:
          'Touch-dimmable LED table lamp with a warm 2700 K glow behind a '
          'honeycomb-patterned shade and a natural wooden frame. USB-C powered.',
      categoryId: 'home',
      categoryName: 'Home & Living',
      imageAsset: 'assets/images/products/lamp.jpg',
      price: 75000,
      rating: 4.4,
      reviewCount: 95,
      soldCount: 300,
      stock: 27,
      tags: ['lamp', 'light', 'table', 'led', 'decor'],
      tag: ProductTag.newArrival,
      ageInDays: 35,
    ),

    // ------------------------------------------------------------------
    // Beauty
    // ------------------------------------------------------------------
    Product(
      id: 'serum',
      name: 'Vitamin C Glow Serum',
      description:
          '15% stabilised vitamin C with hyaluronic acid and ferulic acid. '
          'Brightens skin and fades dark spots in 4 weeks.',
      categoryId: 'beauty',
      categoryName: 'Beauty',
      imageAsset: 'assets/images/products/serum.jpg',
      price: 55000,
      rating: 4.7,
      reviewCount: 640,
      soldCount: 2300,
      stock: 48,
      tags: ['serum', 'skincare', 'vitamin c', 'face', 'beauty'],
      tag: ProductTag.bestSeller,
      isFeatured: true,
      ageInDays: 410,
    ),
    Product(
      id: 'shampoo',
      name: 'Argan Oil Shampoo',
      description:
          'Sulphate-free shampoo infused with Moroccan argan oil. Hydrates '
          'dry hair, tames frizz and adds shine without weighing hair down.',
      categoryId: 'beauty',
      categoryName: 'Beauty',
      imageAsset: 'assets/images/products/shampoo.jpg',
      price: 32000,
      rating: 4.5,
      reviewCount: 210,
      soldCount: 980,
      stock: 70,
      tags: ['shampoo', 'hair', 'argan', 'beauty'],
      ageInDays: 520,
    ),
    Product(
      id: 'lipstick',
      name: 'Matte Lipstick Trio',
      description:
          'Three long-wearing matte shades — Terracotta, Plum and Nude Rose — '
          'with a velvety, non-drying formula.',
      categoryId: 'beauty',
      categoryName: 'Beauty',
      imageAsset: 'assets/images/products/lipstick.jpg',
      price: 40000,
      oldPrice: 50000,
      rating: 4.6,
      reviewCount: 380,
      soldCount: 1150,
      stock: 44,
      tags: ['lipstick', 'makeup', 'matte', 'lips', 'beauty'],
      tag: ProductTag.sale,
      ageInDays: 240,
    ),
    Product(
      id: 'shea-butter',
      name: 'Raw Shea Butter Cream',
      description:
          'Unrefined shea butter whipped with coconut oil and vitamin E. '
          'Deeply moisturises skin and hair. 250 ml jar.',
      categoryId: 'beauty',
      categoryName: 'Beauty',
      imageAsset: 'assets/images/products/shea-butter.jpg',
      price: 28000,
      rating: 4.8,
      reviewCount: 520,
      soldCount: 1600,
      stock: 90,
      tags: ['shea', 'butter', 'cream', 'moisturiser', 'beauty', 'skin'],
      tag: ProductTag.hot,
      ageInDays: 610,
    ),

    // ------------------------------------------------------------------
    // Sports
    // ------------------------------------------------------------------
    Product(
      id: 'yoga-mat',
      name: 'Pro Yoga Mat 6 mm',
      description:
          'Non-slip TPE yoga mat with alignment lines, 6 mm cushioning and a '
          'carry strap. Lightweight and easy to wipe clean.',
      categoryId: 'sports',
      categoryName: 'Sports',
      imageAsset: 'assets/images/products/yoga-mat.jpg',
      price: 65000,
      rating: 4.6,
      reviewCount: 270,
      soldCount: 720,
      stock: 33,
      colors: [
        ProductColor('Lavender', 0xFFC4B5FD),
        ProductColor('Charcoal', 0xFF374151),
      ],
      tags: ['yoga', 'mat', 'fitness', 'exercise', 'gym'],
      ageInDays: 360,
    ),
    Product(
      id: 'bottle',
      name: 'Insulated Steel Bottle 1 L',
      description:
          'Double-walled vacuum insulated stainless steel bottle keeps drinks '
          'cold for 24 hours or hot for 12. Leak-proof lid.',
      categoryId: 'sports',
      categoryName: 'Sports',
      imageAsset: 'assets/images/products/bottle.jpg',
      price: 38000,
      rating: 4.7,
      reviewCount: 890,
      soldCount: 2700,
      stock: 120,
      colors: [
        ProductColor('Steel', 0xFF9CA3AF),
        ProductColor('Matte Black', 0xFF111827),
      ],
      tags: ['bottle', 'water', 'steel', 'insulated', 'sports'],
      tag: ProductTag.bestSeller,
      isFeatured: true,
      ageInDays: 480,
    ),
    Product(
      id: 'dumbbell',
      name: 'Adjustable Dumbbell 20 kg',
      description:
          'Space-saving adjustable dumbbell that replaces 15 sets of weights. '
          'Twist the dial to switch from 2.5 kg to 20 kg in seconds.',
      categoryId: 'sports',
      categoryName: 'Sports',
      imageAsset: 'assets/images/products/dumbbell.jpg',
      price: 320000,
      oldPrice: 380000,
      rating: 4.5,
      reviewCount: 140,
      soldCount: 320,
      stock: 8,
      tags: ['dumbbell', 'weights', 'strength', 'gym', 'home gym'],
      tag: ProductTag.sale,
      ageInDays: 200,
    ),

    // ------------------------------------------------------------------
    // Grocery
    // ------------------------------------------------------------------
    Product(
      id: 'coffee',
      name: 'Mt. Elgon Robusta Coffee 500 g',
      description:
          'Single-origin, medium-roast whole-bean coffee from the slopes of '
          'Mt. Elgon. Rich body with notes of dark chocolate and hazelnut.',
      categoryId: 'grocery',
      categoryName: 'Grocery',
      imageAsset: 'assets/images/products/coffee.jpg',
      price: 42000,
      rating: 4.9,
      reviewCount: 1120,
      soldCount: 4400,
      stock: 150,
      tags: ['coffee', 'robusta', 'beans', 'uganda', 'roast'],
      tag: ProductTag.newArrival,
      isFeatured: true,
      ageInDays: 18,
    ),
    Product(
      id: 'honey',
      name: 'Wild Forest Honey 1 kg',
      description:
          'Raw, unfiltered honey harvested from forest hives in West Nile. '
          'Naturally rich in antioxidants — nothing added, nothing removed.',
      categoryId: 'grocery',
      categoryName: 'Grocery',
      imageAsset: 'assets/images/products/honey.jpg',
      price: 35000,
      rating: 4.8,
      reviewCount: 460,
      soldCount: 1900,
      stock: 95,
      tags: ['honey', 'raw', 'natural', 'organic'],
      tag: ProductTag.hot,
      ageInDays: 400,
    ),
    Product(
      id: 'avocado',
      name: 'Hass Avocado Box (6 pcs)',
      description:
          'Six hand-picked Hass avocados from farms in Mukono, delivered '
          'ready to ripen on your counter.',
      categoryId: 'grocery',
      categoryName: 'Grocery',
      imageAsset: 'assets/images/products/avocado.jpg',
      price: 18000,
      rating: 4.6,
      reviewCount: 330,
      soldCount: 2600,
      stock: 40,
      tags: ['avocado', 'fruit', 'fresh', 'hass'],
      ageInDays: 60,
    ),
  ];

  static Product? productById(String id) {
    for (final product in products) {
      if (product.id == id) {
        return product;
      }
    }
    return null;
  }

  static Category? categoryById(String id) {
    for (final category in categories) {
      if (category.id == id) {
        return category;
      }
    }
    return null;
  }

  static double get minProductPrice =>
      products.map((product) => product.price).reduce(math.min);

  static double get maxProductPrice =>
      products.map((product) => product.price).reduce(math.max);

  /// Simulates a network round-trip. [delay] exists so tests can run instantly.
  static Future<List<Product>> fetchProducts({
    Duration delay = const Duration(milliseconds: 600),
  }) async {
    if (delay > Duration.zero) {
      await Future<void>.delayed(delay);
    }
    return products;
  }

  /// Deterministic mock reviews for [product].
  static List<Review> reviewsFor(Product product) {
    const authors = [
      'Sarah K.',
      'Brian O.',
      'Aisha N.',
      'Denis M.',
      'Grace L.',
      'Ivan T.',
      'Patience A.',
      'Joseph S.',
    ];
    const comments = [
      'Exactly as described and delivery was quick.',
      'Great quality for the price. Would buy again.',
      'Really happy with this purchase.',
      'Good value. Packaging was neat and secure.',
      'Works perfectly, I use it every day.',
      'Solid build quality. Recommended.',
      'Better than I expected, honestly.',
      'Arrived a day early and in perfect condition.',
    ];
    // Stable hash (String.hashCode is randomised per run).
    final seed = product.id.codeUnits.fold<int>(
      0,
      (sum, unit) => (sum + unit) % 1000,
    );
    final count = 3 + seed % 3;
    final now = DateTime.now();
    return List<Review>.generate(count, (index) {
      final ratingStep = (seed + index) % 3;
      final rating = switch (ratingStep) {
        0 => product.rating,
        1 => (product.rating + 0.2).clamp(1, 5).toDouble(),
        _ => (product.rating - 0.3).clamp(1, 5).toDouble(),
      };
      return Review(
        id: '${product.id}-review-$index',
        author: authors[(seed + index) % authors.length],
        rating: rating,
        comment: comments[(seed * 3 + index) % comments.length],
        date: now.subtract(Duration(days: (index + 1) * 4 + seed % 9)),
      );
    });
  }
}
