import 'package:duka/app.dart';
import 'package:duka/providers/cart_provider.dart';
import 'package:duka/providers/favorites_provider.dart';
import 'package:duka/screens/explore_screen.dart';
import 'package:duka/screens/product_detail_screen.dart';
import 'package:duka/widgets/product_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'helpers/test_providers.dart';

void main() {
  /// Tall viewport so every home section is on stage for hit-testing.
  Future<void> pumpApp(WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 2600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final providers = await testProviders();
    await tester.pumpWidget(DukaApp(providers: providers));
    await tester.pump();
  }

  /// Disposes the widget tree so periodic timers (countdown, carousel) are
  /// cancelled before the test ends.
  Future<void> tearDownApp(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
  }

  testWidgets('home renders its sections and tabs switch', (tester) async {
    await pumpApp(tester);

    expect(find.text('Popular right now'), findsOneWidget);
    expect(find.text('Shop by category'), findsOneWidget);
    expect(find.text('Flash sale'), findsOneWidget);
    expect(find.text('New arrivals'), findsOneWidget);
    expect(find.text('Electronics'), findsOneWidget);
    expect(find.byType(ProductCard), findsWidgets);

    // Home is on stage, the other tabs are not.
    expect(find.byType(ExploreScreen), findsNothing);

    await tester.tap(find.text('Explore'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byType(ExploreScreen), findsOneWidget);
    expect(find.text('All products · 24'), findsOneWidget);
    expect(find.byType(ProductCard), findsNWidgets(24));

    await tester.tap(find.text('Favorites'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('No favorites yet'), findsOneWidget);

    await tester.tap(find.text('Cart'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Your cart is empty'), findsOneWidget);

    await tester.tap(find.text('Profile'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('My orders'), findsOneWidget);

    await tearDownApp(tester);
  });

  testWidgets('searching filters the explore grid', (tester) async {
    await pumpApp(tester);

    await tester.tap(find.text('Explore'));
    await tester.pump(const Duration(milliseconds: 300));

    await tester.enterText(find.byType(TextField), 'coffee');
    await tester.pump();

    expect(find.text('1 of 24 products'), findsOneWidget);
    expect(find.text('Mt. Elgon Robusta Coffee 500 g'), findsOneWidget);
    expect(find.byType(ProductCard), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'zzzz');
    await tester.pump();
    expect(find.text('No products found'), findsOneWidget);

    await tester.tap(find.text('Clear filters'));
    await tester.pump();
    expect(find.text('All products · 24'), findsOneWidget);

    await tearDownApp(tester);
  });

  testWidgets('product detail adds to the cart and toggles favorites', (
    tester,
  ) async {
    await pumpApp(tester);

    await tester.tap(find.text('Buds Pro Wireless Earbuds').first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.byType(ProductDetailScreen), findsOneWidget);
    expect(find.text('Add to cart'), findsOneWidget);
    expect(find.text('Buy now'), findsOneWidget);
    expect(find.textContaining('reviews ·'), findsWidgets);

    final context = tester.element(find.byType(ProductDetailScreen));
    final cart = context.read<CartProvider>();
    final favorites = context.read<FavoritesProvider>();

    // Bump the quantity, then add to cart.
    await tester.tap(find.byIcon(Icons.add_rounded).first);
    await tester.pump();
    await tester.tap(find.text('Add to cart'));
    await tester.pump();
    expect(cart.itemCount, 2);
    expect(cart.items.single.product.id, 'earbuds');
    expect(find.textContaining('added to cart'), findsOneWidget);

    // Toggle the favourite heart in the app bar.
    expect(favorites.isFavorite('earbuds'), isFalse);
    await tester.tap(find.descendant(
      of: find.byType(SliverAppBar),
      matching: find.byIcon(Icons.favorite_border_rounded),
    ));
    await tester.pump();
    expect(favorites.isFavorite('earbuds'), isTrue);
    expect(
      find.descendant(
        of: find.byType(SliverAppBar),
        matching: find.byIcon(Icons.favorite_rounded),
      ),
      findsOneWidget,
    );

    await tearDownApp(tester);
  });

  testWidgets('buy now routes to checkout with the item in the cart', (
    tester,
  ) async {
    await pumpApp(tester);

    await tester.tap(find.text('Mt. Elgon Robusta Coffee 500 g').first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.byType(ProductDetailScreen), findsOneWidget);

    await tester.tap(find.text('Buy now'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));

    expect(find.text('Checkout'), findsOneWidget);
    expect(find.text('4 · Order summary'), findsOneWidget);
    expect(find.text('Place order · UGX 45,000'), findsOneWidget);
    final cart = tester.element(find.text('Checkout')).read<CartProvider>();
    expect(cart.items.single.product.id, 'coffee');

    await tearDownApp(tester);
  });
}
