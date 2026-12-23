import 'package:flutter/material.dart' hide Text;

import '../../core/widgets/tr_text.dart';

import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/format.dart';
import '../../core/utils/nav.dart';
import '../../core/widgets/widgets.dart';
import '../../models/order.dart';
import '../../services/auth_store.dart';
import '../../services/invoice_service.dart';
import '../../services/order_store.dart';
import 'aba_payment_screen.dart';
import 'invoice_screen.dart';

class PaymentHistoryScreen extends StatelessWidget {
  const PaymentHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthStore>().current;
    final list = user == null
        ? <Order>[]
        : (context.watch<OrderStore>().forUser(user.id)
            ..sort((a, b) => b.createdAt.compareTo(a.createdAt)));
    final accent = AppColors.foreground(
      AppColors.primary,
      Theme.of(context).brightness,
    );
    return Scaffold(
      appBar: AppBar(title: const Text('Payment history')),
      body: ResponsiveBody(
        maxWidth: 840,
        child: list.isEmpty
            ? const EmptyState(
                icon: Icons.receipt_long_outlined,
                title: 'No payments yet',
                message: 'Your transactions and receipts will appear here.',
              )
            : ListView.separated(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
                itemCount: list.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (_, i) {
                  final o = list[i];
                  final hasDoc = InvoiceService.kindFor(o) != null;
                  return AppCard(
                    onTap: () =>
                        push(context, TransactionDetailScreen(orderId: o.id)),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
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
                                    o.id,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  Text(
                                    '${o.paymentMethod.label} · ${dateShort(o.createdAt)}',
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodySmall,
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
                                const SizedBox(height: 4),
                                StatusChip(
                                  o.paymentStatus.label,
                                  o.paymentStatus.color,
                                ),
                              ],
                            ),
                          ],
                        ),
                        if (hasDoc ||
                            (o.paymentMethod.isOnline &&
                                (o.paymentStatus == PaymentStatus.pending ||
                                    o.paymentStatus == PaymentStatus.failed) &&
                                o.status != OrderStatus.cancelled)) ...[
                          const Divider(height: 22),
                          Row(
                            children: [
                              if (hasDoc)
                                TextButton.icon(
                                  onPressed: () => push(
                                    context,
                                    InvoiceScreen(orderId: o.id),
                                  ),
                                  icon: const Icon(
                                    Icons.receipt_long_outlined,
                                    size: 18,
                                  ),
                                  label: Text(
                                    o.paymentStatus == PaymentStatus.pending
                                        ? 'View confirmation'
                                        : 'View receipt',
                                  ),
                                ),
                              const Spacer(),
                              if (o.paymentMethod == PaymentMethod.aba &&
                                  (o.paymentStatus == PaymentStatus.pending ||
                                      o.paymentStatus ==
                                          PaymentStatus.failed) &&
                                  o.status != OrderStatus.cancelled)
                                TextButton.icon(
                                  onPressed: () => push(
                                    context,
                                    AbaPaymentScreen(orderId: o.id),
                                  ),
                                  icon: Icon(
                                    Icons.payments_outlined,
                                    size: 18,
                                    color: accent,
                                  ),
                                  label: Text(
                                    'Pay now',
                                    style: TextStyle(color: accent),
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  );
                },
              ),
      ),
    );
  }
}

class TransactionDetailScreen extends StatelessWidget {
  final String orderId;
  const TransactionDetailScreen({super.key, required this.orderId});

  @override
  Widget build(BuildContext context) {
    final o = context.watch<OrderStore>().byId(orderId);
    if (o == null) {
      return Scaffold(
        appBar: AppBar(),
        body: ResponsiveBody(
          maxWidth: 840,
          child: const EmptyState(
            icon: Icons.receipt_long_outlined,
            title: 'Not found',
            message: '',
          ),
        ),
      );
    }
    final hasDoc = InvoiceService.kindFor(o) != null;
    return Scaffold(
      appBar: AppBar(title: const Text('Transaction')),
      body: ResponsiveBody(
        maxWidth: 840,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
          children: [
            Center(
              child: Column(
                children: [
                  Container(
                    width: 76,
                    height: 76,
                    decoration: BoxDecoration(
                      color: o.paymentStatus.color.withValues(alpha: 0.14),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      o.paymentMethod.icon,
                      color: o.paymentStatus.color,
                      size: 34,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    money(o.total),
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 6),
                  StatusChip(o.paymentStatus.label, o.paymentStatus.color),
                ],
              ),
            ),
            const SizedBox(height: 22),
            AppCard(
              child: Column(
                children: [
                  SummaryRow('Order', o.id),
                  SummaryRow('Method', o.paymentMethod.label),
                  SummaryRow('Transaction ref', o.paymentRef ?? '—'),
                  SummaryRow('Invoice no.', o.invoiceNo ?? '—'),
                  SummaryRow('Ordered', dateTime(o.createdAt)),
                  SummaryRow(
                    'Paid at',
                    o.paidAt != null ? dateTime(o.paidAt!) : '—',
                  ),
                  if (o.paymentStatus == PaymentStatus.paid ||
                      o.paymentStatus == PaymentStatus.refunded)
                    SummaryRow(
                      'Mode',
                      o.simulated
                          ? 'Demo / test payment'
                          : 'Verified by gateway',
                    ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            if (hasDoc)
              PrimaryButton(
                o.paymentStatus == PaymentStatus.pending ||
                        o.paymentStatus == PaymentStatus.processing
                    ? 'View payment confirmation'
                    : 'View receipt',
                icon: Icons.receipt_long_outlined,
                onPressed: () => push(context, InvoiceScreen(orderId: o.id)),
              ),
          ],
        ),
      ),
    );
  }
}
