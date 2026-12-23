import 'dart:async';

import 'package:flutter/material.dart' hide Text;

import '../../core/widgets/tr_text.dart';
import '../../core/branding.dart';

import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/config.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/format.dart';
import '../../core/utils/nav.dart';
import '../../core/widgets/widgets.dart';
import '../../models/order.dart';
import '../../services/auth_store.dart';
import '../../services/order_store.dart';
import '../../services/payment_gateway.dart';
import '../checkout/payment_result_screens.dart';
import '../shell/customer_shell.dart';

/// ABA Bank payment for an already-created (pending) order.
///
/// * With a configured backend (`--dart-define=PAYMENT_BACKEND_URL=...`) the
///   screen creates a PayWay sandbox transaction through YOUR server, shows the
///   QR / checkout link and polls the server for the verified result.
/// * Without a backend it cannot talk to ABA. It then offers a clearly-labelled
///   local DEMO simulation — never presented as a real ABA payment.
class AbaPaymentScreen extends StatefulWidget {
  final String orderId;
  const AbaPaymentScreen({super.key, required this.orderId});
  @override
  State<AbaPaymentScreen> createState() => _AbaPaymentScreenState();
}

enum _Phase { creating, waiting, error, demo }

class _AbaPaymentScreenState extends State<AbaPaymentScreen> {
  final _gateway = AbaBackendGateway();
  _Phase _phase = AppConfig.abaBackendConfigured
      ? _Phase.creating
      : _Phase.demo;
  GatewaySession? _session;
  String? _error;
  String? _pollWarning;
  Timer? _timer;
  bool _busy = false;
  bool _done = false;

  Order? get _order => context.read<OrderStore>().byId(widget.orderId);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final o = _order;
      if (o == null) return;
      final store = context.read<OrderStore>();
      if (o.paymentStatus == PaymentStatus.failed) {
        store.updatePayment(o.id, PaymentStatus.pending);
      }
      if (AppConfig.abaBackendConfigured) _start();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _start() async {
    final o = _order;
    if (o == null) return;
    setState(() {
      _phase = _Phase.creating;
      _error = null;
    });
    try {
      final email = context.read<AuthStore>().current?.email ?? '';
      final s = await _gateway.create(
        orderId: o.id,
        amount: o.total,
        customerName: o.customerName,
        customerEmail: email,
      );
      if (!mounted) return;
      context.read<OrderStore>().updatePayment(
        o.id,
        PaymentStatus.processing,
        ref: s.tranId,
        simulated: false,
      );
      setState(() {
        _session = s;
        _phase = _Phase.waiting;
      });
      _timer?.cancel();
      _timer = Timer.periodic(const Duration(seconds: 3), (_) => _poll());
    } on GatewayException catch (e) {
      if (!mounted) return;
      setState(() {
        _phase = _Phase.error;
        _error = e.message;
      });
    }
  }

  Future<void> _poll() async {
    final s = _session;
    if (s == null || _done) return;
    try {
      final st = await _gateway.status(s.tranId);
      if (!mounted || _done) return;
      if (_pollWarning != null) setState(() => _pollWarning = null);
      switch (st) {
        case GatewayState.paid:
          _finish(PaymentStatus.paid, ref: s.tranId, simulated: false);
        case GatewayState.failed:
          _finish(
            PaymentStatus.failed,
            reason: 'ABA did not confirm this payment.',
          );
        case GatewayState.cancelled:
          _finish(
            PaymentStatus.cancelled,
            reason: 'The payment was cancelled.',
          );
        case GatewayState.pending || GatewayState.processing:
          break;
      }
    } on GatewayException catch (e) {
      if (mounted) setState(() => _pollWarning = '${e.message} Retrying…');
    }
  }

  void _finish(
    PaymentStatus st, {
    String? ref,
    bool simulated = false,
    String reason = '',
  }) {
    if (_done) return;
    _done = true;
    _timer?.cancel();
    final store = context.read<OrderStore>();
    store.updatePayment(widget.orderId, st, ref: ref, simulated: simulated);
    if (st == PaymentStatus.paid) {
      pushAndClear(context, PaymentSuccessScreen(orderId: widget.orderId));
    } else {
      pushReplace(
        context,
        OrderPaymentFailedScreen(orderId: widget.orderId, reason: reason),
      );
    }
  }

  Future<void> _demo(bool succeed) async {
    setState(() => _busy = true);
    await Future.delayed(const Duration(milliseconds: 1800));
    if (!mounted) return;
    _finish(
      succeed ? PaymentStatus.paid : PaymentStatus.failed,
      simulated: true,
      reason: 'Demo simulation: payment declined.',
    );
  }

  Future<void> _cancelOrder() async {
    final o = _order;
    if (o == null) return;
    if (!await confirm(
      context,
      'Cancel this order?',
      'The order will be cancelled and items returned to stock.',
      action: 'Cancel order',
      danger: true,
    )) {
      return;
    }
    _timer?.cancel();
    _done = true;
    if (!mounted) return;
    context.read<OrderStore>().updateStatus(o.id, OrderStatus.cancelled);
    pushAndClear(context, const CustomerShell());
  }

  @override
  Widget build(BuildContext context) {
    final o = context.watch<OrderStore>().byId(widget.orderId);
    if (o == null) {
      return Scaffold(
        appBar: AppBar(),
        body: ResponsiveBody(maxWidth: 840, child: const SizedBox()),
      );
    }
    return Scaffold(
      appBar: AppBar(title: const Text('ABA Bank payment')),
      body: ResponsiveBody(
        maxWidth: 840,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppColors.black,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.orange.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.account_balance_rounded,
                      color: AppColors.foreground(
                        AppColors.primary,
                        Theme.of(context).brightness,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'ABA Bank',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            fontSize: 16,
                          ),
                        ),
                        Text(
                          'Order ${o.id}',
                          style: const TextStyle(
                            color: Color(0xFFCBD5E1),
                            fontSize: 12.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    money(o.total),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                StatusChip(
                  'Payment ${o.paymentStatus.label.toLowerCase()}',
                  o.paymentStatus.color,
                ),
                const Spacer(),
                if (o.paymentRef != null)
                  Flexible(
                    child: Text(
                      'Ref ${o.paymentRef}',
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 18),
            switch (_phase) {
              _Phase.creating => const Padding(
                padding: EdgeInsets.symmetric(vertical: 50),
                child: Center(
                  child: Column(
                    children: [
                      BrandLoader(size: 52),
                      SizedBox(height: 16),
                      Text('Creating secure payment…'),
                    ],
                  ),
                ),
              ),
              _Phase.error => AppCard(
                child: Column(
                  children: [
                    Icon(
                      Icons.wifi_off_rounded,
                      size: 40,
                      color: AppColors.foreground(
                        AppColors.danger,
                        Theme.of(context).brightness,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      _error ?? 'Could not start the payment.',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 14),
                    PrimaryButton(
                      'Try again',
                      icon: Icons.refresh_rounded,
                      onPressed: _start,
                    ),
                  ],
                ),
              ),
              _Phase.waiting => _waiting(context),
              _Phase.demo => _demoCard(context),
            },
            const SizedBox(height: 18),
            Center(
              child: TextButton(
                onPressed: _busy ? null : _cancelOrder,
                child: Text(
                  'Cancel order',
                  style: TextStyle(
                    color: AppColors.foreground(
                      AppColors.danger,
                      Theme.of(context).brightness,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _waiting(BuildContext context) {
    final s = _session!;
    return Column(
      children: [
        AppCard(
          child: Column(
            children: [
              if (s.qrString != null && s.qrString!.isNotEmpty)
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: borderColor(context)),
                  ),
                  child: QrImageView(
                    data: s.qrString!,
                    size: 220,
                    backgroundColor: Colors.white,
                  ),
                )
              else
                Icon(
                  Icons.open_in_browser_rounded,
                  size: 56,
                  color: AppColors.foreground(
                    AppColors.primary,
                    Theme.of(context).brightness,
                  ),
                ),
              const SizedBox(height: 14),
              const Text(
                'Waiting for payment…',
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
              ),
              const SizedBox(height: 6),
              Text(
                'Scan the QR with the ABA Mobile app (or open the ABA checkout) and approve ${money(_order?.total ?? 0)}. This screen updates automatically once ABA confirms.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: 26,
                height: 26,
                child: CircularProgressIndicator(
                  strokeWidth: 2.6,
                  color: AppColors.foreground(
                    AppColors.primary,
                    Theme.of(context).brightness,
                  ),
                ),
              ),
              if (_pollWarning != null) ...[
                const SizedBox(height: 10),
                Text(
                  _pollWarning!,
                  style: TextStyle(
                    color: AppColors.foreground(
                      AppColors.warning,
                      Theme.of(context).brightness,
                    ),
                    fontSize: 12.5,
                  ),
                ),
              ],
            ],
          ),
        ),
        if (s.checkoutUrl != null && s.checkoutUrl!.isNotEmpty) ...[
          const SizedBox(height: 12),
          PrimaryButton(
            'Open ABA checkout',
            accent: true,
            icon: Icons.open_in_new_rounded,
            onPressed: () async {
              final ok = await launchUrl(
                Uri.parse(s.checkoutUrl!),
                mode: LaunchMode.externalApplication,
              );
              if (!ok && context.mounted) {
                snack(context, 'Could not open the checkout link', error: true);
              }
            },
          ),
        ],
        const SizedBox(height: 12),
        const _Steps(),
      ],
    );
  }

  Widget _demoCard(BuildContext context) {
    final warningAccent = AppColors.foreground(
      AppColors.warning,
      Theme.of(context).brightness,
    );
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: warningAccent.withValues(
              alpha: isDarkCtx(context) ? 0.12 : 0.08,
            ),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: warningAccent.withValues(alpha: 0.6)),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.info_outline_rounded, color: warningAccent),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'ABA PayWay sandbox is not connected. Real ABA verification needs a payment server that holds your PayWay sandbox keys (set PAYMENT_BACKEND_URL when building). Until then you can only run a local DEMO — it does NOT contact ABA and no money moves.',
                  style: TextStyle(fontSize: 12.8, height: 1.45),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        AppCard(
          child: Column(
            children: [
              PrimaryButton(
                'Run demo payment (simulation)',
                accent: true,
                icon: Icons.play_arrow_rounded,
                loading: _busy,
                onPressed: _busy ? null : () => _demo(true),
              ),
              const SizedBox(height: 10),
              OutlinedButton(
                onPressed: _busy ? null : () => _demo(false),
                child: const Text('Simulate a failed payment'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        const _Steps(),
      ],
    );
  }
}

class _Steps extends StatelessWidget {
  const _Steps();
  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme.bodySmall;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'How it works',
            style: TextStyle(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 6),
          Text(
            '1. Your order is created as "pending".\n2. You pay in the ABA app. We never see your ABA login or PIN.\n3. Our server confirms the result with ABA.\n4. Only then is the order marked paid and the invoice issued.',
            style: t?.copyWith(height: 1.6),
          ),
        ],
      ),
    );
  }
}

/// Failure screen for an existing order (retry re-opens the payment).
class OrderPaymentFailedScreen extends StatelessWidget {
  final String orderId;
  final String reason;
  const OrderPaymentFailedScreen({
    super.key,
    required this.orderId,
    required this.reason,
  });

  @override
  Widget build(BuildContext context) {
    final o = context.watch<OrderStore>().byId(orderId);
    final cancelled = o?.paymentStatus == PaymentStatus.cancelled;
    final dangerBackground = Theme.of(context).brightness == Brightness.dark
        ? const Color(0xFFDC2626)
        : AppColors.danger;
    final dangerAccent = AppColors.foreground(
      AppColors.danger,
      Theme.of(context).brightness,
    );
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
                        color: dangerBackground,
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
                  cancelled ? 'Payment cancelled' : 'Payment failed',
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
                  'You have not been charged. Order $orderId is kept so you can retry.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const Spacer(),
                PrimaryButton(
                  'Try again',
                  accent: true,
                  onPressed: () {
                    context.read<OrderStore>().updatePayment(
                      orderId,
                      PaymentStatus.pending,
                    );
                    pushReplace(context, AbaPaymentScreen(orderId: orderId));
                  },
                ),
                const SizedBox(height: 12),
                OutlinedButton(
                  onPressed: () => pushAndClear(context, const CustomerShell()),
                  child: const Text('Back to shop'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
