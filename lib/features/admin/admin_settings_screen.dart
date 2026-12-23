import 'package:flutter/material.dart' hide Text;

import '../../core/widgets/tr_text.dart';

import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/utils/format.dart';
import '../../core/utils/nav.dart';
import '../../core/widgets/widgets.dart';
import '../../services/settings_store.dart';
import '../profile/settings_screen.dart';
import 'admin_payment_methods_screen.dart';

class AdminSettingsScreen extends StatefulWidget {
  const AdminSettingsScreen({super.key});
  @override
  State<AdminSettingsScreen> createState() => _AdminSettingsScreenState();
}

class _AdminSettingsScreenState extends State<AdminSettingsScreen> {
  final _form = GlobalKey<FormState>();
  late final s = context.read<SettingsStore>();
  late final _name = TextEditingController(text: s.storeName);
  late final _email = TextEditingController(text: s.currencyNote);
  late final _low = TextEditingController(text: '${s.lowStockThreshold}');
  late final _tax = TextEditingController(text: s.taxPercent.toString());
  late final _free = TextEditingController(
    text: s.freeShippingOver.toStringAsFixed(0),
  );

  @override
  void dispose() {
    for (final c in [_name, _email, _low, _tax, _free]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsStore>();
    return Scaffold(
      appBar: AppBar(title: const Text('Admin settings')),
      body: ResponsiveBody(
        maxWidth: 1040,
        child: Form(
          key: _form,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Text('Store', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 14),
              AppTextField(
                controller: _name,
                label: 'Store name',
                icon: Icons.storefront_outlined,
                validator: (v) => (v ?? '').trim().isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              AppTextField(
                controller: _email,
                label: 'Support email',
                icon: Icons.mail_outline,
                keyboard: TextInputType.emailAddress,
                validator: (v) =>
                    isEmail(v ?? '') ? null : 'Enter a valid email',
              ),
              const SizedBox(height: 24),
              SettingsTile(
                icon: Icons.account_balance_wallet_outlined,
                title: 'Payment methods',
                onTap: () => push(context, const AdminPaymentMethodsScreen()),
              ),
              const SizedBox(height: 24),
              Text(
                'Commerce rules',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 14),
              AppTextField(
                controller: _free,
                label: 'Free standard delivery over (\$)',
                icon: Icons.local_shipping_outlined,
                keyboard: TextInputType.number,
                formatters: [FilteringTextInputFormatter.digitsOnly],
                validator: (v) =>
                    int.tryParse(v ?? '') == null ? 'Enter a number' : null,
              ),
              const SizedBox(height: 16),
              AppTextField(
                controller: _low,
                label: 'Low-stock threshold (units)',
                icon: Icons.warning_amber_rounded,
                keyboard: TextInputType.number,
                formatters: [FilteringTextInputFormatter.digitsOnly],
                validator: (v) =>
                    int.tryParse(v ?? '') == null ? 'Enter a number' : null,
              ),
              const SizedBox(height: 16),
              AppTextField(
                controller: _tax,
                label: 'Tax rate (%) – informational',
                icon: Icons.percent_rounded,
                keyboard: const TextInputType.numberWithOptions(decimal: true),
                validator: (v) =>
                    double.tryParse(v ?? '') == null ? 'Enter a number' : null,
              ),
              const SizedBox(height: 22),
              PrimaryButton(
                'Save settings',
                accent: true,
                onPressed: () {
                  if (!_form.currentState!.validate()) return;
                  settings.saveAdminSettings(
                    name: _name.text.trim(),
                    email: _email.text.trim(),
                    lowStock: int.parse(_low.text),
                    tax: double.parse(_tax.text),
                    freeShip: double.parse(_free.text),
                  );
                  snack(context, 'Settings saved');
                },
              ),
              const SizedBox(height: 28),
              Text(
                'Appearance',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text(
                  'Dark mode',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                value: settings.themeMode == ThemeMode.dark,
                onChanged: (v) =>
                    settings.setTheme(v ? ThemeMode.dark : ThemeMode.light),
              ),
              const SizedBox(height: 6),
              OutlinedButton.icon(
                onPressed: () => showChangePassword(context),
                icon: const Icon(Icons.lock_outline_rounded),
                label: const Text('Change admin password'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
