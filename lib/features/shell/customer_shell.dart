import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/branding.dart';

import '../../core/utils/l10n.dart';
import '../../core/widgets/widgets.dart';
import '../../services/cart_store.dart';
import '../cart/cart_screen.dart';
import '../home/home_screen.dart';
import '../home/shop_screen.dart';
import '../profile/profile_screen.dart';
import '../profile/wishlist_screen.dart';

class CustomerShell extends StatefulWidget {
  const CustomerShell({super.key});

  /// Switch bottom tab from anywhere (pops back to the shell first).
  static final ValueNotifier<int> tab = ValueNotifier(0);
  static void goTo(BuildContext context, int index) {
    Navigator.of(context).popUntil((r) => r.isFirst);
    tab.value = index;
  }

  @override
  State<CustomerShell> createState() => _CustomerShellState();
}

class _CustomerShellState extends State<CustomerShell> {
  @override
  void initState() {
    super.initState();
    CustomerShell.tab.value = 0;
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartStore>();
    return ValueListenableBuilder<int>(
      valueListenable: CustomerShell.tab,
      builder: (_, index, _) {
        final wide = MediaQuery.sizeOf(context).width >= 900;
        final pages = IndexedStack(
          index: index,
          children: const [
            HomeScreen(),
            ShopScreen(),
            WishlistScreen(),
            CartScreen(),
            ProfileScreen(),
          ],
        );
        return Scaffold(
          body: wide
              ? Row(
                  children: [
                    SafeArea(
                      child: NavigationRail(
                        selectedIndex: index,
                        onDestinationSelected: (i) =>
                            CustomerShell.tab.value = i,
                        labelType: NavigationRailLabelType.all,
                        leading: const Padding(
                          padding: EdgeInsets.symmetric(vertical: 20),
                          child: BrandLogo.symbol(size: 40),
                        ),
                        destinations: [
                          NavigationRailDestination(
                            icon: const Icon(Icons.home_outlined),
                            selectedIcon: const Icon(Icons.home_rounded),
                            label: Text(context.tr('Home')),
                          ),
                          NavigationRailDestination(
                            icon: const Icon(Icons.grid_view_outlined),
                            selectedIcon: const Icon(Icons.grid_view_rounded),
                            label: Text(context.tr('Shop')),
                          ),
                          NavigationRailDestination(
                            icon: CountBadge(
                              count: cart.wishlistIds.length,
                              child: const Icon(Icons.favorite_border_rounded),
                            ),
                            label: Text(context.tr('Wishlist')),
                          ),
                          NavigationRailDestination(
                            icon: CountBadge(
                              count: cart.count,
                              child: const Icon(Icons.shopping_bag_outlined),
                            ),
                            label: Text(context.tr('Cart')),
                          ),
                          NavigationRailDestination(
                            icon: const Icon(Icons.person_outline_rounded),
                            selectedIcon: const Icon(Icons.person_rounded),
                            label: Text(context.tr('Profile')),
                          ),
                        ],
                      ),
                    ),
                    const VerticalDivider(width: 1),
                    Expanded(child: pages),
                  ],
                )
              : pages,
          bottomNavigationBar: wide
              ? null
              : BottomNavigationBar(
                  currentIndex: index,
                  onTap: (i) => CustomerShell.tab.value = i,
                  type: BottomNavigationBarType.fixed,
                  items: [
                    BottomNavigationBarItem(
                      icon: const Icon(Icons.home_outlined),
                      activeIcon: const Icon(Icons.home),
                      label: context.tr('Home'),
                    ),
                    BottomNavigationBarItem(
                      icon: const Icon(Icons.grid_view_outlined),
                      activeIcon: const Icon(Icons.grid_view),
                      label: context.tr('Shop'),
                    ),
                    BottomNavigationBarItem(
                      icon: CountBadge(
                        count: cart.wishlistIds.length,
                        child: const Icon(Icons.favorite_border),
                      ),
                      activeIcon: const Icon(Icons.favorite),
                      label: context.tr('Wishlist'),
                    ),
                    BottomNavigationBarItem(
                      icon: CountBadge(
                        count: cart.count,
                        child: const Icon(Icons.shopping_bag_outlined),
                      ),
                      activeIcon: const Icon(Icons.shopping_bag),
                      label: context.tr('Cart'),
                    ),
                    BottomNavigationBarItem(
                      icon: const Icon(Icons.person_outline),
                      activeIcon: const Icon(Icons.person),
                      label: context.tr('Profile'),
                    ),
                  ],
                ),
        );
      },
    );
  }
}
