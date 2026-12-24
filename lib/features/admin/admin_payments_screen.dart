import 'package:flutter/material.dart' hide Text;

import '../../core/widgets/tr_text.dart';

import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/format.dart';
import '../../core/utils/nav.dart';
import '../../core/widgets/widgets.dart';
import '../../models/order.dart';
import '../../services/order_store.dart';
import 'admin_order_detail_screen.dart';
import '../../core/utils/l10n.dart';

class AdminPaymentsScreen extends StatefulWidget {
  const AdminPaymentsScreen({super.key});
  @override
  State<AdminPaymentsScreen> createState() => _AdminPaymentsScreenState();
}

class _AdminPaymentsScreenState extends State<AdminPaymentsScreen> {
  PaymentStatus? _filter;

  @override
  Widget build(BuildContext context) {
    final store = context.watch<OrderStore>();
    final list = store.all
        .where((o) => _filter == null || o.paymentStatus == _filter)
        .toList();
    Widget kpi(String l, String v, Color c) {
      final foreground = AppColors.foreground(c, Theme.of(context).brightness);
      return Expanded(
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: foreground.withValues(
              alpha: Theme.of(context).brightness == Brightness.dark
                  ? 0.12
                  : 0.08,
            ),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l,
                style: TextStyle(
                  color: foreground,
                  fontWeight: FontWeight.w800,
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                v,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Payments')),
      body: ResponsiveBody(
        maxWidth: 1040,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
              child: Row(
                children: [
                  kpi('Received', money(store.revenue), AppColors.success),
                  const SizedBox(width: 10),
                  kpi(
                    'Pending',
                    money(store.pendingRevenue),
                    AppColors.warning,
                  ),
                  const SizedBox(width: 10),
                  kpi('Refunded', money(store.refunded), AppColors.info),
                ],
              ),
            ),
            SizedBox(
              height:
              56 *
                  MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 2.0),
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                children: [
                  _filterChip('All', null),
                  for (final status in PaymentStatus.values)
                    _filterChip(status.label, status),
                ],
              ),
            ),
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 30),
                itemCount: list.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (_, i) {
                  final o = list[i];
                  return AppCard(
                    onTap: () =>
                        push(context, AdminOrderDetailScreen(orderId: o.id)),
                    child: Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: o.paymentStatus.color.withValues(
                              alpha: 0.12,
                            ),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            o.paymentMethod.icon,
                            color: o.paymentStatus.color,
                            size: 22,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${o.id} · ${o.customerName}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              Text(
                                '${o.paymentMethod.label} · ${dateShort(o.createdAt)}',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              money(o.total),
                              style: const TextStyle(
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            const SizedBox(height: 3),
                            StatusChip(
                              o.paymentStatus.label,
                              o.paymentStatus.color,
                            ),
                          ],
                        ),
                        PopupMenuButton<PaymentStatus>(
                          tooltip: trs('Change payment status'),
                          onSelected: (s) {
                            store.updatePayment(o.id, s);
                            snack(
                              context,
                              '${o.id} payment marked ${s.label.toLowerCase()}',
                            );
                          },
                          itemBuilder: (_) => [
                            for (final s in PaymentStatus.values)
                              if (s != o.paymentStatus)
                                PopupMenuItem(
                                  value: s,
                                  child: Text('Mark ${s.label.toLowerCase()}'),
                                ),
                          ],
                        ),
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

  Widget _filterChip(String label, PaymentStatus? status) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final selected = _filter == status;
    final background = selected
        ? AppColors.primary
        : (isDark ? const Color(0xFF252B36) : Colors.white);

    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(
          label,
          style: TextStyle(
            color: selected || isDark ? Colors.white : Colors.black87,
            fontWeight: FontWeight.w700,
          ),
        ),
        selected: selected,
        onSelected: (_) => setState(() => _filter = status),
        showCheckmark: false,
        color: WidgetStatePropertyAll(background),
        side: BorderSide(
          color: selected ? AppColors.primary : borderColor(context),
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}