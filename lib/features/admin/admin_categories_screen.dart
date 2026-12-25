import 'package:flutter/material.dart' hide Text;

import '../../core/widgets/tr_text.dart';

import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/nav.dart';
import '../../core/widgets/widgets.dart';
import '../../data/mock_data.dart';
import '../../models/product.dart';
import '../../services/catalog_store.dart';
import '../../core/utils/l10n.dart';

class AdminCategoriesScreen extends StatelessWidget {
  const AdminCategoriesScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final cat = context.watch<CatalogStore>();
    final accent = AppColors.foreground(
      AppColors.primary,
      Theme.of(context).brightness,
    );
    final errorAccent = AppColors.foreground(
      AppColors.danger,
      Theme.of(context).brightness,
    );
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Categories & brands'),
          bottom: TabBar(
            labelColor: Theme.of(context).colorScheme.onSurface,
            indicatorColor: accent,
            tabs: [
              Tab(text: 'Categories (${cat.allCategories.length})'),
              Tab(text: 'Brands (${cat.allBrands.length})'),
            ],
          ),
        ),
        floatingActionButton: Builder(
          builder: (ctx) => FloatingActionButton.extended(
            backgroundColor: AppColors.orange,
            foregroundColor: Colors.white,
            icon: const Icon(Icons.add_rounded),
            label: const Text('Add'),
            onPressed: () => DefaultTabController.of(ctx).index == 0
                ? _categoryDialog(context, null)
                : _brandDialog(context, null),
          ),
        ),
        body: ResponsiveBody(
          maxWidth: 1040,
          child: TabBarView(
            children: [
              ListView.separated(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 100),
                itemCount: cat.allCategories.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (_, i) {
                  final c = cat.allCategories[i];
                  final n = cat.allProducts
                      .where((p) => p.categoryId == c.id)
                      .length;
                  return AppCard(
                    key: ValueKey(c.id),
                    padding: const EdgeInsets.all(10),
                    child: Row(
                      children: [
                        Opacity(
                          opacity: c.active ? 1 : 0.4,
                          child: AppImage(
                            c.image,
                            width: 56,
                            height: 56,
                            radius: BorderRadius.circular(12),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                c.name,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              Text(
                                '$n products',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        Switch(
                          value: c.active,
                          onChanged: (v) =>
                              cat.saveCategory(c.copyWith(active: v)),
                        ),
                        IconButton(
                          icon: const Icon(Icons.edit_outlined, size: 20),
                          onPressed: () => _categoryDialog(context, c),
                        ),
                        IconButton(
                          icon: Icon(
                            Icons.delete_outline,
                            size: 20,
                            color: errorAccent,
                          ),
                          onPressed: () async {
                            if (!await confirm(
                              context,
                              'Delete category?',
                              c.name,
                              action: 'Delete',
                              danger: true,
                            )) {
                              return;
                            }
                            final ok = cat.deleteCategory(c.id);
                            if (context.mounted) {
                              snack(
                                context,
                                ok
                                    ? 'Category deleted'
                                    : 'Move or delete its $n product(s) first',
                                error: !ok,
                              );
                            }
                          },
                        ),
                      ],
                    ),
                  );
                },
              ),
              ListView.separated(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 100),
                itemCount: cat.allBrands.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (_, i) {
                  final b = cat.allBrands[i];
                  final n = cat.allProducts
                      .where((p) => p.brand == b.name)
                      .length;
                  return AppCard(
                    key: ValueKey(b.id),
                    child: Row(
                      children: [
                        CircleAvatar(
                          backgroundColor: AppColors.black,
                          child: Text(
                            b.name[0],
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                b.name,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              Text(
                                '$n products',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        Switch(
                          value: b.active,
                          onChanged: (v) =>
                              cat.saveBrand(b.copyWith(active: v)),
                        ),
                        IconButton(
                          icon: const Icon(Icons.edit_outlined, size: 20),
                          onPressed: () => _brandDialog(context, b),
                        ),
                        IconButton(
                          icon: Icon(
                            Icons.delete_outline,
                            size: 20,
                            color: errorAccent,
                          ),
                          onPressed: () async {
                            if (!await confirm(
                              context,
                              'Delete brand?',
                              b.name,
                              action: 'Delete',
                              danger: true,
                            )) {
                              return;
                            }
                            final ok = cat.deleteBrand(b.id);
                            if (context.mounted) {
                              snack(
                                context,
                                ok
                                    ? 'Brand deleted'
                                    : 'Move or delete its $n product(s) first',
                                error: !ok,
                              );
                            }
                          },
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _brandDialog(BuildContext context, Brand? b) async {
    final cat = context.read<CatalogStore>();
    final c = TextEditingController(text: b?.name);
    final v = await showDialog<String>(
      context: context,
      builder: (ctx) => _ControllerOwner(
        controller: c,
        child: AlertDialog(
          title: Text(b == null ? 'New brand' : 'Rename brand'),
          content: TextField(
            controller: c,
            autofocus: true,
            decoration: InputDecoration(hintText: trs('Brand name')),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(ctx, c.text.trim()),
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
    if (v == null || v.isEmpty || !context.mounted) return;
    if (cat.allBrands.any(
          (x) => x.name.toLowerCase() == v.toLowerCase() && x.id != b?.id,
    )) {
      snack(context, 'That brand already exists', error: true);
      return;
    }
    if (b == null) {
      cat.saveBrand(
        Brand(id: 'b${DateTime.now().millisecondsSinceEpoch}', name: v),
      );
    } else {
      // Renaming keeps products in sync.
      final products =
      cat.allProducts.where((p) => p.brand == b.name).toList();
      for (final p in products) {
        cat.saveProduct(p.copyWith(brand: v));
      }
      cat.saveBrand(b.copyWith(name: v));
    }
    snack(context, 'Brand saved');
  }

  Future<void> _categoryDialog(BuildContext context, Category? existing) async {
    final cat = context.read<CatalogStore>();
    final name = TextEditingController(text: existing?.name);
    var image = existing?.image ?? MockData.photo(19, w: 500);
    var n = '';
    final res = await showDialog<bool>(
      context: context,
      builder: (ctx) => _ControllerOwner(
        controller: name,
        child: StatefulBuilder(
          builder: (ctx, setS) => AlertDialog(
            title: Text(existing == null ? 'New category' : 'Edit category'),
            content: SizedBox(
              width: 360,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    controller: name,
                    autofocus: true,
                    decoration: InputDecoration(hintText: trs('Category name')),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Cover image',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 68,
                    // SingleChildScrollView works inside AlertDialog;
                    // a ListView can fail its layout assertion there.
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          for (final i in const [
                            3, 6, 19, 15, 14, 18, 32, 34, 29, 11, 21, 24,
                          ])
                            GestureDetector(
                              onTap: () => setS(
                                    () => image = MockData.photo(i, w: 500),
                              ),
                              child: Container(
                                width: 64,
                                height: 68,
                                margin: const EdgeInsets.only(right: 8),
                                padding: const EdgeInsets.all(2),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: image == MockData.photo(i, w: 500)
                                        ? AppColors.orange
                                        : Colors.transparent,
                                    width: 2,
                                  ),
                                ),
                                child: AppImage(
                                  MockData.photo(i, w: 200),
                                  width: 60,
                                  height: 64,
                                  radius: BorderRadius.circular(9),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: () {
                  n = name.text.trim();
                  Navigator.pop(ctx, true);
                },
                child: const Text('Save'),
              ),
            ],
          ),
        ),
      ),
    );
    if (res != true || !context.mounted) return;
    if (n.isEmpty) {
      snack(context, 'Name is required', error: true);
      return;
    }
    if (existing == null) {
      cat.saveCategory(
        Category(
          id:
          n.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '') +
              DateTime.now().millisecondsSinceEpoch.toString().substring(9),
          name: n,
          image: image,
        ),
      );
    } else {
      cat.saveCategory(existing.copyWith(name: n, image: image));
    }
    snack(context, 'Category saved');
  }
}

/// Disposes the controller only after the dialog has fully closed.
class _ControllerOwner extends StatefulWidget {
  final TextEditingController controller;
  final Widget child;

  const _ControllerOwner({required this.controller, required this.child});

  @override
  State<_ControllerOwner> createState() => _ControllerOwnerState();
}

class _ControllerOwnerState extends State<_ControllerOwner> {
  @override
  void dispose() {
    widget.controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}