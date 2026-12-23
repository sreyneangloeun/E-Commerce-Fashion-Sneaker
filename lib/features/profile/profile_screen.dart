import 'package:flutter/material.dart' hide Text;

import '../../core/widgets/tr_text.dart';
import '../../core/branding.dart';
import '../payments/payment_history_screen.dart';

import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/format.dart';
import '../../core/utils/l10n.dart';
import '../../core/utils/nav.dart';
import '../../core/widgets/widgets.dart';
import '../../models/order.dart';
import '../../services/auth_store.dart';
import '../../services/cart_store.dart';
import '../../services/order_store.dart';
import '../auth/login_screen.dart';
import '../checkout/address_screens.dart';
import '../orders/orders_screen.dart';
import '../shell/customer_shell.dart';
import 'edit_profile_screen.dart';
import 'notifications_screen.dart';
import 'settings_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthStore>().current;
    if (user == null) return const SizedBox.shrink();
    final orders = context.watch<OrderStore>();
    final mine = orders.forUser(user.id);
    final unread = orders.unreadFor(user.id);
    final wish = context.watch<CartStore>().wishlistIds.length;
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('Profile'))),
      body: ResponsiveBody(
        maxWidth: 920,
        child: ListView(
          padding: const EdgeInsets.only(bottom: 30),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
              child: AppCard(
                onTap: () => push(context, const EditProfileScreen()),
                child: Row(
                  children: [
                    AvatarCircle(
                      user.initials,
                      size: 64,
                      photoUrl: user.photoUrl,
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            user.name,
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          Text(
                            user.email,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                          if (user.phone.isNotEmpty)
                            Text(
                              user.phone,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.edit_outlined,
                      size: 20,
                      color: AppColors.gray400,
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
              child: Row(
                children: [
                  _stat(context, '${mine.length}', 'Orders'),
                  const SizedBox(width: 12),
                  _stat(context, '$wish', 'Wishlist'),
                  const SizedBox(width: 12),
                  _stat(context, moneyShort(orders.spentBy(user.id)), 'Spent'),
                ],
              ),
            ),
            const SizedBox(height: 8),
            SettingsTile(
              icon: Icons.receipt_long_outlined,
              title: context.tr('My orders'),
              subtitle: '${mine.where((o) => !o.status.isFinal).length} active',
              onTap: () => push(context, const OrdersScreen()),
            ),
            SettingsTile(
              icon: Icons.payments_outlined,
              title: 'Payment history',
              subtitle: 'Transactions & receipts',
              onTap: () => push(context, const PaymentHistoryScreen()),
            ),
            SettingsTile(
              icon: Icons.favorite_border_rounded,
              title: context.tr('Wishlist'),
              onTap: () => CustomerShell.goTo(context, 2),
            ),
            SettingsTile(
              icon: Icons.location_on_outlined,
              title: context.tr('Addresses'),
              subtitle: '${user.addresses.length} saved',
              onTap: () => push(context, const AddressListScreen()),
            ),
            SettingsTile(
              icon: Icons.notifications_none_rounded,
              title: context.tr('Notifications'),
              trailing: unread > 0
                  ? StatusChip('$unread new', AppColors.orange)
                  : null,
              onTap: () => push(context, const NotificationsScreen()),
            ),
            SettingsTile(
              icon: Icons.settings_outlined,
              title: context.tr('Settings'),
              onTap: () => push(context, const SettingsScreen()),
            ),
            SettingsTile(
              icon: Icons.help_outline_rounded,
              title: 'Help & support',
              subtitle: 'support@ecommercefashion.example',
              onTap: () => showDialog(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text('Help & support'),
                  content: const Text(
                    'Email support@ecommercefashion.example or call +855 23 000 000.\nOpen daily 9:00 – 20:00.',
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(ctx),
                      child: const Text('Close'),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            SettingsTile(
              icon: Icons.logout_rounded,
              title: context.tr('Log out'),
              color: AppColors.danger,
              onTap: () async {
                if (await confirm(
                  context,
                  'Log out?',
                  'You can sign back in at any time.',
                  action: 'Log out',
                )) {
                  if (!context.mounted) return;
                  context.read<AuthStore>().logout();
                  pushAndClear(context, const LoginScreen());
                }
              },
            ),
            const SizedBox(height: 26),
            const Center(child: BrandLogo.lockup(height: 34)),
          ],
        ),
      ),
    );
  }

  Widget _stat(BuildContext c, String v, String l) => Expanded(
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        color: cardColor(c),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor(c)),
      ),
      child: Column(
        children: [
          Text(
            v,
            style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w900),
          ),
          Text(l, style: Theme.of(c).textTheme.bodySmall),
        ],
      ),
    ),
  );
}
