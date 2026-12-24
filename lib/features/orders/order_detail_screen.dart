import 'package:flutter/material.dart' hide Text;

import '../../core/widgets/tr_text.dart';
import '../../services/invoice_service.dart';
import '../payments/aba_payment_screen.dart';
import '../payments/invoice_screen.dart';

import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/format.dart';
import '../../core/utils/nav.dart';
import '../../core/widgets/widgets.dart';
import '../../models/order.dart';
import '../../services/cart_store.dart';
import '../../services/catalog_store.dart';
import '../../services/order_store.dart';
import '../product/product_detail_screen.dart';
import '../shell/customer_shell.dart';

/// Tracking timeline reused by customer and admin order screens.
class OrderTimeline extends StatelessWidget {
  final Order order;
  const OrderTimeline(this.order, {super.key});
  @override
  Widget build(BuildContext context) {
    final accent = AppColors.foreground(
      AppColors.primary,
      Theme.of(context).brightness,
    );
    if (order.status == OrderStatus.cancelled) {
      return Row(
        children: [
          Icon(
            Icons.cancel_rounded,
            color: AppColors.foreground(
              AppColors.danger,
              Theme.of(context).brightness,
            ),
            size: 30,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Order cancelled',
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
                Text(
                  dateTime(
                    order.timeline[OrderStatus.cancelled] ?? order.createdAt,
                  ),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ],
      );
    }
    final steps = OrderStore.flow;
    final cur = steps.indexOf(order.status);
    return Column(
      children: [
        for (var i = 0; i < steps.length; i++)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Column(
                  children: [
                    Container(
                      width: 26,
                      height: 26,
                      decoration: BoxDecoration(
                        color: i <= cur
                            ? AppColors.primary
                            : Colors.transparent,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: i <= cur
                              ? AppColors.foreground(
                                  AppColors.primary,
                                  Theme.of(context).brightness,
                                )
                              : borderColor(context),
                          width: 2,
                        ),
                      ),
                      child: i <= cur
                          ? const Icon(
                              Icons.check_rounded,
                              size: 16,
                              color: Colors.white,
                            )
                          : null,
                    ),
                    if (i < steps.length - 1)
                      Expanded(
                        child: Container(
                          width: 2,
                          color: i < cur ? accent : borderColor(context),
                        ),
                      ),
                  ],
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          steps[i].label,
                          style: TextStyle(
                            fontWeight: i <= cur
                                ? FontWeight.w800
                                : FontWeight.w500,
                            color: i <= cur
                                ? null
                                : Theme.of(context)
                                      .colorScheme
                                      .onSurfaceVariant,
                          ),
                        ),
                        if (order.timeline[steps[i]] != null)
                          Text(
                            dateTime(order.timeline[steps[i]]!),
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class OrderDetailScreen extends StatelessWidget {
  final String orderId;
  const OrderDetailScreen({super.key, required this.orderId});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<OrderStore>();
    final o = store.byId(orderId);
    if (o == null) {
      return Scaffold(
        appBar: AppBar(),
        body: ResponsiveBody(
          maxWidth: 840,
          child: const EmptyState(
            icon: Icons.receipt_long_outlined,
            title: 'Order not found',
            message: '',
          ),
        ),
      );
    }
    return Scaffold(
      appBar: AppBar(title: Text(o.id)),
      body: ResponsiveBody(
        maxWidth: 840,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
          children: [
            Row(
              children: [
                StatusChip(o.status.label, o.status.color),
                const SizedBox(width: 8),
                StatusChip(
                  'Payment ${o.paymentStatus.label.toLowerCase()}',
                  o.paymentStatus.color,
                ),
                const Spacer(),
                Text(
                  dateShort(o.createdAt),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
            const SizedBox(height: 20),
            Text(
              'Order tracking',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 14),
            AppCard(child: OrderTimeline(o)),
            const SizedBox(height: 22),
            Text('Items', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            for (final it in o.items)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: AppCard(
                  padding: const EdgeInsets.all(10),
                  onTap: () => push(
                    context,
                    ProductDetailScreen(productId: it.productId),
                  ),
                  child: Row(
                    children: [
                      AppImage(
                        it.image,
                        width: 66,
                        height: 66,
                        radius: BorderRadius.circular(12),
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
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            Text(
                              '${it.colorName} · ${it.size} · x${it.qty}',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                            if (o.status == OrderStatus.delivered)
                              Text(
                                'Tap to write a review',
                                style: TextStyle(
                                  color: AppColors.foreground(
                                    AppColors.primary,
                                    Theme.of(context).brightness,
                                  ),
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                          ],
                        ),
                      ),
                      Text(
                        money(it.total),
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 14),
            Text('Delivery', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            AppCard(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.location_on_outlined,
                    color: AppColors.foreground(
                      AppColors.primary,
                      Theme.of(context).brightness,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          o.address.name,
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                        Text(o.address.full),
                        Text(
                          o.address.phone,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '${o.deliveryMethod.label} · ${o.deliveryMethod.eta}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            Text(
              'Payment summary',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            AppCard(
              child: Column(
                children: [
                  SummaryRow('Payment method', o.paymentMethod.label),
                  SummaryRow('Subtotal', money(o.subtotal)),
                  if (o.discount > 0)
                    SummaryRow(
                      'Discount${o.couponCode != null ? ' (${o.couponCode})' : ''}',
                      '-${money(o.discount)}',
                      color: AppColors.foreground(
                        AppColors.success,
                        Theme.of(context).brightness,
                      ),
                    ),
                  SummaryRow(
                    'Delivery',
                    o.deliveryFee == 0 ? 'Free' : money(o.deliveryFee),
                  ),
                  const Divider(height: 22),
                  SummaryRow('Total', money(o.total), bold: true),
                ],
              ),
            ),
            const SizedBox(height: 18),
            if (InvoiceService.kindFor(o) != null)
              PrimaryButton(
                InvoiceService.kindFor(o) == InvoiceKind.pending
                    ? 'View payment confirmation'
                    : 'Download invoice',
                icon: Icons.picture_as_pdf_outlined,
                onPressed: () => push(context, InvoiceScreen(orderId: o.id)),
              ),
            if (o.paymentMethod == PaymentMethod.aba &&
                (o.paymentStatus == PaymentStatus.pending ||
                    o.paymentStatus == PaymentStatus.failed) &&
                o.status != OrderStatus.cancelled) ...[
              const SizedBox(height: 12),
              PrimaryButton(
                'Pay now with ABA',
                accent: true,
                icon: Icons.payments_outlined,
                onPressed: () => push(context, AbaPaymentScreen(orderId: o.id)),
              ),
            ],
            const SizedBox(height: 24),
            if (store.canCancel(o))
              OutlinedButton.icon(
                onPressed: () async {
                  if (await confirm(
                    context,
                    'Cancel order?',
                    'Items will be returned to stock${o.paymentStatus == PaymentStatus.paid ? ' and your payment refunded' : ''}.',
                    action: 'Cancel order',
                    danger: true,
                  )) {
                    store.updateStatus(o.id, OrderStatus.cancelled);
                    if (context.mounted) snack(context, 'Order cancelled');
                  }
                },
                icon: Icon(
                  Icons.close_rounded,
                  color: AppColors.foreground(
                    AppColors.danger,
                    Theme.of(context).brightness,
                  ),
                ),
                label: Text(
                  'Cancel order',
                  style: TextStyle(
                    color: AppColors.foreground(
                      AppColors.danger,
                      Theme.of(context).brightness,
                    ),
                  ),
                ),
              ),
            if (o.status.isFinal) ...[
              const SizedBox(height: 12),
              PrimaryButton(
                'Buy again',
                icon: Icons.replay_rounded,
                onPressed: () {
                  final cart = context.read<CartStore>();
                  final catalog = context.read<CatalogStore>();
                  var added = 0;
                  for (final it in o.items) {
                    final p = catalog.byId(it.productId);
                    if (p != null &&
                        p.active &&
                        cart.add(
                              p,
                              size: it.size,
                              colorName: it.colorName,
                              qty: it.qty,
                            ) ==
                            null) {
                      added++;
                    }
                  }
                  snack(
                    context,
                    added > 0
                        ? '$added item(s) added to your cart'
                        : 'Items are unavailable',
                    error: added == 0,
                  );
                  if (added > 0) CustomerShell.goTo(context, 3);
                },
              ),
            ],
          ],
        ),
      ),
    );
  }
}
