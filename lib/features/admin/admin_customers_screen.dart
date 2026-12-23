import 'package:flutter/material.dart' hide Text;

import '../../core/widgets/tr_text.dart';

import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/format.dart';
import '../../core/utils/nav.dart';
import '../../core/widgets/widgets.dart';
import '../../models/order.dart';
import '../../services/auth_store.dart';
import '../../services/order_store.dart';
import 'admin_order_detail_screen.dart';
import '../../core/utils/l10n.dart';

class AdminCustomersScreen extends StatefulWidget {
  const AdminCustomersScreen({super.key});
  @override
  State<AdminCustomersScreen> createState() => _AdminCustomersScreenState();
}

class _AdminCustomersScreenState extends State<AdminCustomersScreen> {
  String _q = '';
  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthStore>();
    final orders = context.watch<OrderStore>();
    final q = _q.toLowerCase();
    final list = auth.customers
        .where(
          (u) => q.isEmpty || '${u.name} ${u.email}'.toLowerCase().contains(q),
        )
        .toList();
    return Scaffold(
      appBar: AppBar(
        title: Text('Customers (${auth.customers.length})'),
        centerTitle: false,
      ),
      body: ResponsiveBody(
        maxWidth: 1040,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 10),
              child: TextField(
                onChanged: (v) => setState(() => _q = v),
                decoration: InputDecoration(
                  hintText: trs('Search name or email'),
                  prefixIcon: Icon(Icons.search_rounded),
                ),
              ),
            ),
            Expanded(
              child: list.isEmpty
                  ? const EmptyState(
                      icon: Icons.people_outline,
                      title: 'No customers',
                      message: 'Nobody matches your search.',
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 30),
                      itemCount: list.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (_, i) {
                        final u = list[i];
                        return AppCard(
                          onTap: () => push(
                            context,
                            AdminCustomerDetailScreen(userId: u.id),
                          ),
                          child: Row(
                            children: [
                              AvatarCircle(
                                u.initials,
                                size: 48,
                                photoUrl: u.photoUrl,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      u.name,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    Text(
                                      u.email,
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall,
                                    ),
                                    Text(
                                      '${orders.ordersBy(u.id)} orders · ${money(orders.spentBy(u.id))} spent',
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall,
                                    ),
                                  ],
                                ),
                              ),
                              if (u.blocked)
                                const StatusChip('Suspended', AppColors.danger),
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
}

class AdminCustomerDetailScreen extends StatelessWidget {
  final String userId;
  const AdminCustomerDetailScreen({super.key, required this.userId});
  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthStore>();
    final orders = context.watch<OrderStore>();
    final u = auth.users.where((x) => x.id == userId).firstOrNull;
    if (u == null) {
      return Scaffold(
        appBar: AppBar(),
        body: ResponsiveBody(
          maxWidth: 1040,
          child: const EmptyState(
            icon: Icons.person_off_outlined,
            title: 'Customer removed',
            message: '',
          ),
        ),
      );
    }
    final mine = orders.forUser(u.id);
    final accent = AppColors.foreground(
      AppColors.primary,
      Theme.of(context).brightness,
    );
    final errorAccent = AppColors.foreground(
      AppColors.danger,
      Theme.of(context).brightness,
    );
    return Scaffold(
      appBar: AppBar(title: const Text('Customer')),
      body: ResponsiveBody(
        maxWidth: 1040,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
          children: [
            Center(
              child: AvatarCircle(u.initials, size: 84, photoUrl: u.photoUrl),
            ),
            const SizedBox(height: 14),
            Center(
              child: Text(
                u.name,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
            ),
            Center(
              child: Text(
                u.email,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
            if (u.phone.isNotEmpty)
              Center(
                child: Text(
                  u.phone,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            const SizedBox(height: 10),
            Center(
              child: StatusChip(
                u.blocked ? 'Suspended' : 'Active',
                u.blocked ? AppColors.danger : AppColors.success,
              ),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                for (final s in [
                  ('Orders', '${mine.length}'),
                  ('Spent', money(orders.spentBy(u.id))),
                  ('Joined', dateShort(u.createdAt)),
                ])
                  Expanded(
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      decoration: BoxDecoration(
                        color: cardColor(context),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: borderColor(context)),
                      ),
                      child: Column(
                        children: [
                          FittedBox(
                            child: Text(
                              s.$2,
                              style: const TextStyle(
                                fontWeight: FontWeight.w900,
                                fontSize: 16,
                              ),
                            ),
                          ),
                          Text(
                            s.$1,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            Text('Addresses', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            if (u.addresses.isEmpty) const Text('No saved addresses.'),
            for (final a in u.addresses)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(Icons.location_on_outlined, color: accent),
                title: Text(a.label),
                subtitle: Text(a.full),
              ),
            const SizedBox(height: 14),
            Text(
              'Order history',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            if (mine.isEmpty) const Text('No orders yet.'),
            for (final o in mine)
              ListTile(
                contentPadding: EdgeInsets.zero,
                onTap: () =>
                    push(context, AdminOrderDetailScreen(orderId: o.id)),
                title: Text(
                  o.id,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
                subtitle: Text(dateShort(o.createdAt)),
                trailing: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      money(o.total),
                      style: const TextStyle(fontWeight: FontWeight.w900),
                    ),
                    StatusChip(o.status.label, o.status.color),
                  ],
                ),
              ),
            const SizedBox(height: 22),
            OutlinedButton.icon(
              onPressed: () {
                auth.setBlocked(u.id, !u.blocked);
                snack(
                  context,
                  u.blocked ? '${u.name} reactivated' : '${u.name} suspended',
                );
              },
              icon: Icon(
                u.blocked ? Icons.lock_open_rounded : Icons.block_rounded,
              ),
              label: Text(u.blocked ? 'Reactivate account' : 'Suspend account'),
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: () async {
                if (await confirm(
                  context,
                  'Delete customer?',
                  '${u.name} will be permanently removed. Their orders stay in the order history.',
                  action: 'Delete',
                  danger: true,
                )) {
                  auth.deleteCustomer(u.id);
                  if (context.mounted) {
                    Navigator.pop(context);
                    snack(context, 'Customer deleted');
                  }
                }
              },
              icon: Icon(Icons.delete_outline, color: errorAccent),
              label: Text(
                'Delete customer',
                style: TextStyle(color: errorAccent),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
