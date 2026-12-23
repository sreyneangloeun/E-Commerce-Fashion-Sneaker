import 'package:flutter/material.dart' hide Text;

import '../../core/widgets/tr_text.dart';

import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/format.dart';
import '../../core/utils/nav.dart';
import '../../core/widgets/widgets.dart';
import '../../services/catalog_store.dart';
import 'admin_product_form_screen.dart';

class AdminProductDetailScreen extends StatelessWidget {
  final String productId;
  const AdminProductDetailScreen({super.key, required this.productId});

  @override
  Widget build(BuildContext context) {
    final cat = context.watch<CatalogStore>();
    final p = cat.byId(productId);
    if (p == null) {
      return Scaffold(
        appBar: AppBar(),
        body: ResponsiveBody(
          maxWidth: 1040,
          child: const EmptyState(
            icon: Icons.inventory_2_outlined,
            title: 'Product deleted',
            message: 'This product no longer exists.',
          ),
        ),
      );
    }
    Widget kv(String k, String v) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(k, style: Theme.of(context).textTheme.bodySmall),
          ),
          Expanded(
            child: Text(v, style: const TextStyle(fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
    return Scaffold(
      appBar: AppBar(
        title: const Text('Product details'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => push(context, AdminProductFormScreen(existing: p)),
          ),
          IconButton(
            icon: Icon(
              Icons.delete_outline,
              color: AppColors.foreground(
                AppColors.danger,
                Theme.of(context).brightness,
              ),
            ),
            onPressed: () async {
              if (await confirm(
                context,
                'Delete product?',
                '"${p.name}" will be permanently removed.',
                action: 'Delete',
                danger: true,
              )) {
                cat.deleteProduct(p.id);
                if (context.mounted) {
                  Navigator.pop(context);
                  snack(context, 'Product deleted');
                }
              }
            },
          ),
        ],
      ),
      body: ResponsiveBody(
        maxWidth: 1040,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
          children: [
            SizedBox(
              height: 230,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: p.images.length,
                separatorBuilder: (_, _) => const SizedBox(width: 12),
                itemBuilder: (_, i) => AspectRatio(
                  aspectRatio: 1,
                  child: AppImage(
                    p.images[i],
                    radius: BorderRadius.circular(18),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: Text(
                    p.name,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                ),
                Switch(
                  value: p.active,
                  onChanged: (_) => cat.toggleActive(p.id),
                ),
              ],
            ),
            Wrap(
              spacing: 6,
              children: [
                StatusChip(
                  p.active ? 'Active' : 'Inactive',
                  p.active ? AppColors.success : AppColors.gray600,
                ),
                if (p.featured) const StatusChip('Featured', AppColors.orange),
                if (p.isNew) const StatusChip('New arrival', AppColors.info),
                if (p.onSale)
                  StatusChip('-${p.discountPercent}% sale', AppColors.danger),
              ],
            ),
            const SizedBox(height: 18),
            AppCard(
              child: Column(
                children: [
                  kv('SKU', p.sku),
                  kv('Brand', p.brand),
                  kv('Category', cat.categoryName(p.categoryId)),
                  kv('Price', money(p.price)),
                  kv(
                    'Original price',
                    p.originalPrice == null ? '—' : money(p.originalPrice!),
                  ),
                  kv('Stock', '${p.stock} units'),
                  kv('Sold', '${p.sold}'),
                  kv('Rating', '${p.rating} (${p.reviewCount} reviews)'),
                  kv('Sizes', p.sizes.join(', ')),
                  kv('Colors', p.colors.map((c) => c.name).join(', ')),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Text('Description', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 6),
            Text(p.description),
            const SizedBox(height: 22),
            Text(
              'Quick stock update',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                QtyStepper(
                  qty: p.stock,
                  onChanged: (v) => cat.setStock(p.id, v),
                ),
                const SizedBox(width: 12),
                OutlinedButton(
                  onPressed: () => cat.adjustStock(p.id, 10),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 44),
                  ),
                  child: const Text('+10'),
                ),
                const SizedBox(width: 8),
                OutlinedButton(
                  onPressed: () => cat.adjustStock(p.id, 50),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 44),
                  ),
                  child: const Text('+50'),
                ),
              ],
            ),
            const SizedBox(height: 22),
            Text('Reviews', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            if (cat.reviewsOf(p.id).isEmpty)
              const Text('No written reviews yet.'),
            for (final r in cat.reviewsOf(p.id))
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Row(
                  children: [
                    Text(
                      r.userName,
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(width: 8),
                    RatingStars(r.rating, size: 13, showValue: false),
                  ],
                ),
                subtitle: Text(r.comment),
              ),
          ],
        ),
      ),
    );
  }
}
