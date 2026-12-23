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
import '../shell/customer_shell.dart';
import 'order_detail_screen.dart';

class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthStore>().current!;
    final all = context.watch<OrderStore>().forUser(user.id);
    final active = all.where((o) => !o.status.isFinal).toList();
    final done = all.where((o) => o.status.isFinal).toList();
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('My orders'),
          bottom: TabBar(
            labelColor: Theme.of(context).colorScheme.onSurface,
            indicatorColor: AppColors.foreground(
              AppColors.primary,
              Theme.of(context).brightness,
            ),
            unselectedLabelColor: Theme.of(context)
                .colorScheme
                .onSurfaceVariant,
            tabs: [
              Tab(text: 'All (${all.length})'),
              Tab(text: 'Active (${active.length})'),
              Tab(text: 'Completed (${done.length})'),
            ],
          ),
        ),
        body: ResponsiveBody(
          maxWidth: 840,
          child: TabBarView(
            children: [_OrderList(all), _OrderList(active), _OrderList(done)],
          ),
        ),
      ),
    );
  }
}

class _OrderList extends StatelessWidget {
  final List<Order> orders;
  const _OrderList(this.orders);
  @override
  Widget build(BuildContext context) {
    if (orders.isEmpty) {
      return EmptyState(
        icon: Icons.receipt_long_outlined,
        title: 'No orders here',
        message: 'Your orders will appear in this list.',
        action: 'Start shopping',
        onAction: () => CustomerShell.goTo(context, 1),
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.all(20),
      itemCount: orders.length,
      separatorBuilder: (_, _) => const SizedBox(height: 14),
      itemBuilder: (_, i) {
        final o = orders[i];
        return AppCard(
          onTap: () => push(context, OrderDetailScreen(orderId: o.id)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      o.id,
                      style: const TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 15,
                      ),
                    ),
                  ),
                  StatusChip(o.status.label, o.status.color),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                dateTime(o.createdAt),
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  for (final it in o.items.take(4))
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: AppImage(
                        it.image,
                        width: 54,
                        height: 54,
                        radius: BorderRadius.circular(10),
                      ),
                    ),
                  if (o.items.length > 4) Text('+${o.items.length - 4}'),
                  const Spacer(),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        money(o.total),
                        style: const TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 16,
                        ),
                      ),
                      Text(
                        '${o.itemCount} item(s)',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
