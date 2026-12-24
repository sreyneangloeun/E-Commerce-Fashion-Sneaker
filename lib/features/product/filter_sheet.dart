import 'package:flutter/material.dart' hide Text;
import 'package:provider/provider.dart';

import '../../core/widgets/tr_text.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/format.dart';
import '../../core/widgets/widgets.dart';
import '../../data/mock_data.dart';
import '../../services/catalog_store.dart';

const double kMaxPrice = 2000;
const _sortSelectedBackground = Color(0xFFFFF1F1);

IconData _sortIcon(SortOption option) => switch (option) {
  SortOption.featured => Icons.auto_awesome_outlined,
  SortOption.newest => Icons.schedule_rounded,
  SortOption.priceLow => Icons.arrow_upward_rounded,
  SortOption.priceHigh => Icons.arrow_downward_rounded,
  SortOption.rating => Icons.star_outline_rounded,
  SortOption.popular => Icons.local_fire_department_outlined,
};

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
    isScrollControlled: true,
    isDismissible: true,
    enableDrag: true,
    useSafeArea: true,
    showDragHandle: false,
    backgroundColor: Theme.of(context).colorScheme.surface,
    clipBehavior: Clip.antiAlias,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => _SortSheet(current: current),
  );
}

class _SortSheet extends StatefulWidget {
  final SortOption current;

  const _SortSheet({required this.current});

  @override
  State<_SortSheet> createState() => _SortSheetState();
}

class _SortSheetState extends State<_SortSheet> {
  late SortOption _selected = widget.current;
  bool _closing = false;

  static const _unselectedIcon = Color(0xFF77777E);
  double get _rowHeight {
    final scale = MediaQuery.textScalerOf(context).scale(1);
    return scale <= 1.4 ? 56 : 20 + 26 * scale;
  }

  void _select(SortOption option) {
    if (_closing) return;
    setState(() {
      _selected = option;
      _closing = true;
    });
    Future<void>.delayed(const Duration(milliseconds: 150), () {
      if (mounted) Navigator.pop(context, option);
    });
  }

  @override
  Widget build(BuildContext context) {
    final options = SortOption.values;

    return SafeArea(
      top: false,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.9,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 10),
              Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFFD8D8DC),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Sort by',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: Theme.of(context).colorScheme.onSurface,
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: isDarkCtx(context)
                            ? AppColors.darkCard
                            : const Color(0xFFF5F5F6),
                        shape: BoxShape.circle,
                      ),
                      child: IconButton(
                        tooltip: 'Close',
                        onPressed: () => Navigator.pop(context),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints.tightFor(
                          width: 40,
                          height: 40,
                        ),
                        icon: const Icon(
                          Icons.close_rounded,
                          size: 20,
                          color: _unselectedIcon,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Divider(
                  height: 1,
                  thickness: 1,
                  color: borderColor(context),
                ),
              ),
              const SizedBox(height: 8),
              for (var index = 0; index < options.length; index++) ...[
                if (index > 0) const SizedBox(height: 4),
                _optionTile(options[index]),
              ],
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _optionTile(SortOption option) {
    final selected = _selected == option;
    final color = selected ? AppColors.primary : _unselectedIcon;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => _select(option),
          borderRadius: BorderRadius.circular(14),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            curve: Curves.easeOut,
            height: _rowHeight,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: selected
                  ? (isDarkCtx(context)
                  ? AppColors.primary.withValues(alpha: 0.18)
                  : _sortSelectedBackground)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                Icon(_sortIcon(option), size: 22, color: color),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    option.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: selected
                          ? AppColors.primary
                          : Theme.of(context).colorScheme.onSurface,
                      fontSize: 16,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    color: selected ? AppColors.primary : Colors.transparent,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: selected
                          ? AppColors.primary
                          : const Color(0xFFB7B7BD),
                      width: 2,
                    ),
                  ),
                  child: selected
                      ? const Icon(
                    Icons.check_rounded,
                    size: 15,
                    color: Colors.white,
                  )
                      : null,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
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

  Widget _buildSortOption(SortOption option) {
    final selected = sort == option;
    final selectedColor = selected ? primaryRed : secondaryTextColor;

    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => setState(() => sort = option),
          borderRadius: BorderRadius.circular(14),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            curve: Curves.easeOut,
            height: 56,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: selected
                  ? (isDarkCtx(context)
                  ? primaryRed.withValues(alpha: 0.18)
                  : _sortSelectedBackground)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                Icon(_sortIcon(option), size: 22, color: selectedColor),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    option.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: selected ? primaryRed : blackText,
                      fontSize: 16,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    color: selected ? primaryRed : Colors.transparent,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: selected ? primaryRed : lightBorder,
                      width: 2,
                    ),
                  ),
                  child: selected
                      ? const Icon(
                    Icons.check_rounded,
                    size: 15,
                    color: Colors.white,
                  )
                      : null,
                ),
              ],
            ),
          ),
        ),
      ),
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

                      Column(
                        children: [
                          for (final option in SortOption.values)
                            _buildSortOption(option),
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