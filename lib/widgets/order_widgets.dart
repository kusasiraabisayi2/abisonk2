import 'package:flutter/material.dart';

import '../core/formatters.dart';
import '../models/order.dart';
import '../models/review.dart';
import 'rating_price.dart';

/// Coloured pill showing an order's status.
class OrderStatusChip extends StatelessWidget {
  const OrderStatusChip({super.key, required this.status});

  final OrderStatus status;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: status.color.withValues(alpha: 0.12),
        borderRadius: const BorderRadius.all(Radius.circular(999)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(status.icon, size: 14, color: status.color),
          const SizedBox(width: 5),
          Text(
            status.label,
            style: textTheme.labelMedium?.copyWith(
              color: status.color,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

/// Vertical progress of an order: Placed → Shipped → Delivered.
class OrderTimeline extends StatelessWidget {
  const OrderTimeline({super.key, required this.order});

  final Order order;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final cancelled = order.status == OrderStatus.cancelled;

    final steps = <({String title, String? subtitle, bool done, bool active})>[
      (
        title: 'Order placed',
        subtitle: Formatters.dateTime(order.placedAt),
        done: true,
        active: order.status == OrderStatus.processing,
      ),
      (
        title: 'Shipped',
        subtitle: order.status == OrderStatus.shipped ||
                order.status == OrderStatus.delivered
            ? 'On the way to ${order.address.city}'
            : 'Pending',
        done: order.status == OrderStatus.shipped ||
            order.status == OrderStatus.delivered,
        active: order.status == OrderStatus.shipped,
      ),
      (
        title: 'Delivered',
        subtitle: order.status == OrderStatus.delivered
            ? 'Arrived ${Formatters.date(order.estimatedDelivery)}'
            : 'Estimated ${Formatters.date(order.estimatedDelivery)}',
        done: order.status == OrderStatus.delivered,
        active: false,
      ),
    ];

    if (cancelled) {
      return Row(
        children: [
          Icon(Icons.cancel_outlined, color: scheme.error),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'This order was cancelled on ${Formatters.date(order.placedAt)}. '
              'Any payment made has been refunded.',
              style: textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ),
        ],
      );
    }

    return Column(
      children: [
        for (var index = 0; index < steps.length; index++)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  width: 32,
                  child: Column(
                    children: [
                      Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: steps[index].done ? scheme.primary : scheme.surface,
                          border: Border.all(
                            color: steps[index].done
                                ? scheme.primary
                                : scheme.outline,
                            width: 2,
                          ),
                        ),
                        child: steps[index].done
                            ? const Icon(
                                Icons.check_rounded,
                                size: 14,
                                color: Colors.white,
                              )
                            : null,
                      ),
                      if (index < steps.length - 1)
                        Expanded(
                          child: Container(
                            width: 2,
                            margin: const EdgeInsets.symmetric(vertical: 2),
                            color: steps[index].done
                                ? scheme.primary
                                : scheme.outlineVariant,
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                      bottom: index < steps.length - 1 ? 18 : 0,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          steps[index].title,
                          style: textTheme.titleSmall?.copyWith(
                            color: steps[index].done || steps[index].active
                                ? scheme.onSurface
                                : scheme.onSurfaceVariant,
                          ),
                        ),
                        if (steps[index].subtitle != null)
                          Text(
                            steps[index].subtitle!,
                            style: textTheme.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// Single customer review.
class ReviewTile extends StatelessWidget {
  const ReviewTile({super.key, required this.review});

  final Review review;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: scheme.primaryContainer,
            child: Text(
              Formatters.initials(review.author),
              style: textTheme.labelLarge?.copyWith(
                color: scheme.onPrimaryContainer,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(review.author, style: textTheme.titleSmall),
                    ),
                    Text(
                      Formatters.date(review.date),
                      style: textTheme.bodySmall,
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                RatingStars(rating: review.rating, size: 13),
                const SizedBox(height: 6),
                Text(review.comment, style: textTheme.bodyMedium),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Animated check mark for the order-success screen.
class SuccessCheck extends StatelessWidget {
  const SuccessCheck({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 650),
      curve: Curves.easeOutBack,
      builder: (context, value, _) => Transform.scale(
        scale: value,
        child: Container(
          width: 104,
          height: 104,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: scheme.primary,
            boxShadow: [
              BoxShadow(
                color: scheme.primary.withValues(alpha: 0.35),
                blurRadius: 24,
                spreadRadius: 2,
              ),
            ],
          ),
          child: const Icon(Icons.check_rounded, size: 56, color: Colors.white),
        ),
      ),
    );
  }
}
