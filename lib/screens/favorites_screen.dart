import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_navigator.dart';
import '../providers/favorites_provider.dart';
import '../providers/main_shell_provider.dart';
import '../widgets/app_button.dart';
import '../widgets/product_card.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final favorites = context.watch<FavoritesProvider>();
    final products = favorites.products;
    final shell = context.read<MainShellProvider>();
    final columns = MediaQuery.sizeOf(context).width >= 900 ? 4 : 2;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          favorites.isEmpty ? 'Favorites' : 'Favorites (${favorites.count})',
        ),
      ),
      body: favorites.isEmpty
          ? EmptyState(
              icon: Icons.favorite_border_rounded,
              title: 'No favorites yet',
              message: 'Tap the heart on any product to save it here for later.',
              actionLabel: 'Explore products',
              onAction: () {
                AppNavigator.popToRoot(context);
                shell.setIndex(MainShellProvider.exploreIndex);
              },
            )
          : GridView.builder(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: columns,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 0.72,
              ),
              itemCount: products.length,
              itemBuilder: (context, index) => ProductCard(product: products[index]),
            ),
    );
  }
}
