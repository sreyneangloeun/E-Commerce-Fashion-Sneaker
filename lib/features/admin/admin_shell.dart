import 'package:flutter/material.dart' hide Text;
import 'package:provider/provider.dart';

import '../../core/widgets/tr_text.dart';
import '../../core/branding.dart';
import '../../core/utils/l10n.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/nav.dart';
import '../../core/widgets/widgets.dart';

import '../../services/auth_store.dart';
import '../../services/catalog_store.dart';
import '../../services/order_store.dart';
import '../../models/order.dart';

import '../auth/login_screen.dart';
import 'admin_categories_screen.dart';
import 'admin_coupons_screen.dart';
import 'admin_customers_screen.dart';
import 'admin_dashboard_screen.dart';
import 'admin_inventory_screen.dart';
import 'admin_orders_screen.dart';
import 'admin_payments_screen.dart';
import 'admin_payment_methods_screen.dart';
import 'admin_products_screen.dart';
import 'admin_reports_screen.dart';
import 'admin_settings_screen.dart';

import '../profile/notifications_screen.dart';
import '../profile/edit_profile_screen.dart';

class AdminShell extends StatefulWidget {
  const AdminShell({super.key});

  static final ValueNotifier<int> tab = ValueNotifier(0);

  @override
  State<AdminShell> createState() => _AdminShellState();
}

class _AdminShellState extends State<AdminShell> {
  static const Color _primary = Color(0xFFB91C1C);

  static const _items = <(IconData, IconData, String)>[
    (Icons.dashboard_outlined, Icons.dashboard_rounded, 'Dashboard'),
    (Icons.inventory_2_outlined, Icons.inventory_2_rounded, 'Products'),
    (Icons.receipt_long_outlined, Icons.receipt_long_rounded, 'Orders'),
    (Icons.people_outline_rounded, Icons.people_rounded, 'Customers'),
    (Icons.apps_outlined, Icons.apps_rounded, 'More'),
  ];

  @override
  void initState() {
    super.initState();
    AdminShell.tab.value = 0;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final foreground = theme.colorScheme.onSurface;
    final muted = theme.colorScheme.onSurfaceVariant;

    final newOrders = context.select<OrderStore, int>(
          (store) =>
      store.all.where((order) => order.status == OrderStatus.placed).length,
    );

    final wide = MediaQuery.sizeOf(context).width >= 900;

    return ValueListenableBuilder<int>(
      valueListenable: AdminShell.tab,
      builder: (context, selectedIndex, _) {
        final index = selectedIndex.clamp(0, _items.length - 1);

        final pages = <Widget>[
          const AdminDashboardScreen(),
          const AdminProductsScreen(),
          const AdminOrdersScreen(),
          const AdminCustomersScreen(),
          const AdminMoreScreen(),
        ];

        final body = IndexedStack(index: index, children: pages);

        // ==========================================
        // DESKTOP NAVIGATION
        // ==========================================

        if (wide) {
          return Scaffold(
            body: Row(
              children: [
                Container(
                  width: 112,
                  decoration: BoxDecoration(
                    color: cardColor(context),
                    border: Border(
                      right: BorderSide(
                        color: isDark
                            ? Colors.white.withValues(alpha: 0.08)
                            : Colors.black.withValues(alpha: 0.06),
                      ),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(
                          alpha: isDark ? 0.12 : 0.035,
                        ),
                        blurRadius: 12,
                        offset: const Offset(3, 0),
                      ),
                    ],
                  ),
                  child: SafeArea(
                    child: Column(
                      children: [
                        const SizedBox(height: 20),

                        // LOGO
                        Container(
                          width: 58,
                          height: 58,
                          decoration: BoxDecoration(
                            color: _primary.withValues(alpha: 0.10),
                            borderRadius: BorderRadius.circular(18),
                          ),
                          alignment: Alignment.center,
                          child: const BrandLogo.symbol(size: 38),
                        ),

                        const SizedBox(height: 28),

                        // NAVIGATION ITEMS
                        Expanded(
                          child: ListView.separated(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            itemCount: _items.length,
                            separatorBuilder: (_, _) =>
                            const SizedBox(height: 9),
                            itemBuilder: (context, itemIndex) {
                              final item = _items[itemIndex];
                              final selected = index == itemIndex;

                              return _DesktopNavItem(
                                icon: itemIndex == 2
                                    ? CountBadge(
                                  count: newOrders,
                                  child: Icon(
                                    selected ? item.$2 : item.$1,
                                  ),
                                )
                                    : Icon(selected ? item.$2 : item.$1),
                                label: trs(item.$3),
                                selected: selected,
                                foreground: foreground,
                                muted: muted,
                                onTap: () {
                                  AdminShell.tab.value = itemIndex;
                                },
                              );
                            },
                          ),
                        ),

                        // BOTTOM DECORATION
                        Padding(
                          padding: const EdgeInsets.only(bottom: 20),
                          child: Icon(
                            Icons.storefront_rounded,
                            color: muted.withValues(alpha: 0.65),
                            size: 23,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                Expanded(child: body),
              ],
            ),
          );
        }

        // ==========================================
        // MOBILE NAVIGATION
        // ==========================================

        return Scaffold(
          body: body,
          bottomNavigationBar: BottomNavigationBar(
            currentIndex: index,
            onTap: (value) => AdminShell.tab.value = value,
            type: BottomNavigationBarType.fixed,
            selectedItemColor: _primary,
            unselectedItemColor: muted,
            items: [
              for (var k = 0; k < _items.length; k++)
                BottomNavigationBarItem(
                  icon: k == 2
                      ? CountBadge(count: newOrders, child: Icon(_items[k].$1))
                      : Icon(_items[k].$1),
                  activeIcon: Icon(_items[k].$2),
                  label: trs(_items[k].$3),
                ),
            ],
          ),
        );
      },
    );
  }
}

// ==========================================
// DESKTOP NAVIGATION ITEM
// ==========================================

class _DesktopNavItem extends StatelessWidget {
  final Widget icon;
  final String label;
  final bool selected;
  final Color foreground;
  final Color muted;
  final VoidCallback onTap;

  const _DesktopNavItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.foreground,
    required this.muted,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeInOut,
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 5),
          decoration: BoxDecoration(
            color: selected ? const Color(0xFFB91C1C) : Colors.transparent,
            borderRadius: BorderRadius.circular(16),
            border: selected
                ? Border.all(color: const Color(0xFF991B1B), width: 1)
                : null,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconTheme(
                data: IconThemeData(
                  color: selected ? Colors.white : foreground,
                  size: 23,
                ),
                child: icon,
              ),
              const SizedBox(height: 7),
              Text(
                label,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: selected ? Colors.white : muted,
                  fontSize: 10.5,
                  fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ==========================================
// ADMIN MANAGEMENT SCREEN
// ==========================================

class AdminMoreScreen extends StatelessWidget {
  const AdminMoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthStore>().current;

    // During logout the user is already null while this screen is still
    // visible for a moment, so show an empty page until Login opens.
    if (user == null) return const Scaffold();

    final unread = context.watch<OrderStore>().unreadFor(user.id);
    final low = context.watch<CatalogStore>().lowStock.length;

    final foreground = Theme.of(context).colorScheme.onSurface;

    return Scaffold(
      appBar: AppBar(title: const Text('Management'), centerTitle: false),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 30),
        children: [
          // ==========================================
          // ADMIN PROFILE CARD
          // ==========================================

          AppCard(
            onTap: () => push(context, const EditProfileScreen()),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: const Color(0xFFB91C1C),
                      width: 2,
                    ),
                  ),
                  child: AvatarCircle(
                    user.initials,
                    size: 52,
                    photoUrl: user.photoUrl,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(
                          fontWeight: FontWeight.w900,
                          color: foreground,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        user.email,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      const SizedBox(height: 7),
                      const StatusChip('Admin', AppColors.orange),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Edit profile',
                  onPressed: () => push(context, const EditProfileScreen()),
                  icon: const Icon(Icons.edit_outlined),
                ),
              ],
            ),
          ),

          const SizedBox(height: 18),

          _managementHeading(context, 'STORE MANAGEMENT'),

          SettingsTile(
            icon: Icons.category_outlined,
            title: 'Categories & brands',
            onTap: () => push(context, const AdminCategoriesScreen()),
          ),

          SettingsTile(
            icon: Icons.payments_outlined,
            title: 'Payments',
            onTap: () => push(context, const AdminPaymentsScreen()),
          ),

          SettingsTile(
            icon: Icons.account_balance_wallet_outlined,
            title: 'Payment methods',
            onTap: () => push(context, const AdminPaymentMethodsScreen()),
          ),

          SettingsTile(
            icon: Icons.local_offer_outlined,
            title: 'Coupons & promotions',
            onTap: () => push(context, const AdminCouponsScreen()),
          ),

          SettingsTile(
            icon: Icons.warehouse_outlined,
            title: 'Inventory',
            trailing: low > 0
                ? StatusChip('$low low', AppColors.warning)
                : null,
            onTap: () => push(context, const AdminInventoryScreen()),
          ),

          const SizedBox(height: 18),

          _managementHeading(context, 'BUSINESS INSIGHTS'),

          SettingsTile(
            icon: Icons.bar_chart_rounded,
            title: 'Sales reports',
            onTap: () => push(context, const AdminReportsScreen()),
          ),

          SettingsTile(
            icon: Icons.notifications_none_rounded,
            title: 'Notifications',
            trailing: unread > 0
                ? StatusChip('$unread new', AppColors.orange)
                : null,
            onTap: () => push(context, const NotificationsScreen()),
          ),

          const SizedBox(height: 18),

          _managementHeading(context, 'PREFERENCES'),

          SettingsTile(
            icon: Icons.settings_outlined,
            title: 'Admin settings',
            onTap: () => push(context, const AdminSettingsScreen()),
          ),

          const SizedBox(height: 18),

          // ==========================================
          // LOGOUT
          // ==========================================
          SettingsTile(
            icon: Icons.logout_rounded,
            title: 'Log out',
            color: AppColors.danger,
            onTap: () async {
              if (await confirm(
                context,
                'Log out?',
                'You will return to the sign-in screen.',
                action: 'Log out',
              )) {
                if (!context.mounted) return;

                context.read<AuthStore>().logout();

                pushAndClear(context, const LoginScreen());
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _managementHeading(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(5, 0, 5, 9),
      child: Text(
        title,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          fontWeight: FontWeight.w900,
          letterSpacing: 1.2,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}