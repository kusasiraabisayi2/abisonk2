import 'package:flutter/material.dart';

import '../models/category.dart';
import 'product_image.dart';

/// Round category thumbnail with a label (home page "Shop by category").
class CategoryTile extends StatelessWidget {
  const CategoryTile({
    super.key,
    required this.category,
    required this.onTap,
    this.size = 68,
  });

  final Category category;
  final VoidCallback onTap;
  final double size;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: category.color.withValues(alpha: 0.5)),
            ),
            child: ClipOval(
              child: SizedBox(
                width: size,
                height: size,
                child: ColoredBox(
                  color: category.color.withValues(alpha: 0.15),
                  child: ProductImage(imageAsset: category.imageAsset),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            category.name,
            style: textTheme.labelMedium?.copyWith(
              color: scheme.onSurface,
              fontWeight: FontWeight.w600,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
