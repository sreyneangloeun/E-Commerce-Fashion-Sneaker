import 'package:flutter/material.dart' hide Text;
import 'package:provider/provider.dart';

import '../../core/widgets/tr_text.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/format.dart';
import '../../core/widgets/widgets.dart';
import '../../data/mock_data.dart';
import '../../services/catalog_store.dart';

const double kMaxPrice = 2000;

// ==========================================
// SHOW FILTER BOTTOM SHEET
// ==========================================

Future<ProductFilter?> showFilterSheet(
  BuildContext context,
  ProductFilter current,
) {
  return showModalBottomSheet<ProductFilter>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    backgroundColor: Theme.of(context).colorScheme.surface,
    clipBehavior: Clip.antiAlias,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (_) => _FilterSheet(initial: current),
  );
}

// ==========================================
// SHOW SORT BOTTOM SHEET
// ==========================================

Future<SortOption?> showSortSheet(BuildContext context, SortOption current) {
  return showModalBottomSheet<SortOption>(
    context: context,
    backgroundColor: Theme.of(context).colorScheme.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (ctx) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Sort by',
                style: Theme.of(ctx).textTheme.titleLarge
                    ?.copyWith(fontSize: 19, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 12),
              for (final option in SortOption.values)
                ListTile(
                  selected: option == current,
                  selectedTileColor: AppColors.primary,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 8),
                  title: Text(
                    option.label,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: option == current
                          ? FontWeight.w800
                          : FontWeight.w500,
                      color: option == current
                          ? Colors.white
                          : Theme.of(ctx).colorScheme.onSurface,
                    ),
                  ),
                  trailing: option == current
                      ? const Icon(
                          Icons.check_circle_rounded,
                          color: Colors.white,
                        )
                      : null,
                  onTap: () {
                    Navigator.pop(ctx, option);
                  },
                ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    ),
  );
}

// ==========================================
// FILTER SHEET WIDGET
// ==========================================

class _FilterSheet extends StatefulWidget {
  final ProductFilter initial;

  const _FilterSheet({required this.initial});

  @override
  State<_FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<_FilterSheet> {
  // ==========================================
  // COLORS
  // ==========================================

  Color get primaryRed => AppColors.primary;
  Color get darkRed => AppColors.primaryHover;
  Color get lightBackground => Theme.of(context).scaffoldBackgroundColor;
  Color get whiteSurface => cardColor(context);
  Color get blackText => Theme.of(context).colorScheme.onSurface;
  Color get secondaryTextColor =>
      Theme.of(context).colorScheme.onSurfaceVariant;
  Color get lightBorder => borderColor(context);
  Color get inactiveTrack => lightBorder;
  Color get selectedChipBackground => AppColors.primary;
  Color get unselectedChipBackground =>
      isDarkCtx(context) ? AppColors.darkCard : AppColors.gray100;

  // ==========================================
  // FILTER STATES
  // ==========================================

  late Set<String> brands = {...widget.initial.brands};

  late Set<String> sizes = {...widget.initial.sizes};

  late final double priceLimit = [
    kMaxPrice,
    widget.initial.minPrice ?? 0,
    widget.initial.maxPrice ?? 0,
  ].reduce((a, b) => a > b ? a : b);

  late RangeValues range = RangeValues(
    (widget.initial.minPrice ?? 0).clamp(0, priceLimit).toDouble(),
    (widget.initial.maxPrice ?? priceLimit)
        .clamp(
          (widget.initial.minPrice ?? 0).clamp(0, priceLimit).toDouble(),
          priceLimit,
        )
        .toDouble(),
  );

  late SortOption sort = widget.initial.sort;

  late bool onSale = widget.initial.onSaleOnly;

  late bool inStock = widget.initial.inStockOnly;

  late double minRating = widget.initial.minRating;

  // ==========================================
  // CURRENT FILTER SELECTION
  // ==========================================

  ProductFilter get _selection => ProductFilter(
    query: widget.initial.query,
    categoryId: widget.initial.categoryId,
    sort: sort,
    brands: brands,
    sizes: sizes,
    minPrice: range.start <= 0 ? null : range.start,
    maxPrice: range.end >= priceLimit ? null : range.end,
    onSaleOnly: onSale,
    inStockOnly: inStock,
    minRating: minRating,
  );

  // ==========================================
  // SECTION TITLE
  // ==========================================

  Widget _title(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(0, 24, 0, 12),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w800,
          color: blackText,
        ),
      ),
    );
  }

  // ==========================================
  // FILTER CHIP
  // Brand and Size
  // ==========================================

  Widget _buildFilterChip({
    required String label,
    required bool selected,
    required ValueChanged<bool> onSelected,
  }) {
    return FilterChip(
      label: Text(
        label,
        style: TextStyle(
          color: selected ? Colors.white : blackText,
          fontSize: 14,
          fontWeight: FontWeight.w700,
        ),
      ),

      selected: selected,
      onSelected: onSelected,

      // Background color for each state.
      backgroundColor: unselectedChipBackground,
      selectedColor: selectedChipBackground,

      // Explicitly control the actual rendered chip background.
      color: WidgetStateProperty.resolveWith<Color?>((states) {
        if (states.contains(WidgetState.selected)) {
          return selectedChipBackground;
        }

        return unselectedChipBackground;
      }),

      checkmarkColor: Colors.white,
      showCheckmark: false,

      side: BorderSide(
        color: selected ? darkRed : lightBorder,
        width: selected ? 1.5 : 1,
      ),

      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),

      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),

      materialTapTargetSize: MaterialTapTargetSize.padded,
    );
  }

  // ==========================================
  // CHOICE CHIP
  // Rating and Sort
  // ==========================================

  Widget _buildChoiceChip({
    required String label,
    required bool selected,
    required ValueChanged<bool> onSelected,
  }) {
    return ChoiceChip(
      label: Text(
        label,
        style: TextStyle(
          color: selected ? Colors.white : blackText,
          fontSize: 14,
          fontWeight: FontWeight.w700,
        ),
      ),

      selected: selected,
      onSelected: onSelected,

      // Background color for each state.
      backgroundColor: unselectedChipBackground,
      selectedColor: selectedChipBackground,

      // Explicitly control the actual rendered chip background.
      color: WidgetStateProperty.resolveWith<Color?>((states) {
        if (states.contains(WidgetState.selected)) {
          return selectedChipBackground;
        }

        return unselectedChipBackground;
      }),

      showCheckmark: false,

      side: BorderSide(
        color: selected ? darkRed : lightBorder,
        width: selected ? 1.5 : 1,
      ),

      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),

      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),

      materialTapTargetSize: MaterialTapTargetSize.padded,
    );
  }

  // ==========================================
  // RESET FILTERS
  // ==========================================

  void _resetFilters() {
    setState(() {
      brands = {};
      sizes = {};

      range = RangeValues(0, priceLimit);

      sort = SortOption.featured;

      onSale = false;
      inStock = false;

      minRating = 0;
    });
  }

  // ==========================================
  // BUILD UI
  // ==========================================

  @override
  Widget build(BuildContext context) {
    final cat = context.watch<CatalogStore>();

    // Available product sizes
    final allSizes = <String>{
      ...MockData.shoeSizes,
      ...MockData.apparelSizes,
      ...cat.products.expand((p) => p.sizes),
      ...sizes,
    }.toList();

    allSizes.sort();

    // Matching product count
    final matches = cat.search(_selection).length;

    final parentTheme = Theme.of(context);
    return Theme(
      data: parentTheme.copyWith(
        brightness: parentTheme.brightness,
        scaffoldBackgroundColor: lightBackground,
        canvasColor: whiteSurface,
        textTheme: parentTheme.textTheme.apply(
          bodyColor: blackText,
          displayColor: blackText,
        ),
        colorScheme: parentTheme.colorScheme.copyWith(
          primary: primaryRed,
          onPrimary: Colors.white,
          surface: whiteSurface,
          onSurface: blackText,
          onSurfaceVariant: secondaryTextColor,
        ),
        dividerColor: lightBorder,
        switchTheme: SwitchThemeData(
          thumbColor: WidgetStateProperty.resolveWith((states) {
            return Colors.white;
          }),
          trackColor: WidgetStateProperty.resolveWith((states) {
            return states.contains(WidgetState.selected)
                ? primaryRed
                : inactiveTrack;
          }),
        ),
        sliderTheme: parentTheme.sliderTheme.copyWith(
          activeTrackColor: primaryRed,
          inactiveTrackColor: inactiveTrack,
          thumbColor: primaryRed,
          overlayColor: primaryRed.withValues(alpha: 0.12),
          valueIndicatorColor: darkRed,
        ),
      ),
      child: DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.85,
        minChildSize: 0.55,
        maxChildSize: 0.95,
        builder: (context, scrollController) {
          return Container(
            color: lightBackground,
            child: Column(
              children: [
                // ==================================
                // HEADER
                // ==================================

                Container(
                  color: whiteSurface,
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Filters',
                          style: TextStyle(
                            fontSize: 23,
                            fontWeight: FontWeight.w800,
                            color: blackText,
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: _resetFilters,
                        style: TextButton.styleFrom(
                          foregroundColor: primaryRed,
                        ),
                        child: const Text(
                          'Reset',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // ==================================
                // FILTER CONTENT
                // ==================================
                Expanded(
                  child: ListView(
                    controller: scrollController,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    children: [
                      // PRODUCT COUNT

                      Padding(
                        padding: const EdgeInsets.only(top: 16),
                        child: Text(
                          '$matches products match your filters',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: secondaryTextColor,
                          ),
                        ),
                      ),

                      // BRAND FILTER
                      _title('Brand'),

                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final name in {
                            ...cat.brands.map((b) => b.name),
                            ...brands,
                          })
                            _buildFilterChip(
                              label: name,
                              selected: brands.contains(name),
                              onSelected: (value) {
                                setState(() {
                                  if (value) {
                                    brands.add(name);
                                  } else {
                                    brands.remove(name);
                                  }
                                });
                              },
                            ),
                        ],
                      ),

                      // SIZE FILTER
                      _title('Size'),

                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final size in allSizes)
                            _buildFilterChip(
                              label: size,
                              selected: sizes.contains(size),
                              onSelected: (value) {
                                setState(() {
                                  if (value) {
                                    sizes.add(size);
                                  } else {
                                    sizes.remove(size);
                                  }
                                });
                              },
                            ),
                        ],
                      ),

                      // PRICE RANGE
                      _title('Price range'),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            money(range.start),
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: blackText,
                            ),
                          ),
                          Text(
                            '${money(range.end)}${range.end >= priceLimit ? '+' : ''}',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: blackText,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 8),

                      RangeSlider(
                        values: range,
                        min: 0,
                        max: priceLimit,
                        divisions: 40,
                        labels: RangeLabels(
                          money(range.start),
                          money(range.end),
                        ),
                        activeColor: primaryRed,
                        inactiveColor: inactiveTrack,
                        onChanged: (value) {
                          setState(() {
                            range = value;
                          });
                        },
                      ),

                      // MINIMUM RATING
                      _title('Minimum rating'),

                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final rating in [0.0, 3.0, 4.0, 4.5])
                            _buildChoiceChip(
                              label: rating == 0 ? 'Any' : '$rating+ ★',
                              selected: minRating == rating,
                              onSelected: (_) {
                                setState(() {
                                  minRating = rating;
                                });
                              },
                            ),
                        ],
                      ),

                      const SizedBox(height: 16),

                      // ON SALE ONLY
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        activeThumbColor: Colors.white,
                        activeTrackColor: primaryRed,
                        inactiveThumbColor: Colors.white,
                        inactiveTrackColor: inactiveTrack,
                        title: Text(
                          'On sale only',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: blackText,
                          ),
                        ),
                        value: onSale,
                        onChanged: (value) {
                          setState(() {
                            onSale = value;
                          });
                        },
                      ),

                      // IN STOCK ONLY
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        activeThumbColor: Colors.white,
                        activeTrackColor: primaryRed,
                        inactiveThumbColor: Colors.white,
                        inactiveTrackColor: inactiveTrack,
                        title: Text(
                          'In stock only',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: blackText,
                          ),
                        ),
                        value: inStock,
                        onChanged: (value) {
                          setState(() {
                            inStock = value;
                          });
                        },
                      ),

                      // SORT BY
                      _title('Sort by'),

                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final option in SortOption.values)
                            _buildChoiceChip(
                              label: option.label,
                              selected: sort == option,
                              onSelected: (_) {
                                setState(() {
                                  sort = option;
                                });
                              },
                            ),
                        ],
                      ),

                      const SizedBox(height: 24),
                    ],
                  ),
                ),

                // ==================================
                // BOTTOM ACTION BUTTONS
                // ==================================
                Container(
                  decoration: BoxDecoration(
                    color: whiteSurface,
                    border: Border(
                      top: BorderSide(color: lightBorder, width: 1),
                    ),
                  ),
                  child: SafeArea(
                    top: false,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
                      child: Row(
                        children: [
                          // CANCEL BUTTON

                          Expanded(
                            child: OutlinedButton(
                              onPressed: () {
                                Navigator.pop(context);
                              },
                              style: OutlinedButton.styleFrom(
                                foregroundColor: blackText,
                                backgroundColor: whiteSurface,
                                side: BorderSide(
                                  color: lightBorder,
                                  width: 1.2,
                                ),
                                padding: const EdgeInsets.symmetric(
                                  vertical: 17,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                              child: Text(
                                'Cancel',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: blackText,
                                ),
                              ),
                            ),
                          ),

                          const SizedBox(width: 12),

                          // APPLY FILTER BUTTON
                          Expanded(
                            flex: 2,
                            child: PrimaryButton(
                              'Apply filters',
                              accent: true,
                              onPressed: () {
                                Navigator.pop(context, _selection);
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
