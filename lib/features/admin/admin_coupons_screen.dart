import 'package:flutter/material.dart' hide Text;

import '../../core/widgets/tr_text.dart';

import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/format.dart';
import '../../core/utils/nav.dart';
import '../../core/widgets/widgets.dart';
import '../../models/order.dart';
import '../../services/catalog_store.dart';

class AdminCouponsScreen extends StatelessWidget {
  const AdminCouponsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final cat = context.watch<CatalogStore>();
    final list = cat.coupons;
    final accent = AppColors.foreground(
      AppColors.primary,
      Theme.of(context).brightness,
    );
    return Scaffold(
      appBar: AppBar(title: const Text('Coupons & promotions')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(context, null),
        backgroundColor: AppColors.orange,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: const Text('New coupon'),
      ),
      body: ResponsiveBody(
        maxWidth: 1040,
        child: list.isEmpty
            ? const EmptyState(
                icon: Icons.local_offer_outlined,
                title: 'No coupons',
                message: 'Create your first promotion.',
              )
            : ListView.separated(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
                itemCount: list.length,
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemBuilder: (_, i) {
                  final c = list[i];
                  final live = c.active && !c.expired;
                  return AppCard(
                    onTap: () => _openForm(context, c),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                border: Border.all(
                                  color: live ? accent : borderColor(context),
                                  width: 1.4,
                                ),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                c.code,
                                style: TextStyle(
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 1,
                                  color: live
                                      ? accent
                                      : Theme.of(context)
                                            .colorScheme
                                            .onSurfaceVariant,
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            StatusChip(
                              c.expired
                                  ? 'Expired'
                                  : (c.active ? 'Active' : 'Disabled'),
                              c.expired
                                  ? AppColors.danger
                                  : (c.active
                                        ? AppColors.success
                                        : AppColors.gray600),
                            ),
                            const Spacer(),
                            Switch(
                              value: c.active,
                              onChanged: (v) =>
                                  cat.saveCoupon(c.copyWith(active: v)),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          c.valueLabel,
                          style: const TextStyle(
                            fontWeight: FontWeight.w900,
                            fontSize: 17,
                          ),
                        ),
                        Text(
                          c.description,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Min spend ${money(c.minSubtotal)} · Used ${c.used}× · Expires ${dateShort(c.expiry)}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  );
                },
              ),
      ),
    );
  }

  void _openForm(BuildContext context, Coupon? existing) {
    final cat = context.read<CatalogStore>();
    final form = GlobalKey<FormState>();
    final code = TextEditingController(text: existing?.code);
    final value = TextEditingController(
      text: existing == null || existing.type == CouponType.freeShipping
          ? ''
          : existing.value.toStringAsFixed(0),
    );
    final min = TextEditingController(
      text: existing?.minSubtotal.toStringAsFixed(0) ?? '0',
    );
    final desc = TextEditingController(text: existing?.description);
    var type = existing?.type ?? CouponType.percent;
    var expiry =
        existing?.expiry ?? DateTime.now().add(const Duration(days: 60));
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            4,
            20,
            20 + MediaQuery.viewInsetsOf(ctx).bottom,
          ),
          child: SingleChildScrollView(
            child: Form(
              key: form,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    existing == null ? 'New coupon' : 'Edit coupon',
                    style: Theme.of(ctx).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 16),
                  AppTextField(
                    controller: code,
                    label: 'Code',
                    hint: 'SUMMER20',
                    enabled: existing == null,
                    formatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'[A-Za-z0-9]')),
                      UpperCaseFormatter(),
                    ],
                    validator: (v) {
                      final s = (v ?? '').trim();
                      if (s.length < 3) return 'At least 3 characters';
                      if (existing == null && cat.couponByCode(s) != null) {
                        return 'Code already exists';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 8,
                    children: [
                      for (final t in CouponType.values)
                        ChoiceChip(
                          label: Text(switch (t) {
                            CouponType.percent => 'Percent',
                            CouponType.fixed => 'Fixed amount',
                            CouponType.freeShipping => 'Free shipping',
                          }),
                          selected: type == t,
                          onSelected: (_) => setS(() => type = t),
                        ),
                    ],
                  ),
                  if (type != CouponType.freeShipping) ...[
                    const SizedBox(height: 14),
                    AppTextField(
                      controller: value,
                      label: type == CouponType.percent
                          ? 'Discount (%)'
                          : 'Discount (\$)',
                      keyboard: TextInputType.number,
                      formatters: [FilteringTextInputFormatter.digitsOnly],
                      validator: (v) {
                        final n = int.tryParse(v ?? '');
                        if (n == null || n <= 0) return 'Enter a value';
                        if (type == CouponType.percent && n > 100) {
                          return 'Max 100%';
                        }
                        return null;
                      },
                    ),
                  ],
                  const SizedBox(height: 14),
                  AppTextField(
                    controller: min,
                    label: 'Minimum spend (\$)',
                    keyboard: TextInputType.number,
                    formatters: [FilteringTextInputFormatter.digitsOnly],
                    validator: (v) => int.tryParse(v ?? '') == null
                        ? 'Enter 0 or more'
                        : null,
                  ),
                  const SizedBox(height: 14),
                  AppTextField(
                    controller: desc,
                    label: 'Description',
                    hint: 'Shown to customers',
                  ),
                  const SizedBox(height: 14),
                  OutlinedButton.icon(
                    onPressed: () async {
                      final d = await showDatePicker(
                        context: ctx,
                        initialDate: expiry,
                        firstDate: DateTime.now().subtract(
                          const Duration(days: 365),
                        ),
                        lastDate: DateTime.now().add(
                          const Duration(days: 365 * 3),
                        ),
                      );
                      if (d != null) setS(() => expiry = d);
                    },
                    icon: const Icon(Icons.event_outlined),
                    label: Text('Expires ${dateShort(expiry)}'),
                  ),
                  const SizedBox(height: 18),
                  PrimaryButton(
                    'Save coupon',
                    accent: true,
                    onPressed: () {
                      if (!form.currentState!.validate()) return;
                      final c =
                          (existing ??
                                  Coupon(
                                    code: code.text.trim().toUpperCase(),
                                    type: type,
                                    value: 0,
                                    expiry: expiry,
                                  ))
                              .copyWith(
                                type: type,
                                value: type == CouponType.freeShipping
                                    ? 0
                                    : double.parse(value.text),
                                minSubtotal: double.parse(min.text),
                                expiry: expiry,
                                description: desc.text.trim(),
                              );
                      cat.saveCoupon(c);
                      Navigator.pop(ctx);
                      snack(context, 'Coupon saved');
                    },
                  ),
                  if (existing != null) ...[
                    const SizedBox(height: 8),
                    Center(
                      child: TextButton(
                        onPressed: () async {
                          if (await confirm(
                            ctx,
                            'Delete coupon?',
                            existing.code,
                            action: 'Delete',
                            danger: true,
                          )) {
                            cat.deleteCoupon(existing.code);
                            if (ctx.mounted) Navigator.pop(ctx);
                            if (context.mounted) {
                              snack(context, 'Coupon deleted');
                            }
                          }
                        },
                        child: Text(
                          'Delete coupon',
                          style: TextStyle(
                            color: AppColors.foreground(
                              AppColors.danger,
                              Theme.of(ctx).brightness,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    ).whenComplete(() {
      for (final c in [code, value, min, desc]) {
        c.dispose();
      }
    });
  }
}

class UpperCaseFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue o, TextEditingValue n) =>
      n.copyWith(text: n.text.toUpperCase());
}
