import 'package:flutter/material.dart' hide Text;
import 'package:provider/provider.dart';

import '../../core/widgets/tr_text.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/format.dart';
import '../../core/utils/nav.dart';
import '../../core/widgets/widgets.dart';
import '../../models/product.dart';
import '../../services/catalog_store.dart';
import 'admin_product_detail_screen.dart';
import 'admin_product_form_screen.dart';
import '../../core/utils/l10n.dart';

class AdminProductsScreen extends StatefulWidget {
  const AdminProductsScreen({super.key});

  @override
  State<AdminProductsScreen> createState() => _AdminProductsScreenState();
}

class _AdminProductsScreenState extends State<AdminProductsScreen> {
  String _q = '';
  String? _cat;
  String _status = 'all';

  static const Color _selectedRed = Color(0xFFB91C1C);
  static const Color _selectedBorder = Color(0xFF991B1B);

  Widget _buildFilterChip({
    required BuildContext context,
    required String label,
    required bool selected,
    required ValueChanged<bool> onSelected,
    bool isCategory = false,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final backgroundColor = selected
        ? _selectedRed
        : isDark
        ? const Color(0xFF292929)
        : Colors.white;

    final textColor = selected
        ? Colors.white
        : isDark
        ? Colors.white
        : Colors.black;

    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: isCategory
          ? FilterChip(
              label: Text(
                label,
                style: TextStyle(
                  color: textColor,
                  fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                ),
              ),
              selected: selected,
              onSelected: onSelected,
              backgroundColor: backgroundColor,
              selectedColor: _selectedRed,
              checkmarkColor: Colors.white,
              side: BorderSide(
                color: selected
                    ? _selectedBorder
                    : isDark
                    ? const Color(0xFF64748B)
                    : const Color(0xFF64748B),
                width: selected ? 1.4 : 1,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              showCheckmark: false,
            )
          : ChoiceChip(
              label: Text(
                label,
                style: TextStyle(
                  color: textColor,
                  fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                ),
              ),
              selected: selected,
              onSelected: onSelected,
              backgroundColor: backgroundColor,
              selectedColor: _selectedRed,
              side: BorderSide(
                color: selected
                    ? _selectedBorder
                    : isDark
                    ? const Color(0xFF64748B)
                    : const Color(0xFF64748B),
                width: selected ? 1.4 : 1,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              showCheckmark: false,
            ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cat = context.watch<CatalogStore>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final q = _q.toLowerCase();

    final list = cat.allProducts.where((p) {
      if (_cat != null && p.categoryId != _cat) return false;
      if (_status == 'active' && !p.active) return false;
      if (_status == 'inactive' && p.active) return false;
      if (_status == 'low' && p.stock > 10) return false;

      if (q.isEmpty) return true;

      return '${p.name} ${p.brand} ${p.sku}'.toLowerCase().contains(q);
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text('Products (${cat.allProducts.length})'),
        centerTitle: false,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => push(context, const AdminProductFormScreen()),
        backgroundColor: AppColors.orange,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add product'),
      ),
      body: ResponsiveBody(
        maxWidth: 1040,
        child: Column(
          children: [
            // SEARCH FIELD
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 10),
              child: TextField(
                onChanged: (v) => setState(() => _q = v),
                style: TextStyle(
                  color: isDark ? Colors.white : Colors.black,
                  fontWeight: FontWeight.w500,
                ),
                cursorColor: AppColors.primary,
                decoration: InputDecoration(
                  hintText: trs('Search name, brand or SKU'),
                  hintStyle: TextStyle(
                    color: isDark ? Colors.white60 : Colors.black54,
                  ),
                  prefixIcon: Icon(
                    Icons.search_rounded,
                    color: isDark ? Colors.white70 : Colors.black87,
                  ),
                  filled: true,
                  fillColor: isDark ? const Color(0xFF292929) : Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(
                      color: isDark
                          ? const Color(0xFF64748B)
                          : const Color(0xFFCBD5E1),
                    ),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(
                      color: isDark
                          ? const Color(0xFF64748B)
                          : const Color(0xFFCBD5E1),
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(
                      color: AppColors.primary,
                      width: 1.6,
                    ),
                  ),
                ),
              ),
            ),

            // FILTER CHIPS
            SizedBox(
              height:
                  56 *
                  MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 2.0),
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                children: [
                  for (final s in const [
                    ('all', 'All'),
                    ('active', 'Active'),
                    ('inactive', 'Inactive'),
                    ('low', 'Low stock'),
                  ])
                    _buildFilterChip(
                      context: context,
                      label: s.$2,
                      selected: _status == s.$1,
                      onSelected: (_) {
                        setState(() => _status = s.$1);
                      },
                    ),

                  const SizedBox(width: 8),

                  for (final c in cat.allCategories)
                    _buildFilterChip(
                      context: context,
                      label: c.name,
                      selected: _cat == c.id,
                      isCategory: true,
                      onSelected: (v) {
                        setState(() => _cat = v ? c.id : null);
                      },
                    ),
                ],
              ),
            ),

            // PRODUCT LIST
            Expanded(
              child: list.isEmpty
                  ? const EmptyState(
                      icon: Icons.inventory_2_outlined,
                      title: 'No products',
                      message: 'Nothing matches your filters.',
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 100),
                      itemCount: list.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (_, i) => _ProductRow(list[i]),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

// ==========================================
// PRODUCT ROW
// ==========================================

class _ProductRow extends StatelessWidget {
  final Product p;

  const _ProductRow(this.p);

  @override
  Widget build(BuildContext context) {
    final cat = context.read<CatalogStore>();

    return AppCard(
      padding: const EdgeInsets.all(10),
      onTap: () => push(context, AdminProductDetailScreen(productId: p.id)),
      child: Row(
        children: [
          Opacity(
            opacity: p.active ? 1 : 0.45,
            child: AppImage(
              p.image,
              width: 68,
              height: 68,
              radius: BorderRadius.circular(12),
            ),
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  p.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),

                Text(
                  '${p.brand} · ${cat.categoryName(p.categoryId)}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),

                const SizedBox(height: 6),

                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      money(p.price),
                      style: const TextStyle(fontWeight: FontWeight.w900),
                    ),

                    StatusChip(
                      p.stock == 0 ? 'Out of stock' : 'Stock ${p.stock}',
                      p.stock == 0
                          ? AppColors.danger
                          : p.lowStock
                          ? AppColors.warning
                          : AppColors.success,
                    ),

                    if (p.featured)
                      const StatusChip('Featured', AppColors.orange),

                    if (!p.active)
                      const StatusChip('Inactive', AppColors.gray600),
                  ],
                ),
              ],
            ),
          ),

          PopupMenuButton<String>(
            onSelected: (v) async {
              switch (v) {
                case 'edit':
                  push(context, AdminProductFormScreen(existing: p));
                  break;

                case 'toggle':
                  cat.toggleActive(p.id);

                  snack(
                    context,
                    p.active ? '${p.name} deactivated' : '${p.name} activated',
                  );
                  break;

                case 'delete':
                  if (await confirm(
                    context,
                    'Delete product?',
                    '"${p.name}" will be removed from the store for customers too.',
                    action: 'Delete',
                    danger: true,
                  )) {
                    cat.deleteProduct(p.id);

                    if (context.mounted) {
                      snack(context, 'Product deleted');
                    }
                  }
                  break;
              }
            },
            itemBuilder: (_) => [
              const PopupMenuItem(value: 'edit', child: Text('Edit')),
              PopupMenuItem(
                value: 'toggle',
                child: Text(p.active ? 'Deactivate' : 'Activate'),
              ),
              PopupMenuItem(
                value: 'delete',
                child: Text(
                  'Delete',
                  style: TextStyle(
                    color: AppColors.foreground(
                      AppColors.danger,
                      Theme.of(context).brightness,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
