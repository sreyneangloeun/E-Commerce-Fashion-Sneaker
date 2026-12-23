import 'package:flutter/material.dart' hide Text;

import '../../core/widgets/tr_text.dart';
import '../../core/branding.dart';

import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/format.dart';
import '../../core/utils/nav.dart';
import '../../core/widgets/widgets.dart';
import '../../models/order.dart';
import '../../services/auth_store.dart';
import '../../services/cart_store.dart';
import '../../services/order_store.dart';
import '../../services/settings_store.dart';
import 'payment_result_screens.dart';

class _CardNumberFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue o, TextEditingValue n) {
    final d = n.text.replaceAll(RegExp(r'\D'), '');
    final cut = d.length > 16 ? d.substring(0, 16) : d;
    final s = [
      for (var i = 0; i < cut.length; i += 4)
        cut.substring(i, i + 4 > cut.length ? cut.length : i + 4),
    ].join(' ');
    return TextEditingValue(
      text: s,
      selection: TextSelection.collapsed(offset: s.length),
    );
  }
}

class _ExpiryFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue o, TextEditingValue n) {
    var d = n.text.replaceAll(RegExp(r'\D'), '');
    if (d.length > 4) d = d.substring(0, 4);
    final s = d.length > 2 ? '${d.substring(0, 2)}/${d.substring(2)}' : d;
    return TextEditingValue(
      text: s,
      selection: TextSelection.collapsed(offset: s.length),
    );
  }
}

bool _luhn(String number) {
  var sum = 0;
  var alt = false;
  for (var i = number.length - 1; i >= 0; i--) {
    var n = int.parse(number[i]);
    if (alt) {
      n *= 2;
      if (n > 9) n -= 9;
    }
    sum += n;
    alt = !alt;
  }
  return sum % 10 == 0;
}

class PaymentScreen extends StatefulWidget {
  final CheckoutDraft draft;
  const PaymentScreen({super.key, required this.draft});
  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  final _form = GlobalKey<FormState>();
  final _holder = TextEditingController();
  final _number = TextEditingController();
  final _expiry = TextEditingController();
  final _cvv = TextEditingController();
  bool _processing = false;
  bool _forceFail = false;

  @override
  void dispose() {
    for (final c in [_holder, _number, _expiry, _cvv]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _pay() async {
    final d = widget.draft;
    if (d.paymentConfiguration != null &&
        context
                .read<SettingsStore>()
                .activePaymentMethod(d.paymentConfiguration!.id)
                ?.method !=
            d.payment) {
      snack(context, 'This payment method is no longer available', error: true);
      return;
    }
    var fail = _forceFail;
    if (d.payment == PaymentMethod.card) {
      if (!_form.currentState!.validate()) return;
      // Test number ending in 0002 is always declined.
      if (_number.text.replaceAll(' ', '').endsWith('0002')) fail = true;
    }
    setState(() => _processing = true);
    await Future.delayed(const Duration(milliseconds: 2200));
    if (!mounted) return;
    if (fail) {
      pushReplace(
        context,
        PaymentFailedScreen(
          draft: d,
          reason: d.payment == PaymentMethod.card
              ? 'Your card was declined by the issuing bank.'
              : 'We did not receive your payment.',
        ),
      );
      return;
    }
    if (d.paymentConfiguration != null &&
        context
                .read<SettingsStore>()
                .activePaymentMethod(d.paymentConfiguration!.id)
                ?.method !=
            d.payment) {
      setState(() => _processing = false);
      snack(context, 'This payment method is no longer available', error: true);
      return;
    }
    final user = context.read<AuthStore>().current!;
    final order = context.read<OrderStore>().place(
      user,
      d,
      paid: true,
      cart: context.read<CartStore>(),
    );
    pushAndClear(context, PaymentSuccessScreen(orderId: order.id));
  }

  @override
  Widget build(BuildContext context) {
    final d = widget.draft;
    return Stack(
      children: [
        Scaffold(
          appBar: AppBar(title: const Text('Payment')),
          body: ResponsiveBody(
            maxWidth: 840,
            child: Form(
              key: _form,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 120),
                children: [
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: AppColors.black,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          d.payment.icon,
                          color: AppColors.foreground(
                            AppColors.primary,
                            Theme.of(context).brightness,
                          ),
                          size: 30,
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                d.paymentConfiguration?.name ?? d.payment.label,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const Text(
                                'Demo payment simulation · no real money',
                                style: TextStyle(
                                  color: Color(0xFFCBD5E1),
                                  fontSize: 12.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          money(d.total),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  if (d.payment == PaymentMethod.card) ...[
                    AppTextField(
                      controller: _holder,
                      label: 'Name on card',
                      icon: Icons.person_outline,
                      validator: (v) => (v ?? '').trim().length < 2
                          ? 'Enter the cardholder name'
                          : null,
                    ),
                    const SizedBox(height: 16),
                    AppTextField(
                      controller: _number,
                      label: 'Card number',
                      hint: '4242 4242 4242 4242',
                      icon: Icons.credit_card_rounded,
                      keyboard: TextInputType.number,
                      formatters: [_CardNumberFormatter()],
                      validator: (v) {
                        final s = (v ?? '').replaceAll(' ', '');
                        if (s.length < 13) return 'Enter a valid card number';
                        return _luhn(s) ? null : 'Card number is not valid';
                      },
                    ),
                    const SizedBox(height: 16),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: AppTextField(
                            controller: _expiry,
                            label: 'Expiry',
                            hint: 'MM/YY',
                            keyboard: TextInputType.number,
                            formatters: [_ExpiryFormatter()],
                            validator: (v) {
                              final m = RegExp(r'^(\d{2})/(\d{2})$')
                                  .firstMatch(v ?? '');
                              if (m == null) return 'MM/YY';
                              final mm = int.parse(m.group(1)!);
                              final yy = 2000 + int.parse(m.group(2)!);
                              if (mm < 1 || mm > 12) return 'Invalid month';
                              final now = DateTime.now();
                              if (yy < now.year ||
                                  (yy == now.year && mm < now.month)) {
                                return 'Card expired';
                              }
                              return null;
                            },
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: AppTextField(
                            controller: _cvv,
                            label: 'CVV',
                            hint: '123',
                            keyboard: TextInputType.number,
                            obscure: true,
                            formatters: [
                              FilteringTextInputFormatter.digitsOnly,
                              LengthLimitingTextInputFormatter(4),
                            ],
                            validator: (v) =>
                                (v ?? '').length < 3 ? '3-4 digits' : null,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Test cards',
                            style: TextStyle(fontWeight: FontWeight.w800),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '4242 4242 4242 4242  →  payment succeeds\n4000 0000 0000 0002  →  payment declined\nAny future expiry and any CVV.',
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(height: 1.6),
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            children: [
                              ActionChip(
                                label: const Text('Fill success card'),
                                onPressed: () => setState(() {
                                  _holder.text = 'Demo Customer';
                                  _number.text = '4242 4242 4242 4242';
                                  _expiry.text = '12/30';
                                  _cvv.text = '123';
                                }),
                              ),
                              ActionChip(
                                label: const Text('Fill declined card'),
                                onPressed: () => setState(() {
                                  _holder.text = 'Demo Customer';
                                  _number.text = '4000 0000 0000 0002';
                                  _expiry.text = '12/30';
                                  _cvv.text = '123';
                                }),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ] else ...[
                    AppCard(
                      child: Column(
                        children: [
                          if ((d.payment == PaymentMethod.qr ||
                              d.payment == PaymentMethod.wing)) ...[
                            Container(
                              width: 170,
                              height: 170,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: borderColor(context)),
                              ),
                              child: const Icon(
                                Icons.qr_code_2_rounded,
                                size: 150,
                                color: Colors.black,
                              ),
                            ),
                            const SizedBox(height: 14),
                            const Text(
                              'Demo QR (not scannable)',
                              style: TextStyle(fontWeight: FontWeight.w800),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'This is a simulation. Tap the button below to continue.',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ] else ...[
                            Icon(
                              Icons.account_balance_outlined,
                              size: 44,
                              color: AppColors.foreground(
                                AppColors.primary,
                                Theme.of(context).brightness,
                              ),
                            ),
                            const SizedBox(height: 12),
                            const Text(
                              'ACLEDA Bank (demo details)',
                              style: TextStyle(fontWeight: FontWeight.w900),
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'Account: 000 123 456 789\nReference: your order number',
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text(
                        'Simulate a failed payment',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                      subtitle: const Text(
                        'Demo only — to test the failure screen',
                      ),
                      value: _forceFail,
                      onChanged: (v) => setState(() => _forceFail = v),
                    ),
                  ],
                ],
              ),
            ),
          ),
          bottomSheet: Container(
            padding: EdgeInsets.fromLTRB(
              20,
              12,
              20,
              12 + MediaQuery.paddingOf(context).bottom,
            ),
            decoration: BoxDecoration(
              color: Theme.of(context).scaffoldBackgroundColor,
              border: Border(top: BorderSide(color: borderColor(context))),
            ),
            child: PrimaryButton(
              d.payment == PaymentMethod.card
                  ? 'Pay ${money(d.total)}'
                  : 'I have paid ${money(d.total)}',
              accent: true,
              icon: Icons.lock_outline_rounded,
              onPressed: _processing ? null : _pay,
            ),
          ),
        ),
        if (_processing)
          Positioned.fill(
            child: Container(
              color: Colors.black.withValues(alpha: 0.7),
              child: const Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    BrandLoader(size: 64, onDark: true),
                    SizedBox(height: 20),
                    Material(
                      color: Colors.transparent,
                      child: Text(
                        'Processing payment…',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}
