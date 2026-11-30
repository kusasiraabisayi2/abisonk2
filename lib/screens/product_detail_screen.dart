import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_navigator.dart';
import '../core/formatters.dart';
import '../data/catalog_repository.dart';
import '../models/product.dart';
import '../providers/cart_provider.dart';
import '../providers/main_shell_provider.dart';
import '../widgets/app_button.dart';
import '../widgets/app_containers.dart';
import '../widgets/app_feedback.dart';
import '../widgets/order_widgets.dart';
import '../widgets/product_card.dart';
import '../widgets/product_image.dart';
import '../widgets/product_tag_chip.dart';
import '../widgets/rating_price.dart';
import 'checkout_screen.dart';

class ProductDetailScreen extends StatefulWidget {
  const ProductDetailScreen({super.key, required this.productId});

  final String productId;

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  int _quantity = 1;
  int? _colorIndex;
  String? _size;
  bool _descriptionExpanded = false;
  bool _showAllReviews = false;

  @override
  void initState() {
    super.initState();
    final product = CatalogRepository.productById(widget.productId);
    if (product != null && product.colors.isNotEmpty) {
      _colorIndex = 0;
    }
  }

  ProductColor? _selectedColor(Product product) {
    final index = _colorIndex;
    if (index == null || index >= product.colors.length) {
      return null;
    }
    return product.colors[index];
  }

  /// Returns true when the chosen variant is complete.
  bool _validateVariant(Product product) {
    if (product.sizes.isNotEmpty && _size == null) {
      AppFeedback.snackbar(context, 'Please select a size first');
      return false;
    }
    return true;
  }

  void _addToCart(Product product, {required bool buyNow}) {
    if (!_validateVariant(product)) {
      return;
    }
    final cart = context.read<CartProvider>();
    cart.add(
      product,
      color: _selectedColor(product),
      size: _size,
      quantity: _quantity,
    );
    final shell = context.read<MainShellProvider>();
    if (buyNow) {
      AppNavigator.popToRoot(context);
      shell.setIndex(MainShellProvider.cartIndex);
      AppNavigator.open(context, const CheckoutScreen());
      return;
    }
    AppFeedback.snackbar(
      context,
      '${product.name} added to cart',
      actionLabel: 'View cart',
      onAction: () {
        AppNavigator.popToRoot(context);
        shell.setIndex(MainShellProvider.cartIndex);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final product = CatalogRepository.productById(widget.productId);
    if (product == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Product')),
        body: EmptyState(
          icon: Icons.inventory_2_outlined,
          title: 'Product not found',
          message: 'This product is no longer available.',
          actionLabel: 'Back to shopping',
          onAction: () => AppNavigator.pop(context),
        ),
      );
    }

    final reviews = CatalogRepository.reviewsFor(product);
    final visibleReviews = _showAllReviews ? reviews : reviews.take(3).toList();
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 360,
            pinned: true,
            backgroundColor: scheme.surface,
            surfaceTintColor: Colors.transparent,
            foregroundColor: scheme.onSurface,
            title: Text(
              product.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: textTheme.titleMedium,
            ),
            leading: Padding(
              padding: const EdgeInsets.all(8),
              child: CircleIconButton(
                icon: Icons.arrow_back_rounded,
                tooltip: 'Back',
                onPressed: () => AppNavigator.pop(context),
              ),
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: FavoriteButton(productId: product.id, size: 20),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  ProductImage(imageAsset: product.imageAsset),
                  if (product.tag != ProductTag.none)
                    Positioned(
                      left: 16,
                      bottom: 24,
                      child: ProductTagChip(
                        tag: product.tag,
                        discountPercent: product.discountPercent,
                        solid: true,
                      ),
                    ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(product.name, style: textTheme.headlineSmall),
                      ),
                      const SizedBox(width: 12),
                      RatingStars(rating: product.rating),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
                  child: Text(
                    '${Formatters.compact(product.reviewCount)} reviews · '
                    '${Formatters.compact(product.soldCount)} sold · '
                    '${product.categoryName}',
                    style: textTheme.bodySmall,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                  child: Row(
                    children: [
                      PriceText(
                        price: product.price,
                        oldPrice: product.oldPrice,
                        style: textTheme.headlineMedium,
                      ),
                      if (product.hasDiscount) ...[
                        const SizedBox(width: 10),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: scheme.error.withValues(alpha: 0.12),
                            borderRadius: const BorderRadius.all(Radius.circular(6)),
                          ),
                          child: Text(
                            'Save ${product.discountPercent}%',
                            style: textTheme.labelMedium?.copyWith(
                              color: scheme.error,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        product.description,
                        style: textTheme.bodyMedium?.copyWith(height: 1.55),
                        maxLines: _descriptionExpanded ? null : 3,
                        overflow: _descriptionExpanded
                            ? TextOverflow.visible
                            : TextOverflow.ellipsis,
                      ),
                      TextButton(
                        onPressed: () => setState(
                          () => _descriptionExpanded = !_descriptionExpanded,
                        ),
                        style: TextButton.styleFrom(
                          padding: EdgeInsets.zero,
                          minimumSize: const Size(0, 36),
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: Text(
                          _descriptionExpanded ? 'Show less' : 'Read more',
                        ),
                      ),
                    ],
                  ),
                ),
                if (product.colors.isNotEmpty)
                  _VariantSection(
                    label: 'Colour',
                    value: _selectedColor(product)?.name,
                    child: Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        for (var index = 0; index < product.colors.length; index++)
                          ColorOption(
                            color: product.colors[index].color,
                            label: product.colors[index].name,
                            selected: _colorIndex == index,
                            onTap: () => setState(() => _colorIndex = index),
                          ),
                      ],
                    ),
                  ),
                if (product.sizes.isNotEmpty)
                  _VariantSection(
                    label: 'Size',
                    value: _size,
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final size in product.sizes)
                          SizeOption(
                            label: size,
                            selected: _size == size,
                            onTap: () => setState(() => _size = size),
                          ),
                      ],
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                  child: Row(
                    children: [
                      Text('Quantity', style: textTheme.titleMedium),
                      const Spacer(),
                      if (product.stock <= 5)
                        Padding(
                          padding: const EdgeInsets.only(right: 12),
                          child: Text(
                            'Only ${product.stock} left',
                            style: textTheme.bodySmall?.copyWith(
                              color: scheme.error,
                            ),
                          ),
                        ),
                      QuantitySelector(
                        quantity: _quantity,
                        max: product.stock.clamp(1, 99).toInt(),
                        onChanged: (value) => setState(() => _quantity = value),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                  child: AppCard(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      children: [
                        InfoTile(
                          icon: Icons.local_shipping_outlined,
                          title: 'Free delivery over UGX 100,000',
                          subtitle: 'Standard delivery in 2–3 business days · '
                              'express same day in Kampala',
                        ),
                        const SizedBox(height: 12),
                        InfoTile(
                          icon: Icons.verified_user_outlined,
                          title: 'Secure payments',
                          subtitle: 'MTN MoMo, Airtel Money, cards & cash on delivery',
                        ),
                        const SizedBox(height: 12),
                        InfoTile(
                          icon: Icons.assignment_return_outlined,
                          title: '7-day easy returns',
                          subtitle: 'Changed your mind? Return it within 7 days.',
                        ),
                      ],
                    ),
                  ),
                ),
                SectionHeader(
                  title: 'Reviews (${Formatters.compact(product.reviewCount)})',
                  actionLabel: _showAllReviews ? 'Show less' : 'See all',
                  onAction: () =>
                      setState(() => _showAllReviews = !_showAllReviews),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: AppCard(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                    child: Column(
                      children: [
                        for (final review in visibleReviews) ReviewTile(review: review),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          decoration: BoxDecoration(
            color: scheme.surface,
            border: Border(top: BorderSide(color: scheme.outlineVariant)),
          ),
          child: Row(
            children: [
              Expanded(
                child: AppButton(
                  label: 'Add to cart',
                  icon: Icons.shopping_bag_outlined,
                  variant: AppButtonVariant.outline,
                  onPressed: () => _addToCart(product, buyNow: false),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: AppButton(
                  label: 'Buy now',
                  icon: Icons.bolt_rounded,
                  onPressed: () => _addToCart(product, buyNow: true),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _VariantSection extends StatelessWidget {
  const _VariantSection({required this.label, required this.child, this.value});

  final String label;
  final String? value;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final value = this.value;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text.rich(
            TextSpan(
              children: [
                TextSpan(text: label, style: textTheme.titleMedium),
                if (value != null)
                  TextSpan(
                    text: '  ·  $value',
                    style: textTheme.bodySmall,
                  ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }
}
