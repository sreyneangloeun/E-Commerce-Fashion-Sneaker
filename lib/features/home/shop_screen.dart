import 'package:flutter/material.dart' hide Text;
import 'package:provider/provider.dart';

import '../../core/widgets/tr_text.dart';
import '../../core/branding.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/nav.dart';
import '../../core/widgets/widgets.dart';
import '../../services/catalog_store.dart';
import '../../services/cart_store.dart';
import '../product/product_list_screen.dart';
import '../product/search_screen.dart';
import '../profile/notifications_screen.dart';
import '../shell/customer_shell.dart';

class ShopScreen extends StatefulWidget {
  const ShopScreen({super.key});
  @override
  State<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends State<ShopScreen> {
  ProductFilter _filter = const ProductFilter();

  @override
  Widget build(BuildContext context) {
    final catalog = context.watch<CatalogStore>();
    final wide = MediaQuery.sizeOf(context).width >= 900;
    final heroHeight =
        (wide ? 250.0 : 210.0) *
        MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 1.5);
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 64,
        titleSpacing: 20,
        centerTitle: false,
        title: Container(
          width: 52,
          height: 52,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.055),
                blurRadius: 18,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: const BrandLogo.symbol(size: 52),
        ),
        actions: [
          IconButton(
            tooltip: 'Search',
            onPressed: () => push(context, const SearchScreen()),
            icon: const Icon(Icons.search_rounded, size: 25),
          ),
          IconButton(
            tooltip: 'Notifications',
            onPressed: () => push(context, const NotificationsScreen()),
            icon: const Icon(Icons.notifications_none_rounded, size: 25),
          ),
          IconButton(
            tooltip: 'Cart',
            onPressed: () => CustomerShell.goTo(context, 3),
            icon: CountBadge(
              count: context.watch<CartStore>().count,
              child: const Icon(Icons.shopping_bag_outlined, size: 25),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: ResponsiveBody(
        maxWidth: 1200,
        child: NestedScrollView(
          headerSliverBuilder: (_, _) => [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
                child: Text(
                  'Shop',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                child: InkWell(
                  borderRadius: BorderRadius.circular(24),
                  onTap: () => push(
                    context,
                    const ProductListScreen(
                      title: 'New arrivals',
                      sort: SortOption.newest,
                      newOnly: true,
                    ),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(24),
                    child: SizedBox(
                      height: heroHeight,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          if (catalog.products.isNotEmpty)
                            AppImage(catalog.products.first.image),
                          const DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [Color(0xF0B91C1C), Color(0xD6B91C1C)],
                                stops: [0, 1],
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(24),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Text(
                                  'THE NEW EDIT',
                                  style: TextStyle(
                                    color: Colors.white,
                                    letterSpacing: 2,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                const Text(
                                  'Find your next\nfavorite.',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 26,
                                    height: 1.15,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                const Row(
                                  children: [
                                    Text(
                                      'Explore new arrivals',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    SizedBox(width: 8),
                                    Icon(
                                      Icons.arrow_forward_rounded,
                                      size: 18,
                                      color: Colors.white,
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: SizedBox(
                height: 112,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  itemCount: catalog.categories.length + 1,
                  separatorBuilder: (_, _) => const SizedBox(width: 16),
                  itemBuilder: (_, index) {
                    final category = index == 0
                        ? null
                        : catalog.categories[index - 1];
                    final selected = _filter.categoryId == category?.id;
                    return InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () => setState(
                        () => _filter = ProductFilter(
                          categoryId: category?.id,
                          query: _filter.query,
                          brands: _filter.brands,
                          sizes: _filter.sizes,
                          minPrice: _filter.minPrice,
                          maxPrice: _filter.maxPrice,
                          onSaleOnly: _filter.onSaleOnly,
                          inStockOnly: _filter.inStockOnly,
                          minRating: _filter.minRating,
                          sort: _filter.sort,
                        ),
                      ),
                      child: SizedBox(
                        width: 76,
                        child: Column(
                          children: [
                            Container(
                              height: 70,
                              width: 70,
                              padding: const EdgeInsets.all(3),
                              decoration: BoxDecoration(
                                color: selected
                                    ? (isDarkCtx(context)
                                          ? const Color(0xFF491B22)
                                          : AppColors.orangeSoft)
                                    : cardColor(context),
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(
                                  color: selected
                                      ? AppColors.primary
                                      : borderColor(context),
                                  width: selected ? 2 : 1,
                                ),
                              ),
                              child: category == null
                                  ? const Icon(
                                      Icons.grid_view_rounded,
                                      color: AppColors.primary,
                                    )
                                  : AppImage(
                                      category.image,
                                      radius: BorderRadius.circular(15),
                                    ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              category?.name ?? 'All',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: selected
                                    ? FontWeight.w800
                                    : FontWeight.w500,
                                color: selected
                                    ? AppColors.foreground(
                                        AppColors.primary,
                                        Theme.of(context).brightness,
                                      )
                                    : null,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
          body: ResponsiveBody(
            maxWidth: 1200,
            child: ResultsView(
              filter: _filter,
              onChanged: (filter) => setState(() => _filter = filter),
            ),
          ),
        ),
      ),
    );
  }
}
