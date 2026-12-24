import 'package:flutter/services.dart';

import 'dart:async';

import 'package:flutter/material.dart' hide Text;

import '../../core/widgets/tr_text.dart';
import '../../core/branding.dart';
import '../../core/theme/holiday_theme.dart';

import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/l10n.dart';
import '../../core/utils/nav.dart';
import '../../core/widgets/widgets.dart';
import '../../data/mock_data.dart';
import '../../services/auth_store.dart';
import '../../services/catalog_store.dart';
import '../../services/order_store.dart';
import '../product/product_card.dart';
import '../product/product_list_screen.dart';
import '../product/search_screen.dart';
import '../profile/notifications_screen.dart';
import '../shell/customer_shell.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cat = context.watch<CatalogStore>();
    final user = context.watch<AuthStore>().current;
    final holiday = HolidayTheme.current();
    final colors = Theme.of(context).colorScheme;
    final unread = user == null
        ? 0
        : context.watch<OrderStore>().unreadFor(user.id);
    final headerShadow = BoxShadow(
      color: Colors.black.withValues(alpha: 0.055),
      blurRadius: 18,
      offset: const Offset(0, 5),
    );

    return Scaffold(
      backgroundColor: holiday.isHoliday || isDarkCtx(context)
          ? Theme.of(context).scaffoldBackgroundColor
          : const Color(0xFFF7F7F9),
      body: ResponsiveBody(
        maxWidth: 1200,
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.only(bottom: 30),
            children: [
              Container(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 52,
                              height: 52,
                              decoration: BoxDecoration(
                                color: holiday.isHoliday
                                    ? colors.surface
                                    : Colors.white,
                                borderRadius: BorderRadius.circular(16),
                                boxShadow: [headerShadow],
                              ),
                              child: const BrandLogo.symbol(size: 52),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              width: 52,
                              height: 52,
                              decoration: BoxDecoration(
                                color: holiday.isHoliday
                                    ? colors.surface
                                    : Colors.white,
                                borderRadius: BorderRadius.circular(16),
                                boxShadow: [headerShadow],
                              ),
                              child: IconButton(
                                tooltip: context.tr('Categories'),
                                constraints: const BoxConstraints.tightFor(
                                  width: 52,
                                  height: 52,
                                ),
                                padding: EdgeInsets.zero,
                                onPressed: () => CustomerShell.goTo(context, 1),
                                icon: Icon(
                                  Icons.grid_view_rounded,
                                  size: 23,
                                  color: holiday.isHoliday
                                      ? colors.onSurface
                                      : const Color(0xFF25252A),
                                ),
                              ),
                            ),
                            const Spacer(),
                            Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                color: holiday.isHoliday
                                    ? colors.surface
                                    : Colors.white,
                                shape: BoxShape.circle,
                                boxShadow: [headerShadow],
                              ),
                              child: IconButton(
                                tooltip: context.tr('Notifications'),
                                constraints: const BoxConstraints.tightFor(
                                  width: 48,
                                  height: 48,
                                ),
                                padding: EdgeInsets.zero,
                                onPressed: () =>
                                    push(context, const NotificationsScreen()),
                                icon: CountBadge(
                                  count: unread,
                                  child: Icon(
                                    Icons.notifications_none_rounded,
                                    size: 25,
                                    color: holiday.isHoliday
                                        ? colors.onSurface
                                        : const Color(0xFF25252A),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),
                        Text(
                          holiday.title ?? 'Discover',
                          style: TextStyle(
                            fontFamily: 'serif',
                            fontSize: 28,
                            fontWeight: FontWeight.w700,
                            color: holiday.isHoliday
                                ? AppColors.foreground(
                                    AppColors.primary,
                                    Theme.of(context).brightness,
                                  )
                                : const Color(0xFF25252A),
                            height: 1.15,
                          ),
                        ),
                        Text(
                          holiday.subtitle ?? 'Your Best Clothes',
                          style: TextStyle(
                            fontSize: holiday.isHoliday ? 14 : 26,
                            fontWeight: FontWeight.w500,
                            color: holiday.isHoliday
                                ? colors.onSurfaceVariant
                                : const Color(0xFF77777E),
                            height: 1.2,
                          ),
                        ),
                        if (holiday.isHoliday)
                          Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                for (final (icon, color)
                                    in holiday.decorations.take(3)) ...[
                                  Icon(icon, size: 16, color: color),
                                  const SizedBox(width: 7),
                                ],
                              ],
                            ),
                          ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTap: () =>
                                    push(context, const SearchScreen()),
                                child: Container(
                                  height: 52,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                  ),
                                  decoration: BoxDecoration(
                                    color: holiday.isHoliday
                                        ? colors.surface
                                        : Colors.white,
                                    borderRadius: BorderRadius.circular(28),
                                    boxShadow: [headerShadow],
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(
                                        Icons.search_rounded,
                                        size: 20,
                                        color: holiday.isHoliday
                                            ? colors.onSurfaceVariant
                                            : const Color(0xFF77777E),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Text(
                                          'Search sneakers, hoodies...',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            color: holiday.isHoliday
                                                ? colors.onSurfaceVariant
                                                : const Color(0xFF77777E),
                                            fontSize: 14,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Container(
                              width: 52,
                              height: 52,
                              decoration: BoxDecoration(
                                color: holiday.isHoliday
                                    ? colors.surface
                                    : Colors.white,
                                shape: BoxShape.circle,
                                boxShadow: [headerShadow],
                              ),
                              child: IconButton(
                                tooltip: context.tr('Search'),
                                constraints: const BoxConstraints.tightFor(
                                  width: 52,
                                  height: 52,
                                ),
                                padding: EdgeInsets.zero,
                                onPressed: () =>
                                    push(context, const SearchScreen()),
                                icon: Icon(
                                  Icons.auto_awesome_rounded,
                                  size: 23,
                                  color: holiday.isHoliday
                                      ? colors.primary
                                      : const Color(0xFF6559D6),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              const _HeroCarousel(),
              SectionHeader(
                context.tr('Categories'),
                action: context.tr('See all'),
                onAction: () => push(
                  context,
                  const ProductListScreen(title: 'All products'),
                ),
              ),
              SizedBox(
                height: 112,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  itemCount: cat.categories.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 12),
                  itemBuilder: (_, i) {
                    final c = cat.categories[i];
                    return GestureDetector(
                      onTap: () => push(
                        context,
                        ProductListScreen(title: c.name, categoryId: c.id),
                      ),
                      child: SizedBox(
                        width: 76,
                        child: Column(
                          children: [
                            Container(
                              width: 70,
                              height: 70,
                              decoration: BoxDecoration(
                                color: cardColor(context),
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(color: borderColor(context)),
                              ),
                              padding: const EdgeInsets.all(2),
                              child: AppImage(
                                c.image,
                                radius: BorderRadius.circular(16),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              c.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),

              SectionHeader('Shop by brand'),
              SizedBox(
                height: 48,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  itemCount: cat.brands.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 10),
                  itemBuilder: (_, i) {
                    final brand = cat.brands[i];

                    return ActionChip(
                      label: Text(
                        brand.name,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.onSurface,
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                        ),
                      ),
                      backgroundColor: cardColor(context),
                      side: BorderSide(color: borderColor(context), width: 1),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      onPressed: () => push(
                        context,
                        ProductListScreen(title: brand.name, brand: brand.name),
                      ),
                    );
                  },
                ),
              ),

              SectionHeader(
                context.tr('New arrivals'),
                action: context.tr('See all'),
                onAction: () => push(
                  context,
                  const ProductListScreen(
                    title: 'New arrivals',
                    sort: SortOption.newest,
                    newOnly: true,
                  ),
                ),
              ),
              _HorizontalProducts(cat.newArrivals),
              const _PromoBanner(),
              SectionHeader(
                'Best sellers',
                action: context.tr('See all'),
                onAction: () => push(
                  context,
                  const ProductListScreen(
                    title: 'Best sellers',
                    sort: SortOption.popular,
                  ),
                ),
              ),
              _HorizontalProducts(cat.bestSellers),
              SectionHeader(
                context.tr('Featured'),
                action: context.tr('See all'),
                onAction: () =>
                    push(context, const ProductListScreen(title: 'Featured')),
              ),
              ProductGrid(cat.featured.take(6).toList(), shrink: true),
              SectionHeader(
                'On sale',
                action: context.tr('See all'),
                onAction: () => push(
                  context,
                  const ProductListScreen(title: 'On sale', saleOnly: true),
                ),
              ),
              _HorizontalProducts(cat.onSale),
            ],
          ),
        ),
      ),
    );
  }
}

class _HorizontalProducts extends StatelessWidget {
  final List products;
  const _HorizontalProducts(this.products);
  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    final cardW = (w * 0.44).clamp(150.0, 220.0);
    return SizedBox(
      height:
          cardW +
          140 * MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 2.0),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: products.length,
        separatorBuilder: (_, _) => const SizedBox(width: 14),
        itemBuilder: (_, i) => ProductCard(products[i], width: cardW),
      ),
    );
  }
}

class _HeroCarousel extends StatefulWidget {
  const _HeroCarousel();
  @override
  State<_HeroCarousel> createState() => _HeroCarouselState();
}

class _HeroCarouselState extends State<_HeroCarousel> {
  final _pc = PageController(viewportFraction: 0.92);
  Timer? _t;
  int _i = 0;

  static final _banners = [
    (
      MockData.photo(11, w: 1200),
      'AIR JORDAN',
      'The icon returns',
      'Shop Jordan',
      'Air Jordan',
    ),
    (
      MockData.photo(27, w: 1200),
      'AIR MAX 90',
      'Up to 20% off',
      'Shop Nike',
      'Nike',
    ),
    (
      MockData.photo(25, w: 1200),
      'NEW BALANCE',
      'Pastel season is here',
      'Shop NB',
      'New Balance',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _t = Timer.periodic(const Duration(seconds: 5), (_) {
      if (!mounted ||
          !_pc.hasClients ||
          !TickerMode.valuesOf(context).enabled ||
          MediaQuery.disableAnimationsOf(context) ||
          MediaQuery.accessibleNavigationOf(context)) {
        return;
      }
      _pc.animateToPage(
        (_i + 1) % _banners.length,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeOutCubic,
      );
    });
  }

  @override
  void dispose() {
    _t?.cancel();
    _pc.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final heroHeight = width >= 1100
        ? 340.0
        : width >= 700
        ? 280.0
        : 220.0;
    final titleSize = width >= 700 ? 32.0 : 24.0;
    return Column(
      children: [
        SizedBox(
          height: heroHeight,
          child: PageView.builder(
            controller: _pc,
            itemCount: _banners.length,
            onPageChanged: (i) => setState(() => _i = i),
            itemBuilder: (_, i) {
              final b = _banners[i];
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: GestureDetector(
                  onTap: () => push(
                    context,
                    ProductListScreen(
                      title: b.$5 == 'Air Jordan' ? 'Jordan' : b.$5,
                      brand: b.$5 == 'Air Jordan' ? null : b.$5,
                      query: b.$5 == 'Air Jordan' ? 'Jordan' : '',
                    ),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(24),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        AppImage(b.$1),
                        DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                Colors.transparent,
                                AppColors.primaryHover.withValues(alpha: 0.86),
                              ],
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(22),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.end,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                b.$2,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 2,
                                  fontSize: 12,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                b.$3,
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: titleSize,
                                  fontWeight: FontWeight.w900,
                                  height: 1.1,
                                ),
                              ),
                              const SizedBox(height: 14),
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                      vertical: 11,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(30),
                                    ),
                                    child: Text(
                                      b.$4,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w800,
                                        fontSize: 12.5,
                                        color: Colors.black,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  const Icon(
                                    Icons.arrow_forward_rounded,
                                    color: Colors.white,
                                    size: 20,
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
              );
            },
          ),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var i = 0; i < _banners.length; i++)
              AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                margin: const EdgeInsets.symmetric(horizontal: 3),
                width: i == _i ? 22 : 7,
                height: 7,
                decoration: BoxDecoration(
                  color: i == _i
                      ? AppColors.foreground(
                          AppColors.primary,
                          Theme.of(context).brightness,
                        )
                      : Theme.of(context).colorScheme.outline,
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _PromoBanner extends StatelessWidget {
  const _PromoBanner();

  @override
  Widget build(BuildContext context) {
    final accent = AppColors.foreground(
      AppColors.primary,
      Theme.of(context).brightness,
    );
    final accentBackground = Theme.of(context).colorScheme.primaryContainer;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
      child: Container(
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          color: cardColor(context),
          borderRadius: BorderRadius.circular(AppRadius.card),
          border: Border.all(color: borderColor(context)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 14,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'MEMBER OFFER',
                    style: TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 2,
                      fontSize: 11,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '10% off your first order',
                    style: Theme.of(context).textTheme.titleMedium
                        ?.copyWith(fontSize: 19, fontWeight: FontWeight.w900),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    'Apply code WELCOME10 at checkout.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 14),
                  GestureDetector(
                    onTap: () {
                      Clipboard.setData(const ClipboardData(text: 'WELCOME10'));
                      snack(context, 'Code WELCOME10 copied');
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 9,
                      ),
                      decoration: BoxDecoration(
                        color: accentBackground,
                        border: Border.all(color: accent, width: 1.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'WELCOME10',
                            style: TextStyle(
                              color: accent,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 1,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Icon(Icons.copy_rounded, size: 15, color: accent),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: accentBackground,
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.local_offer_rounded, color: accent, size: 30),
            ),
          ],
        ),
      ),
    );
  }
}
