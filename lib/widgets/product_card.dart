import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_navigator.dart';
import '../core/theme/app_colors.dart';
import '../models/product.dart';
import '../providers/favorites_provider.dart';
import '../screens/product_detail_screen.dart';
import 'product_image.dart';
import 'product_tag_chip.dart';
import 'rating_price.dart';

/// Heart toggle backed by [FavoritesProvider].
class FavoriteButton extends StatelessWidget {
  const FavoriteButton({
    super.key,
    required this.productId,
    this.size = 20,
    this.filled = true,
  });

  final String productId;
  final double size;

  /// Whether to draw a surface-coloured circle behind the icon.
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Consumer<FavoritesProvider>(
      builder: (context, favorites, _) {
        final isFavorite = favorites.isFavorite(productId);
        return Material(
          color: filled ? scheme.surface.withValues(alpha: 0.92) : Colors.transparent,
          shape: const CircleBorder(),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: () => favorites.toggleById(productId),
            child: Padding(
              padding: EdgeInsets.all(size / 3),
              child: Icon(
                isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                size: size,
                color: isFavorite ? AppColors.danger : scheme.onSurfaceVariant,
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Grid / list product card: image, tag, favourite, name, rating and price.
class ProductCard extends StatelessWidget {
  const ProductCard({super.key, required this.product, this.onTap});

  final Product product;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return GestureDetector(
      onTap:
          onTap ??
          () => AppNavigator.open(
            context,
            ProductDetailScreen(productId: product.id),
          ),
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: scheme.surface,
          borderRadius: const BorderRadius.all(Radius.circular(16)),
          border: Border.all(color: scheme.outlineVariant),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ProductImage(imageAsset: product.imageAsset),
                  if (product.tag != ProductTag.none)
                    Positioned(
                      top: 8,
                      left: 8,
                      child: ProductTagChip(
                        tag: product.tag,
                        discountPercent: product.discountPercent,
                        solid: true,
                      ),
                    ),
                  Positioned(
                    top: 6,
                    right: 6,
                    child: FavoriteButton(productId: product.id, size: 18),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 10, 10, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name,
                    style: textTheme.titleSmall,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  RatingStars(rating: product.rating, size: 13),
                  const SizedBox(height: 6),
                  PriceText(price: product.price, oldPrice: product.oldPrice),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
