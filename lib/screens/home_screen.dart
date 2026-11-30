import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/catalog_filter.dart';
import '../core/formatters.dart';
import '../data/catalog_repository.dart';
import '../models/product.dart';
import '../models/promo_banner.dart';
import '../providers/catalog_provider.dart';
import '../providers/main_shell_provider.dart';
import '../providers/profile_provider.dart';
import '../widgets/app_button.dart';
import '../widgets/app_containers.dart';
import '../widgets/app_feedback.dart';
import '../widgets/banner_carousel.dart';
import '../widgets/category_tile.dart';
import '../widgets/product_card.dart';
import '../widgets/search_field.dart';
import '../widgets/shimmer_box.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final catalog = context.watch<CatalogProvider>();
    final profile = context.watch<ProfileProvider>();
    final shell = context.read<MainShellProvider>();
    final columns = MediaQuery.sizeOf(context).width >= 900 ? 4 : 2;
    final popular = catalog.popularProducts(limit: columns == 4 ? 8 : 6);

    return SafeArea(
      bottom: false,
      child: Column(
        children: [
          _HomeHeader(
            name: profile.name,
            onNotifications: () => _showNotifications(context),
            onFavorites: () =>
                shell.setIndex(MainShellProvider.favoritesIndex),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: SearchTapField(onTap: shell.openSearch),
          ),
          Expanded(
            child: catalog.isLoading
                ? const _HomeSkeleton()
                : RefreshIndicator(
                    onRefresh: catalog.load,
                    child: CustomScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      slivers: [
                        SliverPadding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          sliver: SliverToBoxAdapter(
                            child: BannerCarousel(
                              banners: CatalogRepository.banners,
                              onTap: (banner) => _openBanner(context, banner),
                            ),
                          ),
                        ),
                        const SliverToBoxAdapter(
                          child: SectionHeader(
                            title: 'Shop by category',
                            padding: EdgeInsets.fromLTRB(16, 20, 16, 12),
                          ),
                        ),
                        SliverToBoxAdapter(
                          child: SizedBox(
                            height: 116,
                            child: ListView.separated(
                              scrollDirection: Axis.horizontal,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                              ),
                              itemCount: catalog.categories.length,
                              separatorBuilder: (context, index) =>
                                  const SizedBox(width: 14),
                              itemBuilder: (context, index) {
                                final category = catalog.categories[index];
                                return CategoryTile(
                                  category: category,
                                  onTap: () =>
                                      shell.openCategory(category.id),
                                );
                              },
                            ),
                          ),
                        ),
                        SliverToBoxAdapter(
                          child: _FlashSaleSection(
                            products: catalog.flashSaleProducts,
                            endsAt: catalog.flashSaleEndsAt,
                          ),
                        ),
                        SliverToBoxAdapter(
                          child: SectionHeader(
                            title: 'Popular right now',
                            actionLabel: 'See all',
                            onAction: () {
                              catalog.resetFilters();
                              shell.setIndex(MainShellProvider.exploreIndex);
                            },
                          ),
                        ),
                        SliverPadding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          sliver: SliverGrid(
                            delegate: SliverChildBuilderDelegate(
                              (context, index) =>
                                  ProductCard(product: popular[index]),
                              childCount: popular.length,
                            ),
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: columns,
                                  mainAxisSpacing: 12,
                                  crossAxisSpacing: 12,
                                  childAspectRatio: 0.72,
                                ),
                          ),
                        ),
                        SliverToBoxAdapter(
                          child: SectionHeader(
                            title: 'New arrivals',
                            actionLabel: 'See all',
                            onAction: () {
                              catalog.resetFilters();
                              catalog.setSort(SortOption.newest);
                              shell.setIndex(MainShellProvider.exploreIndex);
                            },
                          ),
                        ),
                        SliverToBoxAdapter(
                          child: SizedBox(
                            height: 250,
                            child: ListView.separated(
                              scrollDirection: Axis.horizontal,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                              ),
                              itemCount: catalog.newArrivals.length,
                              separatorBuilder: (context, index) =>
                                  const SizedBox(width: 12),
                              itemBuilder: (context, index) => SizedBox(
                                width: 160,
                                child: ProductCard(
                                  product: catalog.newArrivals[index],
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SliverToBoxAdapter(child: SizedBox(height: 24)),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  void _openBanner(BuildContext context, PromoBanner banner) {
    final shell = context.read<MainShellProvider>();
    final categoryId = banner.categoryId;
    if (categoryId != null) {
      shell.openCategory(categoryId);
    } else {
      context.read<CatalogProvider>().resetFilters();
      shell.setIndex(MainShellProvider.exploreIndex);
    }
  }

  void _showNotifications(BuildContext context) {
    unawaited(
      AppFeedback.showSheet<void>(
        context,
        (sheetContext) => const _NotificationsSheet(),
      ),
    );
  }
}

class _HomeHeader extends StatelessWidget {
  const _HomeHeader({
    required this.name,
    required this.onNotifications,
    required this.onFavorites,
  });

  final String name;
  final VoidCallback onNotifications;
  final VoidCallback onFavorites;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 8, 0),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  Formatters.greeting(DateTime.now()),
                  style: textTheme.bodySmall,
                ),
                Text(
                  name,
                  style: textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: onNotifications,
            icon: Badge(
              smallSize: 8,
              backgroundColor: scheme.error,
              child: const Icon(Icons.notifications_none_rounded),
            ),
          ),
          IconButton(
            onPressed: onFavorites,
            icon: const Icon(Icons.favorite_border_rounded),
          ),
        ],
      ),
    );
  }
}

class _FlashSaleSection extends StatelessWidget {
  const _FlashSaleSection({required this.products, required this.endsAt});

  final List<Product> products;
  final DateTime endsAt;

  @override
  Widget build(BuildContext context) {
    if (products.isEmpty) {
      return const SizedBox.shrink();
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title: 'Flash sale',
          trailing: CountdownTimer(endsAt: endsAt),
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
        ),
        SizedBox(
          height: 240,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: products.length,
            separatorBuilder: (context, index) => const SizedBox(width: 12),
            itemBuilder: (context, index) => SizedBox(
              width: 156,
              child: ProductCard(product: products[index]),
            ),
          ),
        ),
      ],
    );
  }
}

class _NotificationsSheet extends StatelessWidget {
  const _NotificationsSheet();

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Notifications', style: textTheme.headlineSmall),
          const SizedBox(height: 12),
          const AppCard(
            padding: EdgeInsets.all(12),
            child: Column(
              children: [
                InfoTile(
                  icon: Icons.bolt_rounded,
                  title: 'Flash sale ends tonight',
                  subtitle: 'Up to 20% off electronics — hurry!',
                ),
                SizedBox(height: 16),
                InfoTile(
                  icon: Icons.local_shipping_outlined,
                  title: 'Free delivery unlocked',
                  subtitle: 'Free delivery on all orders above UGX 100,000.',
                ),
                SizedBox(height: 16),
                InfoTile(
                  icon: Icons.new_releases_outlined,
                  title: 'New arrivals',
                  subtitle: 'Fresh Ankara prints & home essentials just dropped.',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HomeSkeleton extends StatelessWidget {
  const _HomeSkeleton();

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const ShimmerBox(height: 176, borderRadius: 20),
          const SizedBox(height: 28),
          Row(
            children: [
              for (var index = 0; index < 5; index++) ...[
                const Column(
                  children: [
                    ShimmerBox(width: 68, height: 68, borderRadius: 34),
                    SizedBox(height: 8),
                    ShimmerBox(width: 56, height: 10, borderRadius: 5),
                  ],
                ),
                if (index < 4) const SizedBox(width: 18),
              ],
            ],
          ),
          const SizedBox(height: 28),
          Row(
            children: [
              const ShimmerBox(width: 140, height: 18, borderRadius: 6),
              const Spacer(),
              const ShimmerBox(width: 48, height: 12, borderRadius: 6),
            ],
          ),
          const SizedBox(height: 16),
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 0.72,
            children: const [
              ShimmerBox(borderRadius: 16),
              ShimmerBox(borderRadius: 16),
              ShimmerBox(borderRadius: 16),
              ShimmerBox(borderRadius: 16),
            ],
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}
