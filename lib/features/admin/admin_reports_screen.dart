
import 'package:flutter/material.dart' hide Text;
import 'package:provider/provider.dart';

import '../../core/widgets/tr_text.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/format.dart';
import '../../core/widgets/widgets.dart';
import '../../models/order.dart';
import '../../services/catalog_store.dart';
import '../../services/order_store.dart';
import 'admin_charts.dart';

class AdminReportsScreen extends StatefulWidget {
  const AdminReportsScreen({super.key});

  @override
  State<AdminReportsScreen> createState() => _AdminReportsScreenState();
}

class _AdminReportsScreenState extends State<AdminReportsScreen> {
  int _days = 30;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final orders = context.watch<OrderStore>();
    final catalog = context.watch<CatalogStore>();

    final series = orders.lastDays(_days);
    final periodRevenue =
    series.fold<double>(0, (a, b) => a + b.revenue);
    final periodOrders =
    series.fold<int>(0, (a, b) => a + b.orders);

    final top = orders.topSellers().entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    final byStatus = <OrderStatus, int>{};

    for (final o in orders.all) {
      byStatus[o.status] = (byStatus[o.status] ?? 0) + 1;
    }

    Widget kpi(String label, String value, IconData icon) => Expanded(
      child: AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              icon,
              color: AppColors.foreground(
                AppColors.primary,
                theme.brightness,
              ),
              size: 22,
            ),
            const SizedBox(height: 8),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                value,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
            Text(
              label,
              style: theme.textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Sales reports'),
      ),
      body: ResponsiveBody(
        maxWidth: 1040,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 40),
          children: [
            // Period filters
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final d in [7, 14, 30])
                  ChoiceChip(
                    label: Text(
                      'Last $d days',
                      style: TextStyle(
                        color: _days == d
                            ? Colors.white
                            : isDark
                            ? Colors.white
                            : Colors.black,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    selected: _days == d,
                    selectedColor: AppColors.orange,
                    backgroundColor: isDark
                        ? const Color(0xFF252B36)
                        : Colors.white,
                    side: BorderSide(
                      color: _days == d
                          ? AppColors.orange
                          : isDark
                          ? Colors.white24
                          : Colors.black12,
                    ),
                    showCheckmark: false,
                    onSelected: (_) {
                      setState(() => _days = d);
                    },
                  ),
              ],
            ),

            const SizedBox(height: 14),

            Row(
              children: [
                kpi(
                  'Revenue ($_days d)',
                  money(periodRevenue),
                  Icons.attach_money_rounded,
                ),
                const SizedBox(width: 12),
                kpi(
                  'Orders ($_days d)',
                  '$periodOrders',
                  Icons.shopping_bag_outlined,
                ),
              ],
            ),

            const SizedBox(height: 12),

            Row(
              children: [
                kpi(
                  'Avg. order value',
                  money(orders.averageOrderValue),
                  Icons.analytics_outlined,
                ),
                const SizedBox(width: 12),
                kpi(
                  'Refunded',
                  money(orders.refunded),
                  Icons.undo_rounded,
                ),
              ],
            ),

            const SizedBox(height: 18),

            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Daily revenue',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 18),
                  RevenueLineChart(series, height: 220),
                ],
              ),
            ),

            const SizedBox(height: 18),

            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Revenue by category',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 18),
                  CategoryBarChart(orders.revenueByCategory()),
                ],
              ),
            ),

            const SizedBox(height: 18),

            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Orders by status',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 12),

                  for (final s in OrderStatus.values)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 5),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 120,
                            child: Text(s.label),
                          ),
                          Expanded(
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(6),
                              child: LinearProgressIndicator(
                                value: orders.all.isEmpty
                                    ? 0
                                    : (byStatus[s] ?? 0) /
                                    orders.all.length,
                                minHeight: 9,
                                color: s.color,
                                backgroundColor: borderColor(context),
                              ),
                            ),
                          ),
                          SizedBox(
                            width: 34,
                            child: Text(
                              '${byStatus[s] ?? 0}',
                              textAlign: TextAlign.right,
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),

            const SizedBox(height: 18),

            Text(
              'Top products',
              style: theme.textTheme.titleMedium,
            ),

            const SizedBox(height: 10),

            AppCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  for (var i = 0; i < top.take(8).length; i++)
                    if (catalog.byId(top[i].key) case final p?) ...[
                      if (i > 0) const Divider(),
                      ListTile(
                        leading: CircleAvatar(
                          radius: 15,
                          backgroundColor: i == 0
                              ? AppColors.orange
                              : borderColor(context),
                          child: Text(
                            '${i + 1}',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w900,
                              color: i == 0 ? Colors.white : null,
                            ),
                          ),
                        ),
                        title: Text(
                          p.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        subtitle: Text(p.brand),
                        trailing: Text(
                          '${top[i].value} sold · ${money(top[i].value * p.price)}',
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 12.5,
                          ),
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
  }
}
