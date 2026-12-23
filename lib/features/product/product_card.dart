import 'package:flutter/material.dart' hide Text;

import '../../core/widgets/tr_text.dart';

import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/nav.dart';
import '../../core/widgets/widgets.dart';
import '../../models/product.dart';
import '../../services/cart_store.dart';
import 'product_detail_screen.dart';

class ProductCard extends StatelessWidget {
  final Product product;
  final double? width;
  const ProductCard(this.product, {super.key, this.width});

  @override
  Widget build(BuildContext context) {
    final p = product;
    final wished = context.select<CartStore, bool>((c) => c.isWished(p.id));
    final dark = isDarkCtx(context);
    return GestureDetector(
      onTap: () => push(context, ProductDetailScreen(productId: p.id)),
      child: Container(
        width: width,
        padding: const EdgeInsets.all(9),
        decoration: BoxDecoration(
          color: dark ? AppColors.darkCard : Colors.white,
          borderRadius: BorderRadius.circular(AppRadius.card),
          border: Border.all(color: borderColor(context)),
          boxShadow: [
            if (!dark)
              BoxShadow(
                color: AppColors.black.withValues(alpha: 0.055),
                blurRadius: 20,
                offset: const Offset(0, 7),
              ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AspectRatio(
              aspectRatio: 1,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: Container(
                      decoration: BoxDecoration(
                        color: dark
                            ? const Color(0xFF202B3D)
                            : AppColors.gray50,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Hero(
                        tag: 'product-${p.id}',
                        child: AppImage(p.image),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 10,
                    top: 10,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 4,
                      children: [
                        if (!p.inStock)
                          const Pill('SOLD OUT', bg: Colors.black87)
                        else ...[
                          if (p.isNew) const Pill('NEW', bg: AppColors.black),
                          if (p.onSale) Pill('-${p.discountPercent}%'),
                        ],
                      ],
                    ),
                  ),
                  Positioned(
                    right: 8,
                    top: 8,
                    child: GestureDetector(
                      onTap: () {
                        final added = context.read<CartStore>().toggleWish(
                          p.id,
                        );
                        snack(
                          context,
                          added ? 'Saved to wishlist' : 'Removed from wishlist',
                        );
                      },
                      child: Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: dark ? Colors.black54 : Colors.white,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: dark
                                ? Colors.white.withValues(alpha: 0.18)
                                : AppColors.gray200,
                          ),
                          boxShadow: [
                            if (!dark)
                              BoxShadow(
                                color: AppColors.black.withValues(alpha: 0.08),
                                blurRadius: 10,
                                offset: const Offset(0, 3),
                              ),
                          ],
                        ),
                        child: Icon(
                          wished
                              ? Icons.favorite_rounded
                              : Icons.favorite_border_rounded,
                          size: 19,
                          color: wished
                              ? AppColors.foreground(
                                  AppColors.primary,
                                  Theme.of(context).brightness,
                                )
                              : (dark ? Colors.white : Colors.black),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Text(
              p.brand.toUpperCase(),
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
                letterSpacing: 1,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              p.name,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(fontWeight: FontWeight.w700, height: 1.25),
            ),
            const SizedBox(height: 4),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Price(p.price, original: p.originalPrice),
            ),
            const SizedBox(height: 4),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: RatingStars(p.rating, size: 13, count: p.reviewCount),
            ),
          ],
        ),
      ),
    );
  }
}

/// Responsive product grid used by lists and results.
class ProductGrid extends StatelessWidget {
  final List<Product> products;
  final EdgeInsets padding;
  final bool shrink;
  const ProductGrid(
    this.products, {
    super.key,
    this.padding = const EdgeInsets.fromLTRB(20, 4, 20, 24),
    this.shrink = false,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final available = constraints.maxWidth;
        final scale = MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 2.0);
        final cols = available < 350 || scale > 1.5
            ? (available >= 700 ? 3 : 1)
            : available >= 1000
            ? 5
            : (available >= 700 ? 4 : (available >= 520 ? 3 : 2));
        return GridView.builder(
          shrinkWrap: shrink,
          physics: shrink ? const NeverScrollableScrollPhysics() : null,
          padding: padding,
          itemCount: products.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: cols,
            mainAxisSpacing: 20,
            crossAxisSpacing: 16,
            mainAxisExtent:
                ((available - padding.horizontal - (cols - 1) * 16) / cols) +
                140 * scale,
          ),
          itemBuilder: (_, i) => ProductCard(products[i]),
        );
      },
    );
  }
}
