import 'package:flutter/material.dart' hide Text;
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/widgets/tr_text.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/nav.dart';
import '../../core/utils/l10n.dart';
import '../../core/widgets/widgets.dart';
import '../../services/catalog_store.dart';
import '../../services/settings_store.dart';
import 'admin_product_detail_screen.dart';

class AdminInventoryScreen extends StatefulWidget {
  const AdminInventoryScreen({super.key});

  @override
  State<AdminInventoryScreen> createState() => _AdminInventoryScreenState();
}

class _AdminInventoryScreenState extends State<AdminInventoryScreen> {
  String _filter = 'all';
  String _q = '';

  Future<void> _setStock(BuildContext context, String id, int current) async {
    final catalog = context.read<CatalogStore>();

    final v = await showDialog<int>(
      context: context,
      builder: (_) => _StockDialog(current: current),
    );

    if (v != null) catalog.setStock(id, v);
  }

  @override
  Widget build(BuildContext context) {
    final cat = context.watch<CatalogStore>();
    final threshold = context.watch<SettingsStore>().lowStockThreshold;

    final all = cat.allProducts;
    final q = _q.toLowerCase();

    final list = all.where((p) {
      if (_filter == 'low' && !(p.stock > 0 && p.stock <= threshold)) {
        return false;
      }
      if (_filter == 'out' && p.stock != 0) return false;

      return q.isEmpty ||
          '${p.name} ${p.sku} ${p.brand}'.toLowerCase().contains(q);
    }).toList()
      ..sort((a, b) => a.stock.compareTo(b.stock));

    final units = all.fold<int>(0, (a, p) => a + p.stock);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(title: const Text('Inventory')),
      body: ResponsiveBody(
        maxWidth: 1040,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
              child: Row(
                children: [
                  _kpi('$units', 'Units in stock', AppColors.info),
                  const SizedBox(width: 10),
                  _kpi(
                    '${all.where((p) => p.stock > 0 && p.stock <= threshold).length}',
                    'Low stock',
                    AppColors.warning,
                  ),
                  const SizedBox(width: 10),
                  _kpi(
                    '${all.where((p) => p.stock == 0).length}',
                    'Out of stock',
                    AppColors.danger,
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 10),
              child: TextField(
                onChanged: (v) => setState(() => _q = v),
                decoration: InputDecoration(
                  hintText: trs('Search product or SKU'),
                  prefixIcon: const Icon(Icons.search_rounded),
                ),
              ),
            ),
            SizedBox(
              height: 56 *
                  MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 2.0),
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                children: [
                  for (final f in const [
                    ('all', 'All'),
                    ('low', 'Low stock'),
                    ('out', 'Out of stock'),
                  ])
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(
                          f.$2,
                          style: TextStyle(
                            color: _filter == f.$1 || isDark
                                ? Colors.white
                                : Colors.black,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        selected: _filter == f.$1,
                        selectedColor: AppColors.primary,
                        backgroundColor:
                        isDark ? const Color(0xFF292929) : Colors.white,
                        side: BorderSide(
                          color: _filter == f.$1
                              ? AppColors.primary
                              : isDark
                              ? Colors.white24
                              : Colors.black12,
                        ),
                        showCheckmark: false,
                        onSelected: (_) => setState(() => _filter = f.$1),
                      ),
                    ),
                ],
              ),
            ),
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 30),
                itemCount: list.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (_, i) {
                  final p = list[i];

                  final color = p.stock == 0
                      ? AppColors.danger
                      : p.stock <= threshold
                      ? AppColors.warning
                      : AppColors.success;

                  return AppCard(
                    key: ValueKey(p.id),
                    padding: const EdgeInsets.all(10),
                    onTap: () => push(
                      context,
                      AdminProductDetailScreen(productId: p.id),
                    ),
                    child: Row(
                      children: [
                        AppImage(
                          p.image,
                          width: 58,
                          height: 58,
                          radius: BorderRadius.circular(12),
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
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              Text(
                                p.sku,
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                              const SizedBox(height: 4),
                              StatusChip(
                                p.stock == 0
                                    ? 'Out of stock'
                                    : p.stock <= threshold
                                    ? 'Low stock'
                                    : 'In stock',
                                color,
                              ),
                            ],
                          ),
                        ),
                        QtyStepper(
                          compact: true,
                          qty: p.stock,
                          onChanged: (v) => cat.setStock(p.id, v),
                        ),
                        IconButton(
                          tooltip: trs('Set exact quantity'),
                          icon: const Icon(Icons.edit_outlined, size: 19),
                          onPressed: () => _setStock(context, p.id, p.stock),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _kpi(String value, String label, Color color) => Expanded(
    child: Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w900,
            ),
          ),
          Text(
            label,
            style: TextStyle(
              fontSize: 11.5,
              color: color,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    ),
  );
}

class _StockDialog extends StatefulWidget {
  final int current;

  const _StockDialog({required this.current});

  @override
  State<_StockDialog> createState() => _StockDialogState();
}

class _StockDialogState extends State<_StockDialog> {
  late final TextEditingController _controller =
  TextEditingController(text: '${widget.current}');

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _save() => Navigator.pop(context, int.tryParse(_controller.text));

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Set stock'),
      content: TextField(
        controller: _controller,
        autofocus: true,
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        onSubmitted: (_) => _save(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        TextButton(onPressed: _save, child: const Text('Save')),
      ],
    );
  }
}