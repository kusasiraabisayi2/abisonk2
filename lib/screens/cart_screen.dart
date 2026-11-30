import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_navigator.dart';
import '../core/formatters.dart';
import '../core/theme/app_colors.dart';
import '../models/cart_item.dart';
import '../providers/cart_provider.dart';
import '../providers/main_shell_provider.dart';
import '../widgets/app_button.dart';
import '../widgets/app_containers.dart';
import '../widgets/app_feedback.dart';
import '../widgets/product_image.dart';
import '../widgets/rating_price.dart';
import 'checkout_screen.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  Future<void> _confirmClear(BuildContext context, CartProvider cart) async {
    final confirmed = await AppFeedback.confirm(
      context,
      title: 'Empty your cart?',
      message:
          'This will remove all ${Formatters.count(cart.itemCount, 'item')} '
          'from your cart.',
      confirmLabel: 'Empty cart',
      destructive: true,
    );
    if (confirmed && context.mounted) {
      cart.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();
    final shell = context.read<MainShellProvider>();

    return Scaffold(
      appBar: AppBar(
        title: Text(cart.isEmpty ? 'My Cart' : 'My Cart (${cart.itemCount})'),
        actions: [
          if (cart.isNotEmpty)
            TextButton(
              onPressed: () => unawaited(_confirmClear(context, cart)),
              child: const Text('Clear'),
            ),
        ],
      ),
      body: cart.isEmpty
          ? EmptyState(
              icon: Icons.shopping_bag_outlined,
              title: 'Your cart is empty',
              message: 'Browse the catalogue and add something you love.',
              actionLabel: 'Start shopping',
              onAction: () => shell.setIndex(MainShellProvider.exploreIndex),
            )
          : Column(
              children: [
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                    children: [
                      _FreeShippingProgress(cart: cart),
                      const SizedBox(height: 12),
                      _PromoCodeTile(cart: cart),
                      const SizedBox(height: 16),
                      for (final item in cart.items)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: _CartTile(cart: cart, item: item),
                        ),
                      const SizedBox(height: 4),
                      AppCard(
                        child: Column(
                          children: [
                            SummaryRow(
                              label:
                                  'Subtotal (${Formatters.count(cart.itemCount, 'item')})',
                              value: Formatters.price(cart.subtotal),
                            ),
                            if (cart.discount > 0)
                              SummaryRow(
                                label: 'Discount (${cart.promo?.code ?? ''})',
                                value: '- ${Formatters.price(cart.discount)}',
                                valueColor: AppColors.success,
                              ),
                            const SummaryRow(
                              label: 'Delivery',
                              value: 'At checkout',
                              note: 'Free on orders over UGX 100,000',
                            ),
                            const Divider(height: 24),
                            SummaryRow(
                              label: 'Total',
                              value: Formatters.price(cart.payableSubtotal),
                              emphasized: true,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                _CheckoutBar(cart: cart),
              ],
            ),
    );
  }
}

class _FreeShippingProgress extends StatelessWidget {
  const _FreeShippingProgress({required this.cart});

  final CartProvider cart;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final freeShipping = cart.promo?.isFreeShipping ?? false;
    final remaining = cart.amountToFreeShipping;
    final String message;
    if (freeShipping) {
      message = 'Free delivery applied with ${cart.promo!.code}';
    } else if (remaining > 0) {
      message = 'Add ${Formatters.price(remaining)} more for free delivery';
    } else {
      message = "You've unlocked free delivery";
    }
    return AppCard(
      padding: const EdgeInsets.all(12),
      color: scheme.primaryContainer.withValues(alpha: 0.45),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.local_shipping_outlined, size: 18, color: scheme.primary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(message, style: textTheme.titleSmall),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: const BorderRadius.all(Radius.circular(999)),
            child: LinearProgressIndicator(
              value: freeShipping ? 1 : cart.freeShippingProgress,
              minHeight: 6,
              backgroundColor: scheme.surfaceContainerHighest,
            ),
          ),
        ],
      ),
    );
  }
}

class _PromoCodeTile extends StatefulWidget {
  const _PromoCodeTile({required this.cart});

  final CartProvider cart;

  @override
  State<_PromoCodeTile> createState() => _PromoCodeTileState();
}

class _PromoCodeTileState extends State<_PromoCodeTile> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _apply() {
    final result = widget.cart.applyPromo(_controller.text);
    if (result.isSuccess) {
      _controller.clear();
      FocusScope.of(context).unfocus();
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart = widget.cart;
    final promo = cart.promo;
    final textTheme = Theme.of(context).textTheme;

    if (promo != null) {
      return AppCard(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        color: AppColors.success.withValues(alpha: 0.08),
        child: Row(
          children: [
            const Icon(Icons.verified_outlined, color: AppColors.success),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(promo.code, style: textTheme.titleSmall),
                  Text(promo.description, style: textTheme.bodySmall),
                ],
              ),
            ),
            IconButton(
              tooltip: 'Remove promo code',
              icon: const Icon(Icons.close_rounded),
              onPressed: cart.removePromo,
            ),
          ],
        ),
      );
    }

    return AppCard(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: TextField(
                  controller: _controller,
                  textCapitalization: TextCapitalization.characters,
                  onSubmitted: (_) => _apply(),
                  decoration: InputDecoration(
                    hintText: 'Promo code',
                    errorText: cart.promoError,
                    errorMaxLines: 2,
                    prefixIcon: const Icon(Icons.sell_outlined),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              SizedBox(
                width: 96,
                height: 52,
                child: OutlinedButton(
                  onPressed: _apply,
                  child: const Text('Apply'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text('Try DUKA10, WELCOME5 or FREESHIP', style: textTheme.bodySmall),
        ],
      ),
    );
  }
}

class _CartTile extends StatelessWidget {
  const _CartTile({required this.cart, required this.item});

  final CartProvider cart;
  final CartItem item;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final variant = item.variantLabel;
    return AppCard(
      padding: const EdgeInsets.all(12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.all(Radius.circular(12)),
            child: SizedBox(
              width: 76,
              height: 76,
              child: ProductImage(imageAsset: item.product.imageAsset),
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
                      child: Text(
                        item.product.name,
                        style: textTheme.titleSmall,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    IconButton(
                      tooltip: 'Remove',
                      visualDensity: VisualDensity.compact,
                      icon: const Icon(Icons.delete_outline_rounded),
                      color: scheme.onSurfaceVariant,
                      onPressed: () => cart.remove(item.key),
                    ),
                  ],
                ),
                if (variant != null) Text(variant, style: textTheme.bodySmall),
                const SizedBox(height: 6),
                Row(
                  children: [
                    PriceText(price: item.lineTotal),
                    const Spacer(),
                    QuantitySelector(
                      quantity: item.quantity,
                      max: item.product.stock.clamp(1, 99).toInt(),
                      onChanged: (value) => cart.setQuantity(item.key, value),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CheckoutBar extends StatelessWidget {
  const _CheckoutBar({required this.cart});

  final CartProvider cart;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      decoration: BoxDecoration(
        color: scheme.surface,
        border: Border(top: BorderSide(color: scheme.outlineVariant)),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Total', style: textTheme.bodySmall),
                Text(
                  Formatters.price(cart.payableSubtotal),
                  style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
                ),
              ],
            ),
            const SizedBox(width: 16),
            Expanded(
              child: AppButton(
                label: 'Checkout',
                icon: Icons.arrow_forward_rounded,
                onPressed: () => AppNavigator.open(context, const CheckoutScreen()),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
