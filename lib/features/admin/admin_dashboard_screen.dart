import 'package:flutter/material.dart' hide Text;
import 'package:provider/provider.dart';

import '../../core/widgets/tr_text.dart';
import '../../core/branding.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/holiday_effect.dart';
import '../../core/theme/holiday_theme.dart';
import '../../core/utils/format.dart';
import '../../core/utils/nav.dart';
import '../../core/widgets/widgets.dart';
import '../../models/order.dart';
import '../../services/auth_store.dart';
import '../../services/catalog_store.dart';
import '../../services/order_store.dart';
import 'admin_charts.dart';
import 'admin_inventory_screen.dart';
import 'admin_order_detail_screen.dart';
import 'admin_reports_screen.dart';
import 'admin_payment_methods_screen.dart';
import 'admin_shell.dart';
import 'admin_product_detail_screen.dart';
import '../../core/utils/l10n.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  int _days = 7;

  Color get _red => AppColors.primary;
  static const Color _teal = Color(0xFF0F766E);
  static const Color _purple = Color(0xFF6D28D9);

  @override
  Widget build(BuildContext context) {
    final orders = context.watch<OrderStore>();
    final catalog = context.watch<CatalogStore>();
    final auth = context.watch<AuthStore>();

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final foreground = Theme.of(context).colorScheme.onSurface;
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;

    final series = orders.lastDays(_days);
    final recent = orders.all.take(5).toList();

    final top = orders.topSellers().entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    final low = catalog.lowStock;

    // ==========================================
    // PERFORMANCE STAT CARD
    // ==========================================

    Widget stat(
        IconData icon,
        String label,
        String value,
        String detail, {
          Color? color,
        }) {
      final statColor = color ?? _red;
      return AppCard(
        onTap: switch (label) {
          'Revenue' => () => push(context, const AdminReportsScreen()),
          'Total orders' => () => AdminShell.tab.value = 2,
          'Customers' => () => AdminShell.tab.value = 3,
          _ => () => AdminShell.tab.value = 1,
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: statColor.withValues(alpha: 0.13),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Icon(icon, color: statColor, size: 24),
                ),
                const Spacer(),
                Icon(Icons.arrow_outward_rounded, size: 18, color: muted),
              ],
            ),
            const Spacer(),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                value,
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w900,
                  color: foreground,
                  letterSpacing: -0.7,
                ),
              ),
            ),
            const SizedBox(height: 5),
            Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 14,
                color: foreground,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              detail,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      );
    }

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        toolbarHeight: 64,
        title: const Row(
          children: [
            BrandLogo.symbol(size: 44),
            SizedBox(width: 12),
            Flexible(
              child: Text(
                'Dashboard',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
              ),
            ),
          ],
        ),
        centerTitle: false,
        actions: [
          IconButton(
            tooltip: trs('Reports'),
            icon: const Icon(Icons.bar_chart_rounded),
            onPressed: () => push(context, const AdminReportsScreen()),
          ),
        ],
      ),
      body: ResponsiveBody(
        maxWidth: 1280,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final w = constraints.maxWidth.clamp(0.0, 1280.0);

            final cols = w >= 1000
                ? 4
                : w < 350 || MediaQuery.textScalerOf(context).scale(1) > 1.4
                ? 1
                : 2;

            final textScale = MediaQuery.textScalerOf(context)
                .scale(1)
                .clamp(1.0, 2.0);

            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1280),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 30),
                  children: [
                    // ==========================================
                    // WELCOME BANNER
                    // ==========================================

                    ValueListenableBuilder<String?>(
                      valueListenable: HolidayTheme.notifier,
                      builder: (context, _, _) {
                        final holiday = HolidayTheme.current();

                        return HolidayEffect(
                          theme: holiday,
                          child: Container(
                            padding: const EdgeInsets.all(24),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: holiday.isHoliday
                                    ? [
                                  holiday.accent,
                                  Color.lerp(holiday.accent, Colors.black, 0.25)!,
                                ]
                                    : [AppColors.primary, AppColors.primaryHover],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius: BorderRadius.circular(24),
                              boxShadow: [
                                BoxShadow(
                                  color: (holiday.isHoliday ? holiday.accent : _red)
                                      .withValues(alpha: 0.18),
                                  blurRadius: 20,
                                  offset: const Offset(0, 8),
                                ),
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Row(
                                  children: [
                                    Icon(
                                      Icons.storefront_rounded,
                                      color: Colors.white,
                                      size: 20,
                                    ),
                                    SizedBox(width: 8),
                                    Text(
                                      'STORE OVERVIEW',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 11,
                                        letterSpacing: 1.5,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 14),
                                if (holiday.isHoliday) ...[
                                  Text(
                                    holiday.emojis.take(5).join('  '),
                                    style: const TextStyle(fontSize: 22),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    holiday.title!,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                ],
                                Text(
                                  'Welcome back, ${auth.current?.name.split(' ').first ?? ''}',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 23,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                                const SizedBox(height: 7),
                                const Text(
                                  'Your store at a glance. Manage what matters today.',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),

                    const SizedBox(height: 18),

                    // ==========================================
                    // QUICK ACTIONS
                    // ==========================================
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        _actionChip(
                          context,
                          icon: Icons.receipt_long_outlined,
                          label: 'Orders',
                          onPressed: () => AdminShell.tab.value = 2,
                        ),
                        _actionChip(
                          context,
                          icon: Icons.inventory_2_outlined,
                          label: 'Inventory',
                          onPressed: () =>
                              push(context, const AdminInventoryScreen()),
                        ),
                        _actionChip(
                          context,
                          icon: Icons.bar_chart_rounded,
                          label: 'Reports',
                          onPressed: () =>
                              push(context, const AdminReportsScreen()),
                        ),
                        _actionChip(
                          context,
                          icon: Icons.account_balance_wallet_outlined,
                          label: 'Payment methods',
                          onPressed: () =>
                              push(context, const AdminPaymentMethodsScreen()),
                        ),
                      ],
                    ),

                    const SizedBox(height: 26),

                    // ==========================================
                    // PERFORMANCE
                    // ==========================================
                    Text(
                      'Performance',
                      style: Theme.of(context).textTheme.titleLarge
                          ?.copyWith(fontWeight: FontWeight.w900),
                    ),
                    const SizedBox(height: 12),

                    GridView.count(
                      crossAxisCount: cols,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      mainAxisExtent: 190 * textScale,
                      children: [
                        stat(
                          Icons.attach_money_rounded,
                          'Revenue',
                          money(orders.revenue),
                          '${money(orders.pendingRevenue)} pending',
                        ),
                        stat(
                          Icons.shopping_bag_outlined,
                          'Total orders',
                          '${orders.all.length}',
                          '${orders.activeOrders} active',
                          color: AppColors.primaryHover,
                        ),
                        stat(
                          Icons.people_outline_rounded,
                          'Customers',
                          '${auth.customers.length}',
                          '${auth.customers.where((c) => c.blocked).length} suspended',
                          color: _teal,
                        ),
                        stat(
                          Icons.inventory_2_outlined,
                          'Products',
                          '${catalog.allProducts.length}',
                          '${catalog.allProducts.where((p) => p.active).length} active',
                          color: _purple,
                        ),
                      ],
                    ),

                    const SizedBox(height: 22),

                    // ==========================================
                    // SALES OVERVIEW
                    // ==========================================
                    AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Text(
                                'Sales overview',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w900,
                                  color: foreground,
                                ),
                              ),
                              for (final d in [7, 14, 30])
                                Padding(
                                  padding: const EdgeInsets.only(left: 6),
                                  child: ChoiceChip(
                                    label: Text(
                                      '${d}d',
                                      style: TextStyle(
                                        color: isDark
                                            ? Colors.white
                                            : Colors.black,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    selected: _days == d,
                                    onSelected: (_) {
                                      setState(() => _days = d);
                                    },
                                    backgroundColor: isDark
                                        ? const Color(0xFF252525)
                                        : Colors.white,
                                    selectedColor: isDark
                                        ? const Color(0xFF7F1D1D)
                                        : const Color(0xFFFEE2E2),
                                    color: WidgetStateProperty.resolveWith((
                                        states,
                                        ) {
                                      return states.contains(
                                        WidgetState.selected,
                                      )
                                          ? (isDark
                                          ? const Color(0xFF7F1D1D)
                                          : const Color(0xFFFEE2E2))
                                          : (isDark
                                          ? const Color(0xFF252525)
                                          : Colors.white);
                                    }),
                                    side: BorderSide(
                                      color: isDark
                                          ? const Color(0xFF64748B)
                                          : const Color(0xFFCBD5E1),
                                    ),
                                    showCheckmark: false,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '${money(series.fold<double>(0, (a, b) => a + b.revenue))} in the last $_days days',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                          const SizedBox(height: 18),
                          RevenueLineChart(series),
                        ],
                      ),
                    ),

                    const SizedBox(height: 22),

                    // ==========================================
                    // RECENT ORDERS
                    // ==========================================
                    _section(
                      context,
                      'Recent orders',
                      'View all',
                          () => AdminShell.tab.value = 2,
                    ),

                    AppCard(
                      padding: EdgeInsets.zero,
                      child: Column(
                        children: [
                          for (var i = 0; i < recent.length; i++) ...[
                            if (i > 0) const Divider(),
                            ListTile(
                              onTap: () => push(
                                context,
                                AdminOrderDetailScreen(orderId: recent[i].id),
                              ),
                              title: Text(
                                recent[i].id,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              subtitle: Text(
                                '${recent[i].customerName} · ${timeAgo(recent[i].createdAt)}',
                              ),
                              trailing: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    money(recent[i].total),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  StatusChip(
                                    recent[i].status.label,
                                    recent[i].status.color,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),

                    const SizedBox(height: 22),

                    // ==========================================
                    // BEST-SELLING PRODUCTS
                    // ==========================================
                    _section(context, 'Best-selling products', null, null),

                    AppCard(
                      padding: EdgeInsets.zero,
                      child: Column(
                        children: [
                          for (var i = 0; i < top.take(5).length; i++)
                            if (catalog.byId(top[i].key) case final p?) ...[
                              if (i > 0) const Divider(),
                              ListTile(
                                onTap: () => push(
                                  context,
                                  AdminProductDetailScreen(productId: p.id),
                                ),
                                leading: AppImage(
                                  p.image,
                                  width: 46,
                                  height: 46,
                                  radius: BorderRadius.circular(10),
                                ),
                                title: Text(
                                  p.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                subtitle: Text(
                                  '${top[i].value} sold recently · ${p.brand}',
                                ),
                                trailing: Text(
                                  money(p.price),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ],
                        ],
                      ),
                    ),

                    const SizedBox(height: 22),

                    // ==========================================
                    // LOW STOCK ALERTS
                    // ==========================================
                    _section(
                      context,
                      'Low-stock alerts',
                      'Inventory',
                          () => push(context, const AdminInventoryScreen()),
                    ),

                    if (low.isEmpty)
                      const AppCard(
                        child: Text('All products are well stocked.'),
                      )
                    else
                      AppCard(
                        padding: EdgeInsets.zero,
                        child: Column(
                          children: [
                            for (var i = 0; i < low.take(5).length; i++) ...[
                              if (i > 0) const Divider(),
                              ListTile(
                                onTap: () => push(
                                  context,
                                  AdminProductDetailScreen(
                                    productId: low[i].id,
                                  ),
                                ),
                                leading: AppImage(
                                  low[i].image,
                                  width: 46,
                                  height: 46,
                                  radius: BorderRadius.circular(10),
                                ),
                                title: Text(
                                  low[i].name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                subtitle: Text(low[i].sku),
                                trailing: StatusChip(
                                  low[i].stock == 0
                                      ? 'Out of stock'
                                      : '${low[i].stock} left',
                                  low[i].stock == 0
                                      ? AppColors.danger
                                      : AppColors.warning,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  // ==========================================
  // QUICK ACTION CHIP
  // ==========================================

  Widget _actionChip(
      BuildContext context, {
        required IconData icon,
        required String label,
        required VoidCallback onPressed,
      }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return ActionChip(
      avatar: Icon(icon, size: 18, color: isDark ? Colors.white : _red),
      label: Text(
        label,
        style: TextStyle(
          color: isDark ? Colors.white : Colors.black,
          fontWeight: FontWeight.w700,
        ),
      ),
      backgroundColor: isDark ? const Color(0xFF292929) : Colors.white,
      side: BorderSide(
        color: isDark ? const Color(0xFF555555) : const Color(0xFFE2E8F0),
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13)),
      onPressed: onPressed,
    );
  }

  // ==========================================
  // SECTION HEADER
  // ==========================================

  Widget _section(
      BuildContext context,
      String title,
      String? action,
      VoidCallback? onPressed,
      ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10, left: 2),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w900),
            ),
          ),
          if (action != null)
            TextButton(
              onPressed: onPressed,
              child: Text(
                action,
                style: TextStyle(
                  color: AppColors.foreground(
                    AppColors.primary,
                    Theme.of(context).brightness,
                  ),
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
        ],
      ),
    );
  }
}