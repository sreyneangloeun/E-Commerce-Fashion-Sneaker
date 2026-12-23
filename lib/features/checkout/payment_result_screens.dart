import 'package:flutter/material.dart' hide Text;

import '../../core/widgets/tr_text.dart';

import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/format.dart';
import '../../core/utils/nav.dart';
import '../../core/widgets/widgets.dart';
import '../../models/order.dart';
import '../../services/cart_store.dart';
import '../../services/order_store.dart';
import '../orders/order_detail_screen.dart';
import '../shell/customer_shell.dart';
import '../../services/invoice_service.dart';
import '../payments/invoice_screen.dart';
import 'payment_screen.dart';

class PaymentSuccessScreen extends StatefulWidget {
  final String orderId;
  const PaymentSuccessScreen({super.key, required this.orderId});
  @override
  State<PaymentSuccessScreen> createState() => _PaymentSuccessScreenState();
}

class _PaymentSuccessScreenState extends State<PaymentSuccessScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 700),
  )..forward();
  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final order = context.watch<OrderStore>().byId(widget.orderId);
    final cod = order?.paymentMethod == PaymentMethod.cod;
    final successAccent = AppColors.foreground(
      AppColors.success,
      Theme.of(context).brightness,
    );
    return PopScope(
      canPop: false,
      child: Scaffold(
        body: ResponsiveBody(
          maxWidth: 840,
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: Column(
                children: [
                  const Spacer(),
                  ScaleTransition(
                    scale: CurvedAnimation(
                      parent: _c,
                      curve: Curves.elasticOut,
                    ),
                    child: Container(
                      width: 120,
                      height: 120,
                      decoration: BoxDecoration(
                        color: successAccent.withValues(alpha: 0.12),
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Container(
                          width: 84,
                          height: 84,
                          decoration: const BoxDecoration(
                            color: AppColors.success,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.check_rounded,
                            color: Colors.white,
                            size: 54,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 28),
                  Text(
                    cod ? 'Order placed!' : 'Payment successful!',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    cod
                        ? 'Your order is confirmed. Please prepare the cash on delivery.'
                        : 'Thank you for your purchase. We are preparing your order.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 26),
                  if (order != null)
                    AppCard(
                      child: Column(
                        children: [
                          SummaryRow('Order number', order.id),
                          SummaryRow('Items', '${order.itemCount}'),
                          SummaryRow('Payment', order.paymentMethod.label),
                          SummaryRow('Delivery', order.deliveryMethod.eta),
                          const Divider(height: 20),
                          SummaryRow('Total', money(order.total), bold: true),
                        ],
                      ),
                    ),
                  const Spacer(),
                  PrimaryButton(
                    'Track order',
                    accent: true,
                    onPressed: () {
                      final nav = Navigator.of(context);
                      nav.pushAndRemoveUntil(
                        MaterialPageRoute(
                          builder: (_) => const CustomerShell(),
                        ),
                        (_) => false,
                      );
                      nav.push(
                        MaterialPageRoute(
                          builder: (_) =>
                              OrderDetailScreen(orderId: widget.orderId),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 12),
                  if (order != null &&
                      InvoiceService.kindFor(order) != null) ...[
                    OutlinedButton.icon(
                      onPressed: () =>
                          push(context, InvoiceScreen(orderId: order.id)),
                      icon: const Icon(Icons.receipt_long_outlined, size: 18),
                      label: Text(
                        order.paymentStatus == PaymentStatus.paid
                            ? 'View invoice'
                            : 'View order confirmation',
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  OutlinedButton(
                    onPressed: () =>
                        pushAndClear(context, const CustomerShell()),
                    child: const Text('Continue shopping'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class PaymentFailedScreen extends StatelessWidget {
  final CheckoutDraft draft;
  final String reason;
  const PaymentFailedScreen({
    super.key,
    required this.draft,
    required this.reason,
  });

  @override
  Widget build(BuildContext context) {
    final dangerAccent = Theme.of(context).brightness == Brightness.dark
        ? const Color(0xFFDC2626)
        : AppColors.danger;
    return Scaffold(
      body: ResponsiveBody(
        maxWidth: 840,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              children: [
                const Spacer(),
                Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    color: dangerAccent.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Container(
                      width: 84,
                      height: 84,
                      decoration: BoxDecoration(
                        color: dangerAccent,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.close_rounded,
                        color: Colors.white,
                        size: 54,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 28),
                Text(
                  'Payment failed',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 10),
                Text(
                  reason,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 6),
                Text(
                  'You have not been charged and your cart is still saved.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const Spacer(),
                PrimaryButton(
                  'Try again',
                  accent: true,
                  onPressed: () =>
                      pushReplace(context, PaymentScreen(draft: draft)),
                ),
                const SizedBox(height: 12),
                OutlinedButton(
                  onPressed: () => CustomerShell.goTo(context, 3),
                  child: const Text('Back to cart'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
