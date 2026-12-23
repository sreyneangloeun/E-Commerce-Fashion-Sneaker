import 'package:flutter/material.dart' hide Text;

import '../../core/widgets/tr_text.dart';
import '../../core/config.dart';
import '../payments/aba_payment_screen.dart';

import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/format.dart';
import '../../core/utils/l10n.dart';
import '../../core/utils/nav.dart';
import '../../core/widgets/widgets.dart';
import '../../models/order.dart';
import '../../models/user.dart';
import '../../services/auth_store.dart';
import '../../services/cart_store.dart';
import '../../services/order_store.dart';
import '../../services/settings_store.dart';
import 'address_screens.dart';
import 'payment_screen.dart';
import 'payment_result_screens.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});
  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  Address? _address;
  DeliveryMethod _delivery = DeliveryMethod.standard;
  String? _paymentId;
  PaymentMethod get _payment =>
      context.read<SettingsStore>().activePaymentMethod(_paymentId)?.method ??
      PaymentMethod.aba;
  bool _addressError = false;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _paymentId = context
        .read<SettingsStore>()
        .activePaymentMethods
        .firstOrNull
        ?.id;
    final list = context.read<AuthStore>().current?.addresses ?? const [];
    if (list.isNotEmpty) {
      _address = list.firstWhere((a) => a.isDefault, orElse: () => list.first);
    }
  }

  Future<void> _pickAddress() async {
    final list = context.read<AuthStore>().current?.addresses ?? const [];
    if (list.isEmpty) {
      final a = await push<Address>(context, const AddressFormScreen());
      if (a != null) setState(() => _address = a);
      return;
    }
    final a = await push<Address>(
      context,
      AddressListScreen(select: true, selectedId: _address?.id),
    );
    if (a != null) {
      setState(() {
        _address = a;
        _addressError = false;
      });
    }
  }

  Future<void> _place() async {
    final cart = context.read<CartStore>();
    if (cart.isEmpty) {
      snack(context, 'Your cart is empty', error: true);
      return;
    }
    if (_address == null) {
      setState(() => _addressError = true);
      snack(context, 'Please add a delivery address', error: true);
      return;
    }
    final configuration = context.read<SettingsStore>().activePaymentMethod(
      _paymentId,
    );
    if (configuration == null) {
      snack(context, 'Please select an available payment method', error: true);
      return;
    }
    final draft = cart.draft(
      address: _address!,
      delivery: _delivery,
      payment: configuration.method,
      paymentConfiguration: configuration,
    );
    if (draft.items.isEmpty) {
      snack(context, 'Items in your cart are no longer available', error: true);
      return;
    }
    if (_payment == PaymentMethod.cod) {
      setState(() => _busy = true);
      await Future.delayed(const Duration(milliseconds: 700));
      if (!mounted) return;
      if (context
              .read<SettingsStore>()
              .activePaymentMethod(_paymentId)
              ?.method !=
          configuration.method) {
        setState(() => _busy = false);
        snack(
          context,
          'This payment method is no longer available',
          error: true,
        );
        return;
      }
      final user = context.read<AuthStore>().current!;
      final order = context.read<OrderStore>().place(
        user,
        draft,
        paid: false,
        cart: cart,
      );
      pushAndClear(context, PaymentSuccessScreen(orderId: order.id));
      return;
    }
    if (_payment == PaymentMethod.aba) {
      // Create the order first (payment pending); ABA confirms it afterwards.
      final user = context.read<AuthStore>().current!;
      final order = context.read<OrderStore>().place(
        user,
        draft,
        paid: false,
        cart: cart,
        simulated: !AppConfig.abaBackendConfigured,
      );
      pushReplace(context, AbaPaymentScreen(orderId: order.id));
      return;
    }
    push(context, PaymentScreen(draft: draft));
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartStore>();
    final total = cart.total(_delivery);
    final methods = context.watch<SettingsStore>().activePaymentMethods;
    final accent = AppColors.foreground(
      AppColors.primary,
      Theme.of(context).brightness,
    );
    final errorAccent = AppColors.foreground(
      AppColors.danger,
      Theme.of(context).brightness,
    );
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('Checkout'))),
      body: ResponsiveBody(
        maxWidth: 980,
        child: cart.isEmpty
            ? const EmptyState(
                icon: Icons.shopping_bag_outlined,
                title: 'Nothing to check out',
                message: 'Add items to your cart first.',
              )
            : ListView(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 140),
                children: [
                  _title('1  ·  Delivery address'),
                  AppCard(
                    onTap: _pickAddress,
                    child: Row(
                      children: [
                        Icon(
                          Icons.location_on_outlined,
                          color: _addressError ? errorAccent : accent,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _address == null
                              ? Text(
                                  'Add a delivery address',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    color: _addressError ? errorAccent : null,
                                  ),
                                )
                              : Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${_address!.label} · ${_address!.name}',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    Text(_address!.full),
                                    Text(
                                      _address!.phone,
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall,
                                    ),
                                  ],
                                ),
                        ),
                        Text(
                          'Change',
                          style: TextStyle(
                            color: accent,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  _title('2  ·  Delivery method'),
                  for (final m in DeliveryMethod.values)
                    ChoiceTile(
                      selected: _delivery == m,
                      onTap: () => setState(() => _delivery = m),
                      icon: switch (m) {
                        DeliveryMethod.standard =>
                          Icons.local_shipping_outlined,
                        DeliveryMethod.express => Icons.bolt_rounded,
                        DeliveryMethod.pickup => Icons.storefront_outlined,
                      },
                      title: m.label,
                      subtitle: m.eta,
                      trailing: cart.deliveryFee(m) == 0
                          ? 'Free'
                          : money(cart.deliveryFee(m)),
                    ),
                  _title('3  ·  Payment method'),
                  if (methods.isEmpty)
                    const AppCard(
                      child: Text(
                        'No payment methods are currently available. Please contact the shop.',
                      ),
                    ),
                  for (final method in methods)
                    ChoiceTile(
                      selected: _paymentId == method.id,
                      onTap: () => setState(() => _paymentId = method.id),
                      icon: method.method.icon,
                      title: method.name,
                      subtitle: [
                        method.provider,
                        method.displayInformation,
                        method.accountInformation,
                      ].where((value) => value.isNotEmpty).join(' ? '),
                    ),
                  _title('Order summary'),
                  AppCard(
                    child: Column(
                      children: [
                        for (final i in cart.items)
                          if (cart.productOf(i) case final p?)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: Row(
                                children: [
                                  AppImage(
                                    p.image,
                                    width: 52,
                                    height: 52,
                                    radius: BorderRadius.circular(10),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          p.name,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        Text(
                                          '${i.colorName} · ${i.size} · x${i.qty}',
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodySmall,
                                        ),
                                      ],
                                    ),
                                  ),
                                  Text(
                                    money(p.price * i.qty),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        const Divider(),
                        const SizedBox(height: 6),
                        SummaryRow(
                          context.tr('Subtotal'),
                          money(cart.subtotal),
                        ),
                        if (cart.coupon != null)
                          SummaryRow(
                            '${context.tr('Discount')} (${cart.coupon!.code})',
                            '-${money(cart.discount)}',
                            color: AppColors.success,
                          ),
                        SummaryRow(
                          context.tr('Delivery'),
                          cart.deliveryFee(_delivery) == 0
                              ? 'Free'
                              : money(cart.deliveryFee(_delivery)),
                        ),
                        const Divider(height: 22),
                        SummaryRow(
                          context.tr('Total'),
                          money(total),
                          bold: true,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
      ),
      bottomSheet: cart.isEmpty
          ? null
          : Container(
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
                _payment == PaymentMethod.cod
                    ? '${context.tr('Place order')}  ·  ${money(total)}'
                    : 'Continue to payment  ·  ${money(total)}',
                accent: true,
                loading: _busy,
                onPressed: methods.any((method) => method.id == _paymentId)
                    ? _place
                    : null,
              ),
            ),
    );
  }

  Widget _title(String t) => Padding(
    padding: const EdgeInsets.fromLTRB(0, 22, 0, 12),
    child: Text(t, style: Theme.of(context).textTheme.titleMedium),
  );
}
