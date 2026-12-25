import 'package:flutter/material.dart' hide Text;

import '../../core/widgets/tr_text.dart';

import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/format.dart';
import '../../core/utils/nav.dart';
import '../../core/widgets/widgets.dart';
import '../../models/order.dart';
import '../../services/order_store.dart';
import '../orders/order_detail_screen.dart';
import '../../core/utils/l10n.dart';

class AdminOrderDetailScreen extends StatelessWidget {
  final String orderId;
  const AdminOrderDetailScreen({super.key, required this.orderId});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<OrderStore>();
    final o = store.byId(orderId);
    if (o == null) {
      return Scaffold(
        appBar: AppBar(),
        body: ResponsiveBody(
          maxWidth: 1040,
          child: const EmptyState(
            icon: Icons.receipt_long_outlined,
            title: 'Order not found',
            message: '',
          ),
        ),
      );
    }
    final idx = OrderStore.flow.indexOf(o.status);
    final next = idx >= 0 && idx < OrderStore.flow.length - 1
        ? OrderStore.flow[idx + 1]
        : null;
    return Scaffold(
      appBar: AppBar(title: Text(o.id)),
      body: ResponsiveBody(
        maxWidth: 1040,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
          children: [
            // Chips wrap to a new line on narrow screens.
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                StatusChip(o.status.label, o.status.color),
                StatusChip(
                  'Payment ${o.paymentStatus.label.toLowerCase()}',
                  o.paymentStatus.color,
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              dateTime(o.createdAt),
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 18),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Update order',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<OrderStatus>(
                    // Rebuilds the field when the status changes elsewhere.
                    key: ValueKey(o.status),
                    isExpanded: true,
                    initialValue: o.status,
                    decoration: InputDecoration(labelText: trs('Order status')),
                    items: [
                      for (final s in OrderStatus.values)
                        DropdownMenuItem(value: s, child: Text(s.label)),
                    ],
                    onChanged: (s) async {
                      if (s == null || s == o.status) return;
                      if (s == OrderStatus.cancelled &&
                          !await confirm(
                            context,
                            'Cancel order?',
                            'Stock will be restored${o.paymentStatus == PaymentStatus.paid ? ' and payment marked refunded' : ''}.',
                            action: 'Cancel order',
                            danger: true,
                          )) {
                        return;
                      }
                      store.updateStatus(o.id, s);
                      if (context.mounted) {
                        snack(context, 'Status set to ${s.label}');
                      }
                    },
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<PaymentStatus>(
                    key: ValueKey(o.paymentStatus),
                    isExpanded: true,
                    initialValue: o.paymentStatus,
                    decoration: InputDecoration(
                      labelText: trs('Payment status'),
                    ),
                    items: [
                      for (final s in PaymentStatus.values)
                        DropdownMenuItem(value: s, child: Text(s.label)),
                    ],
                    onChanged: (s) {
                      if (s == null || s == o.paymentStatus) return;
                      store.updatePayment(o.id, s);
                      snack(context, 'Payment marked ${s.label.toLowerCase()}');
                    },
                  ),
                  if (next != null && o.status != OrderStatus.cancelled) ...[
                    const SizedBox(height: 14),
                    PrimaryButton(
                      'Advance to "${next.label}"',
                      icon: Icons.arrow_forward_rounded,
                      accent: true,
                      onPressed: () {
                        store.updateStatus(o.id, next);
                        snack(context, 'Order is now ${next.label}');
                      },
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 22),
            Text('Customer', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 10),
            AppCard(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AvatarCircle(
                    o.customerName.isEmpty
                        ? '?'
                        : o.customerName[0].toUpperCase(),
                    size: 44,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          o.customerName,
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                        Text(o.address.phone),
                        Text(
                          o.address.full,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        Text(
                          '${o.deliveryMethod.label} · ${o.paymentMethod.label}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            Text('Items', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 10),
            AppCard(
              child: Column(
                children: [
                  for (final it in o.items)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Row(
                        children: [
                          AppImage(
                            it.image,
                            width: 52,
                            height: 52,
                            radius: BorderRadius.circular(10),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  it.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text(
                                  '${it.colorName} · ${it.size} · x${it.qty}',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            money(it.total),
                            style: const TextStyle(fontWeight: FontWeight.w800),
                          ),
                        ],
                      ),
                    ),
                  const Divider(),
                  SummaryRow('Subtotal', money(o.subtotal)),
                  if (o.discount > 0)
                    SummaryRow(
                      'Discount ${o.couponCode ?? ''}',
                      '-${money(o.discount)}',
                      color: AppColors.success,
                    ),
                  SummaryRow(
                    'Delivery',
                    o.deliveryFee == 0 ? 'Free' : money(o.deliveryFee),
                  ),
                  const Divider(height: 20),
                  SummaryRow('Total', money(o.total), bold: true),
                ],
              ),
            ),
            const SizedBox(height: 22),
            Text('Timeline', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 10),
            AppCard(child: OrderTimeline(o)),
          ],
        ),
      ),
    );
  }
}