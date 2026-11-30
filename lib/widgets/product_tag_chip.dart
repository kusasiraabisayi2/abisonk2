import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../models/product.dart';

/// Marketing chip ("20% OFF", "NEW", "HOT", "BEST SELLER").
class ProductTagChip extends StatelessWidget {
  const ProductTagChip({
    super.key,
    required this.tag,
    this.discountPercent = 0,
    this.solid = false,
  });

  final ProductTag tag;
  final int discountPercent;

  /// Solid background for use over images; tinted otherwise.
  final bool solid;

  @override
  Widget build(BuildContext context) {
    if (tag == ProductTag.none) {
      return const SizedBox.shrink();
    }
    final (label, color) = switch (tag) {
      ProductTag.sale => ('$discountPercent% OFF', AppColors.tagSale),
      ProductTag.newArrival => ('NEW', AppColors.tagNew),
      ProductTag.hot => ('HOT', AppColors.tagHot),
      ProductTag.bestSeller => ('BEST SELLER', AppColors.tagBestSeller),
      ProductTag.none => ('', AppColors.tagSale),
    };
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: solid ? color : color.withValues(alpha: 0.12),
        borderRadius: const BorderRadius.all(Radius.circular(6)),
      ),
      child: Text(
        label,
        style: textTheme.labelSmall?.copyWith(
          color: solid ? Colors.white : color,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.3,
        ),
      ),
    );
  }
}
