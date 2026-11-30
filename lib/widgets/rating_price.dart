import 'package:flutter/material.dart';

import '../core/formatters.dart';
import '../core/theme/app_colors.dart';

/// Five-star rating with half-star support.
class RatingStars extends StatelessWidget {
  const RatingStars({
    super.key,
    required this.rating,
    this.size = 14,
    this.showValue = true,
  });

  final double rating;
  final double size;
  final bool showValue;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var index = 0; index < 5; index++)
          Icon(_iconFor(index), size: size, color: AppColors.star),
        if (showValue) ...[
          const SizedBox(width: 4),
          Text(
            rating.toStringAsFixed(1),
            style: textTheme.labelMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ],
    );
  }

  IconData _iconFor(int index) {
    if (rating >= index + 1) {
      return Icons.star_rounded;
    }
    if (rating >= index + 0.5) {
      return Icons.star_half_rounded;
    }
    return Icons.star_border_rounded;
  }
}

/// Current price with an optional struck-through original price.
class PriceText extends StatelessWidget {
  const PriceText({super.key, required this.price, this.oldPrice, this.style});

  final double price;
  final double? oldPrice;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final baseStyle = style ?? textTheme.titleMedium;
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: Formatters.price(price),
            style: baseStyle?.copyWith(fontWeight: FontWeight.w700),
          ),
          if (oldPrice != null && oldPrice! > price)
            TextSpan(
              text: '  ${Formatters.price(oldPrice!)}',
              style: textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.outline,
                decoration: TextDecoration.lineThrough,
                decorationColor: Theme.of(context).colorScheme.outline,
              ),
            ),
        ],
      ),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }
}
