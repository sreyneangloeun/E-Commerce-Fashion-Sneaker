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

  Future<void> _openForm(BuildContext context, Coupon? existing) async {
    final surface = Theme.of(context).brightness == Brightness.dark
        ? const Color(0xFF1C212B)
        : Colors.white;

    final message = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: surface,
      builder: (_) => _CouponForm(existing: existing),
    );

    if (message != null && context.mounted) snack(context, message);
  }
}

// The form owns its text controllers, so they are disposed only after the
// bottom sheet has fully closed.
class _CouponForm extends StatefulWidget {
  final Coupon? existing;

  const _CouponForm({this.existing});

  @override
  State<_CouponForm> createState() => _CouponFormState();
}

class _CouponFormState extends State<_CouponForm> {
  final _form = GlobalKey<FormState>();

  late final _code = TextEditingController(text: widget.existing?.code);
  late final _value = TextEditingController(
    text:
    widget.existing == null ||
        widget.existing!.type == CouponType.freeShipping
        ? ''
        : widget.existing!.value.toStringAsFixed(0),
  );
  late final _min = TextEditingController(
    text: widget.existing?.minSubtotal.toStringAsFixed(0) ?? '0',
  );
  late final _desc = TextEditingController(text: widget.existing?.description);

  late CouponType _type = widget.existing?.type ?? CouponType.percent;
  late DateTime _expiry =
      widget.existing?.expiry ?? DateTime.now().add(const Duration(days: 60));

  @override
  void dispose() {
    _code.dispose();
    _value.dispose();
    _min.dispose();
    _desc.dispose();
    super.dispose();
  }

  void _save() {
    if (!_form.currentState!.validate()) return;

    final base =
        widget.existing ??
            Coupon(
              code: _code.text.trim().toUpperCase(),
              type: _type,
              value: 0,
              expiry: _expiry,
            );

    context.read<CatalogStore>().saveCoupon(
      base.copyWith(
        type: _type,
        value: _type == CouponType.freeShipping
            ? 0
            : double.parse(_value.text),
        minSubtotal: double.parse(_min.text),
        expiry: _expiry,
        description: _desc.text.trim(),
      ),
    );

    Navigator.pop(context, 'Coupon saved');
  }

  Future<void> _pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _expiry,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 365 * 3)),
    );

    if (date != null && mounted) setState(() => _expiry = date);
  }

  Future<void> _delete(Coupon coupon) async {
    final yes = await confirm(
      context,
      'Delete coupon?',
      coupon.code,
      action: 'Delete',
      danger: true,
    );

    if (!yes || !mounted) return;

    context.read<CatalogStore>().deleteCoupon(coupon.code);
    Navigator.pop(context, 'Coupon deleted');
  }

  Widget _typeChip(CouponType type, String label, bool isDark) {
    final selected = _type == type;
    final background = selected
        ? AppColors.primary
        : (isDark ? const Color(0xFF252B36) : Colors.white);

    return ChoiceChip(
      label: Text(
        label,
        style: TextStyle(
          color: selected || isDark ? Colors.white : Colors.black87,
          fontWeight: FontWeight.w700,
        ),
      ),
      selected: selected,
      onSelected: (_) => setState(() => _type = type),
      showCheckmark: false,
      color: WidgetStatePropertyAll(background),
      side: BorderSide(
        color: selected ? AppColors.primary : const Color(0xFF9CA3AF),
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cat = context.read<CatalogStore>();
    final existing = widget.existing;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final grey = isDark ? Colors.white54 : const Color(0xFF9CA3AF);
    final line = isDark ? const Color(0xFF4B5563) : const Color(0xFFD1D5DB);

    OutlineInputBorder outline(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: color, width: width),
        );

    return Theme(
      data: theme.copyWith(
        inputDecorationTheme: theme.inputDecorationTheme.copyWith(
          hintStyle: TextStyle(color: grey, fontWeight: FontWeight.w400),
          border: outline(line),
          enabledBorder: outline(line),
          disabledBorder: outline(line),
          focusedBorder: outline(AppColors.primary, 1.5),
        ),
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          16,
          20,
          20 + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: SingleChildScrollView(
          child: Form(
            key: _form,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  existing == null ? 'New coupon' : 'Edit coupon',
                  style: theme.textTheme.titleLarge,
                ),
                const SizedBox(height: 16),
                AppTextField(
                  controller: _code,
                  label: 'Code',
                  hint: 'e.g. SUMMER20',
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
                  runSpacing: 8,
                  children: [
                    _typeChip(CouponType.percent, 'Percent', isDark),
                    _typeChip(CouponType.fixed, 'Fixed amount', isDark),
                    _typeChip(CouponType.freeShipping, 'Free shipping', isDark),
                  ],
                ),
                if (_type != CouponType.freeShipping) ...[
                  const SizedBox(height: 14),
                  AppTextField(
                    controller: _value,
                    label: _type == CouponType.percent
                        ? 'Discount (%)'
                        : 'Discount (\$)',
                    hint: _type == CouponType.percent ? 'e.g. 20' : 'e.g. 5',
                    keyboard: TextInputType.number,
                    formatters: [FilteringTextInputFormatter.digitsOnly],
                    validator: (v) {
                      final n = int.tryParse(v ?? '');
                      if (n == null || n <= 0) return 'Enter a value';
                      if (_type == CouponType.percent && n > 100) {
                        return 'Max 100%';
                      }
                      return null;
                    },
                  ),
                ],
                const SizedBox(height: 14),
                AppTextField(
                  controller: _min,
                  label: 'Minimum spend (\$)',
                  hint: 'e.g. 50',
                  keyboard: TextInputType.number,
                  formatters: [FilteringTextInputFormatter.digitsOnly],
                  validator: (v) =>
                  int.tryParse(v ?? '') == null ? 'Enter 0 or more' : null,
                ),
                const SizedBox(height: 14),
                AppTextField(
                  controller: _desc,
                  label: 'Description',
                  hint: 'e.g. 20% off summer styles',
                ),
                const SizedBox(height: 14),
                OutlinedButton.icon(
                  onPressed: _pickDate,
                  icon: const Icon(Icons.event_outlined),
                  label: Text('Expires ${dateShort(_expiry)}'),
                ),
                const SizedBox(height: 18),
                PrimaryButton('Save coupon', accent: true, onPressed: _save),
                if (existing != null) ...[
                  const SizedBox(height: 8),
                  Center(
                    child: TextButton(
                      onPressed: () => _delete(existing),
                      child: Text(
                        'Delete coupon',
                        style: TextStyle(
                          color: AppColors.foreground(
                            AppColors.danger,
                            theme.brightness,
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
    );
  }
}

class UpperCaseFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue o, TextEditingValue n) =>
      n.copyWith(text: n.text.toUpperCase());
}