import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/catalog_filter.dart';
import '../core/formatters.dart';
import '../providers/catalog_provider.dart';
import '../providers/main_shell_provider.dart';
import '../widgets/app_button.dart';
import '../widgets/app_feedback.dart';
import '../widgets/product_card.dart';
import '../widgets/search_field.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _searchController.text = context.read<CatalogProvider>().query;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (context.read<MainShellProvider>().consumeSearchRequest()) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _focusNode.requestFocus();
        }
      });
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _openFilters(CatalogProvider catalog) {
    unawaited(
      AppFeedback.showSheet<void>(
        context,
        (sheetContext) => _FilterSheet(catalog: catalog),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final catalog = context.watch<CatalogProvider>();
    final results = catalog.filteredProducts;
    final textTheme = Theme.of(context).textTheme;
    final columns = MediaQuery.sizeOf(context).width >= 900 ? 4 : 2;
    final filtered =
        catalog.query.isNotEmpty ||
        catalog.categoryId != null ||
        catalog.activeFilterCount > 0;

    return SafeArea(
      bottom: false,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: SearchField(
              controller: _searchController,
              focusNode: _focusNode,
              onChanged: catalog.setQuery,
            ),
          ),
          SizedBox(
            height: 48,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: const Text('All'),
                    selected: catalog.categoryId == null,
                    showCheckmark: false,
                    onSelected: (_) => catalog.selectCategory(null),
                  ),
                ),
                for (final category in catalog.categories)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      avatar: Icon(
                        category.icon,
                        size: 16,
                        color: catalog.categoryId == category.id
                            ? null
                            : category.color,
                      ),
                      label: Text(category.name),
                      selected: catalog.categoryId == category.id,
                      showCheckmark: false,
                      onSelected: (_) => catalog.selectCategory(category.id),
                    ),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    filtered
                        ? '${results.length} of ${catalog.products.length} products'
                        : 'All products · ${results.length}',
                    style: textTheme.bodySmall,
                  ),
                ),
                _SortMenu(value: catalog.sort, onChanged: catalog.setSort),
                const SizedBox(width: 8),
                _FilterButton(
                  active: catalog.activeFilterCount > 0,
                  count: catalog.activeFilterCount,
                  onPressed: () => _openFilters(catalog),
                ),
              ],
            ),
          ),
          Expanded(
            child: results.isEmpty
                ? EmptyState(
                    icon: Icons.search_off_rounded,
                    title: 'No products found',
                    message: 'Try a different search term or clear your filters.',
                    actionLabel: 'Clear filters',
                    onAction: () {
                      _searchController.clear();
                      catalog.resetFilters();
                    },
                  )
                : GridView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: columns,
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: 0.72,
                    ),
                    itemCount: results.length,
                    itemBuilder: (context, index) =>
                        ProductCard(product: results[index]),
                  ),
          ),
        ],
      ),
    );
  }
}

class _SortMenu extends StatelessWidget {
  const _SortMenu({required this.value, required this.onChanged});

  final SortOption value;
  final ValueChanged<SortOption> onChanged;

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return PopupMenuButton<SortOption>(
      tooltip: 'Sort products',
      initialValue: value,
      position: PopupMenuPosition.under,
      onSelected: onChanged,
      itemBuilder: (context) => [
        for (final option in SortOption.values)
          PopupMenuItem<SortOption>(
            value: option,
            child: Row(
              children: [
                Expanded(child: Text(option.label)),
                if (option == value) Icon(Icons.check_rounded, size: 18, color: primary),
              ],
            ),
          ),
      ],
      child: _PillButton(label: value.label, icon: Icons.swap_vert_rounded),
    );
  }
}

class _FilterButton extends StatelessWidget {
  const _FilterButton({
    required this.active,
    required this.count,
    required this.onPressed,
  });

  final bool active;
  final int count;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return _PillButton(
      label: 'Filters',
      icon: Icons.tune_rounded,
      badge: count,
      highlighted: active,
      onPressed: onPressed,
    );
  }
}

class _PillButton extends StatelessWidget {
  const _PillButton({
    required this.label,
    required this.icon,
    this.badge = 0,
    this.highlighted = false,
    this.onPressed,
  });

  final String label;
  final IconData icon;
  final int badge;
  final bool highlighted;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final button = Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: highlighted ? scheme.primary : scheme.surface,
        borderRadius: const BorderRadius.all(Radius.circular(10)),
        border: Border.all(color: highlighted ? scheme.primary : scheme.outlineVariant),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: highlighted ? scheme.onPrimary : scheme.primary),
          const SizedBox(width: 4),
          Text(
            label,
            style: textTheme.labelLarge?.copyWith(
              color: highlighted ? scheme.onPrimary : scheme.onSurface,
            ),
          ),
          if (badge > 0) ...[
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
              decoration: BoxDecoration(
                color: highlighted ? scheme.onPrimary : scheme.primary,
                borderRadius: const BorderRadius.all(Radius.circular(999)),
              ),
              child: Text(
                '$badge',
                style: textTheme.labelSmall?.copyWith(
                  color: highlighted ? scheme.primary : scheme.onPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ],
      ),
    );
    if (onPressed == null) {
      return button;
    }
    return InkWell(
      onTap: onPressed,
      borderRadius: const BorderRadius.all(Radius.circular(10)),
      child: button,
    );
  }
}

class _FilterSheet extends StatefulWidget {
  const _FilterSheet({required this.catalog});

  final CatalogProvider catalog;

  @override
  State<_FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<_FilterSheet> {
  late RangeValues _range;
  late double _minRating;
  late bool _inStockOnly;

  CatalogProvider get _catalog => widget.catalog;

  @override
  void initState() {
    super.initState();
    _range = RangeValues(_catalog.minPriceFilter, _catalog.maxPriceFilter);
    _minRating = _catalog.minRating;
    _inStockOnly = _catalog.inStockOnly;
  }

  void _reset() {
    setState(() {
      _range = RangeValues(_catalog.minPrice, _catalog.maxPrice);
      _minRating = 0;
      _inStockOnly = false;
    });
  }

  void _apply() {
    _catalog.setPriceRange(_range.start, _range.end);
    _catalog.setMinRating(_minRating);
    _catalog.setInStockOnly(_inStockOnly);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final count = _catalog.countFor(
      minPrice: _range.start,
      maxPrice: _range.end,
      minRating: _minRating,
      inStockOnly: _inStockOnly,
    );
    final maxPrice = math.max(_catalog.maxPrice, _catalog.minPrice + 1);

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Filters', style: textTheme.headlineSmall),
            const SizedBox(height: 20),
            Text('Price range', style: textTheme.titleMedium),
            const SizedBox(height: 4),
            Row(
              children: [
                Expanded(
                  child: Text(
                    Formatters.price(_range.start),
                    style: textTheme.bodySmall,
                  ),
                ),
                Text(Formatters.price(_range.end), style: textTheme.bodySmall),
              ],
            ),
            RangeSlider(
              values: _range,
              min: _catalog.minPrice,
              max: maxPrice,
              divisions: 40,
              labels: RangeLabels(
                Formatters.price(_range.start),
                Formatters.price(_range.end),
              ),
              onChanged: (values) => setState(() => _range = values),
            ),
            const SizedBox(height: 12),
            Text('Minimum rating', style: textTheme.titleMedium),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                for (final option in const [0.0, 4.0, 4.5])
                  ChoiceChip(
                    label: Text(
                      option == 0 ? 'Any rating' : '${option.toStringAsFixed(1)} & up',
                    ),
                    selected: _minRating == option,
                    showCheckmark: false,
                    avatar: option == 0
                        ? null
                        : const Icon(Icons.star_rounded, size: 14),
                    onSelected: (_) => setState(() => _minRating = option),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('In stock only'),
              value: _inStockOnly,
              onChanged: (value) => setState(() => _inStockOnly = value),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _reset,
                    child: const Text('Reset'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: _apply,
                    child: Text('Show $count ${count == 1 ? 'result' : 'results'}'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
