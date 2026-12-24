import 'package:flutter/material.dart' hide Text;
import 'package:provider/provider.dart';

import '../../core/widgets/tr_text.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/l10n.dart';
import '../../core/utils/nav.dart';
import '../../core/widgets/widgets.dart';
import '../../services/catalog_store.dart';
import 'filter_sheet.dart';
import 'product_card.dart';
import 'search_screen.dart';

// ==========================================
// RESULTS VIEW
// ==========================================

class ResultsView extends StatelessWidget {
  final ProductFilter filter;
  final ValueChanged<ProductFilter> onChanged;
  final bool newOnly;

  const ResultsView({
    super.key,
    required this.filter,
    required this.onChanged,
    this.newOnly = false,
  });

  @override
  Widget build(BuildContext context) {
    final cat = context.watch<CatalogStore>();
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final textColor = isDark ? Colors.white : Colors.black87;
    final secondaryText = theme.colorScheme.onSurfaceVariant;
    final surface = isDark ? const Color(0xFF252B36) : Colors.white;
    final border = isDark
        ? Colors.white.withValues(alpha: 0.15)
        : Colors.black.withValues(alpha: 0.12);

    final selectedColor = AppColors.primary;
    final activeChipBackground = isDark
        ? const Color(0xFF392719)
        : const Color(0xFFFFF1E3);
    final activeChipText = isDark
        ? const Color(0xFFFFC078)
        : const Color(0xFF984B00);

    var list = cat.search(filter);

    if (newOnly) {
      list = list.where((p) => p.isNew).toList();
    }

    final brandsSel = filter.brands.toList();

    return Column(
      children: [
        // ==========================================
        // BRAND FILTER CHIPS
        // ==========================================

        SizedBox(
          height:
              56 * MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 2.0),
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            children: [
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(
                    'All brands',
                    style: TextStyle(
                      color: filter.brands.isEmpty ? Colors.white : textColor,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  selected: filter.brands.isEmpty,
                  onSelected: (_) {
                    onChanged(filter.copyWith(brands: {}));
                  },
                  backgroundColor: surface,
                  selectedColor: selectedColor,
                  showCheckmark: false,
                  side: BorderSide(
                    color: filter.brands.isEmpty ? selectedColor : border,
                    width: filter.brands.isEmpty ? 1.5 : 1,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),

              for (final brand in cat.brands)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text(
                      brand.name,
                      style: TextStyle(
                        color: filter.brands.contains(brand.name)
                            ? Colors.white
                            : textColor,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    selected: filter.brands.contains(brand.name),
                    onSelected: (selected) {
                      onChanged(
                        filter.copyWith(
                          brands: selected
                              ? {...filter.brands, brand.name}
                              : ({...filter.brands}..remove(brand.name)),
                        ),
                      );
                    },
                    backgroundColor: surface,
                    selectedColor: selectedColor,
                    showCheckmark: false,
                    side: BorderSide(
                      color: filter.brands.contains(brand.name)
                          ? selectedColor
                          : border,
                      width: filter.brands.contains(brand.name) ? 1.5 : 1,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
            ],
          ),
        ),

        // ==========================================
        // PRODUCT COUNT, SORT AND FILTER BUTTONS
        // ==========================================
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 10),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final compact = constraints.maxWidth < 300;
              final iconOnlySort = constraints.maxWidth < 260;
              final sortButtonWidth = iconOnlySort
                  ? 44.0
                  : compact
                  ? 124.0
                  : 160.0;
              return Row(
                children: [
                  Expanded(
                    child: Semantics(
                      label: '${list.length} products',
                      child: Text(
                        compact ? '${list.length}' : '${list.length} products',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: secondaryText,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ),

                  // SORT BUTTON
                  Tooltip(
                    message:
                        '${context.tr('Sort by')}: ${_sortLabel(filter.sort)}',
                    child: SizedBox(
                      width: sortButtonWidth,
                      child: OutlinedButton(
                        onPressed: () async {
                          final s = await showSortSheet(context, filter.sort);

                          if (s != null) {
                            onChanged(filter.copyWith(sort: s));
                          }
                        },
                        style: OutlinedButton.styleFrom(
                          backgroundColor: surface,
                          foregroundColor: textColor,
                          padding: EdgeInsets.symmetric(
                            horizontal: iconOnlySort
                                ? 0
                                : compact
                                ? 8
                                : 10,
                            vertical: iconOnlySort ? 0 : 4,
                          ),
                          minimumSize: const Size(0, 44),
                          side: BorderSide(color: border),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: iconOnlySort
                            ? Icon(
                                Icons.swap_vert_rounded,
                                size: 20,
                                color: selectedColor,
                              )
                            : Row(
                                children: [
                                  Container(
                                    width: 28,
                                    height: 28,
                                    decoration: BoxDecoration(
                                      color: selectedColor.withValues(
                                        alpha: isDark ? 0.2 : 0.1,
                                      ),
                                      borderRadius: BorderRadius.circular(9),
                                    ),
                                    child: Icon(
                                      Icons.swap_vert_rounded,
                                      size: 18,
                                      color: selectedColor,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Sort by',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            color: secondaryText,
                                            fontSize: 10,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                        Text(
                                          _sortLabel(filter.sort),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            color: textColor,
                                            fontSize: 12,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Icon(
                                    Icons.expand_more_rounded,
                                    size: 18,
                                    color: secondaryText,
                                  ),
                                ],
                              ),
                      ),
                    ),
                  ),

                  const SizedBox(width: 8),

                  // FILTER BUTTON
                  Badge(
                    isLabelVisible: filter.activeCount > 0,
                    label: Text(
                      '${filter.activeCount}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 10,
                      ),
                    ),
                    backgroundColor: selectedColor,
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        final f = await showFilterSheet(context, filter);

                        if (f != null) {
                          onChanged(f);
                        }
                      },
                      icon: Icon(
                        Icons.tune_rounded,
                        size: 18,
                        color: selectedColor,
                      ),
                      label: Text(
                        'Filter',
                        style: TextStyle(
                          color: textColor,
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: textColor,
                        backgroundColor: surface,
                        minimumSize: const Size(0, 44),
                        padding: EdgeInsets.symmetric(
                          horizontal: compact ? 8 : 14,
                        ),
                        side: BorderSide(color: border),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(13),
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),

        // ==========================================
        // ACTIVE FILTER CHIPS
        // ==========================================
        if (filter.activeCount > 0)
          SizedBox(
            height:
                52 * MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 2.0),
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              children: [
                for (final b in brandsSel)
                  _chip(
                    b,
                    () => onChanged(
                      filter.copyWith(brands: {...filter.brands}..remove(b)),
                    ),
                    background: activeChipBackground,
                    foreground: activeChipText,
                    border: border,
                  ),

                for (final s in filter.sizes)
                  _chip(
                    'Size $s',
                    () => onChanged(
                      filter.copyWith(sizes: {...filter.sizes}..remove(s)),
                    ),
                    background: activeChipBackground,
                    foreground: activeChipText,
                    border: border,
                  ),

                if (filter.minPrice != null || filter.maxPrice != null)
                  _chip(
                    'Price range',
                    () => onChanged(filter.copyWith(clearPrice: true)),
                    background: activeChipBackground,
                    foreground: activeChipText,
                    border: border,
                  ),

                if (filter.onSaleOnly)
                  _chip(
                    'On sale',
                    () => onChanged(filter.copyWith(onSaleOnly: false)),
                    background: activeChipBackground,
                    foreground: activeChipText,
                    border: border,
                  ),

                if (filter.inStockOnly)
                  _chip(
                    'In stock',
                    () => onChanged(filter.copyWith(inStockOnly: false)),
                    background: activeChipBackground,
                    foreground: activeChipText,
                    border: border,
                  ),

                if (filter.minRating > 0)
                  _chip(
                    '${filter.minRating}+ ★',
                    () => onChanged(filter.copyWith(minRating: 0)),
                    background: activeChipBackground,
                    foreground: activeChipText,
                    border: border,
                  ),
              ],
            ),
          ),

        // ==========================================
        // PRODUCT GRID OR EMPTY STATE
        // ==========================================
        Expanded(
          child: list.isEmpty
              ? EmptyState(
                  icon: Icons.search_off_rounded,
                  title: 'No products found',
                  message: 'Try changing or clearing your filters.',
                  action: filter.activeCount > 0 ? 'Clear filters' : null,
                  onAction: () => onChanged(
                    ProductFilter(
                      query: filter.query,
                      categoryId: filter.categoryId,
                      sort: filter.sort,
                    ),
                  ),
                )
              : ProductGrid(
                  list,
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                ),
        ),
      ],
    );
  }

  String _sortLabel(SortOption sort) {
    switch (sort) {
      case SortOption.featured:
        return 'Featured';
      case SortOption.popular:
        return 'Best selling';
      case SortOption.newest:
        return 'Newest';
      case SortOption.priceLow:
        return 'Price: Low to High';
      case SortOption.priceHigh:
        return 'Price: High to Low';
      case SortOption.rating:
        return 'Top rated';
    }
  }

  Widget _chip(
    String label,
    VoidCallback onDeleted, {
    required Color background,
    required Color foreground,
    required Color border,
  }) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: InputChip(
        label: Text(
          label,
          style: TextStyle(
            color: foreground,
            fontWeight: FontWeight.w700,
            fontSize: 12,
          ),
        ),
        onDeleted: onDeleted,
        deleteIcon: Icon(Icons.close_rounded, color: foreground, size: 17),
        backgroundColor: background,
        side: BorderSide(color: border, width: 1),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
    );
  }
}

// ==========================================
// PRODUCT LIST SCREEN
// ==========================================

class ProductListScreen extends StatefulWidget {
  final String title;
  final String? categoryId;
  final String? brand;
  final String query;
  final SortOption sort;
  final bool newOnly;
  final bool saleOnly;

  const ProductListScreen({
    super.key,
    required this.title,
    this.categoryId,
    this.brand,
    this.query = '',
    this.sort = SortOption.featured,
    this.newOnly = false,
    this.saleOnly = false,
  });

  @override
  State<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends State<ProductListScreen> {
  late ProductFilter _filter = ProductFilter(
    query: widget.query,
    categoryId: widget.categoryId,
    brands: widget.brand == null ? const {} : {widget.brand!},
    sort: widget.sort,
    onSaleOnly: widget.saleOnly,
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        actions: [
          IconButton(
            onPressed: () => push(context, const SearchScreen()),
            icon: const Icon(Icons.search_rounded),
          ),
        ],
      ),
      body: ResponsiveBody(
        maxWidth: 1200,
        child: ResultsView(
          filter: _filter,
          newOnly: widget.newOnly,
          onChanged: (f) {
            setState(() => _filter = f);
          },
        ),
      ),
    );
  }
}
