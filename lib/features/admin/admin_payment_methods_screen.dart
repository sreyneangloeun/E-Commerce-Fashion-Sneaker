import 'package:flutter/material.dart' hide Text;
import 'package:provider/provider.dart';

import '../../core/widgets/tr_text.dart';
import '../../core/widgets/widgets.dart';
import '../../core/utils/nav.dart';
import '../../core/theme/app_theme.dart';
import '../../models/order.dart';
import '../../services/auth_store.dart';
import '../../services/settings_store.dart';

class AdminPaymentMethodsScreen extends StatefulWidget {
  const AdminPaymentMethodsScreen({super.key});
  @override
  State<AdminPaymentMethodsScreen> createState() =>
      _AdminPaymentMethodsScreenState();
}

class _AdminPaymentMethodsScreenState extends State<AdminPaymentMethodsScreen> {
  bool _saving = false;

  Future<void> _save(PaymentMethodConfiguration method) async {
    setState(() => _saving = true);
    try {
      await context.read<SettingsStore>().savePaymentMethod(
        method,
        context.read<AuthStore>(),
      );
      if (mounted) snack(context, 'Payment method saved');
    } catch (error) {
      if (mounted) snack(context, error.toString(), error: true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _edit([PaymentMethodConfiguration? existing]) async {
    final result = await showDialog<PaymentMethodConfiguration>(
      context: context,
      builder: (_) => _PaymentMethodDialog(existing: existing),
    );
    if (result != null && mounted) await _save(result);
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthStore>().current;
    if (user?.isAdmin != true || user!.blocked) {
      return Scaffold(
        appBar: AppBar(),
        body: ResponsiveBody(
          maxWidth: 1040,
          child: const EmptyState(
            icon: Icons.lock_outline,
            title: 'Administrator access required',
            message: '',
          ),
        ),
      );
    }
    final methods = context.watch<SettingsStore>().paymentMethods;
    return Scaffold(
      appBar: AppBar(title: const Text('Payment methods')),
      body: ResponsiveBody(
        maxWidth: 1040,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 850),
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                PrimaryButton(
                  'Add payment method',
                  icon: Icons.add_rounded,
                  accent: true,
                  onPressed: _saving ? null : () => _edit(),
                ),
                const SizedBox(height: 12),
                Text(
                  'Enabled methods appear at checkout.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 20),
                if (methods.isEmpty)
                  const AppCard(
                    child: Text(
                      'No payment methods configured. Add a method to enable checkout.',
                    ),
                  ),
                for (final method in methods)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                method.method.icon,
                                color: AppColors.primary,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  method.name,
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleMedium,
                                ),
                              ),
                              IconButton(
                                tooltip: 'Edit',
                                onPressed: _saving ? null : () => _edit(method),
                                icon: const Icon(Icons.edit_outlined),
                              ),
                            ],
                          ),
                          Text('${method.provider} · ${method.method.label}'),
                          if (method.accountInformation.isNotEmpty)
                            Text(method.accountInformation),
                          if (method.displayInformation.isNotEmpty)
                            Text(
                              method.displayInformation,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          SwitchListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text(
                              method.enabled ? 'Enabled' : 'Disabled',
                            ),
                            value: method.enabled,
                            activeThumbColor: Colors.white,
                            activeTrackColor: AppColors.primary,
                            onChanged: _saving
                                ? null
                                : (value) => _save(
                              PaymentMethodConfiguration.fromJson({
                                ...method.toJson(),
                                'enabled': value,
                              }),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// The dialog owns its text controllers and disposes them after it has closed.
class _PaymentMethodDialog extends StatefulWidget {
  final PaymentMethodConfiguration? existing;

  const _PaymentMethodDialog({this.existing});

  @override
  State<_PaymentMethodDialog> createState() => _PaymentMethodDialogState();
}

class _PaymentMethodDialogState extends State<_PaymentMethodDialog> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.existing?.name);
  late final _provider = TextEditingController(text: widget.existing?.provider);
  late final _account = TextEditingController(
    text: widget.existing?.accountInformation,
  );
  late final _display = TextEditingController(
    text: widget.existing?.displayInformation,
  );
  late PaymentMethod _method =
      widget.existing?.method ?? PaymentMethod.values.first;
  late bool _enabled = widget.existing?.enabled ?? true;

  @override
  void dispose() {
    _name.dispose();
    _provider.dispose();
    _account.dispose();
    _display.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_form.currentState!.validate()) return;

    Navigator.pop(
      context,
      PaymentMethodConfiguration(
        id:
        widget.existing?.id ??
            'payment-${DateTime.now().microsecondsSinceEpoch}',
        name: _name.text.trim(),
        method: _method,
        provider: _provider.text.trim(),
        accountInformation: _account.text.trim(),
        displayInformation: _display.text.trim(),
        enabled: _enabled,
      ),
    );
  }

  String? _required(String? value) =>
      (value ?? '').trim().isEmpty ? 'Required' : null;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final surface = isDark ? const Color(0xFF1C212B) : Colors.white;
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
          filled: true,
          fillColor: surface,
          hintStyle: TextStyle(color: grey, fontWeight: FontWeight.w400),
          border: outline(line),
          enabledBorder: outline(line),
          focusedBorder: outline(AppColors.primary, 1.5),
        ),
      ),
      child: AlertDialog(
        backgroundColor: surface,
        title: Text(
          widget.existing == null
              ? 'Add payment method'
              : 'Edit payment method',
        ),
        content: SizedBox(
          width: 440,
          child: SingleChildScrollView(
            child: Form(
              key: _form,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AppTextField(
                    controller: _name,
                    label: 'Payment name',
                    hint: 'e.g. ABA Bank Transfer',
                    validator: _required,
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<PaymentMethod>(
                    initialValue: _method,
                    isExpanded: true,
                    dropdownColor: surface,
                    decoration: const InputDecoration(
                      labelText: 'Payment integration',
                    ),
                    items: [
                      for (final type in PaymentMethod.values)
                        DropdownMenuItem(value: type, child: Text(type.label)),
                    ],
                    onChanged: (value) =>
                        setState(() => _method = value ?? _method),
                  ),
                  const SizedBox(height: 16),
                  AppTextField(
                    controller: _provider,
                    label: 'Provider',
                    hint: 'e.g. ABA Bank',
                    validator: _required,
                  ),
                  const SizedBox(height: 16),
                  AppTextField(
                    controller: _account,
                    label: 'Public account information',
                    hint: 'e.g. Account name: My Shop',
                    maxLines: 2,
                  ),
                  const SizedBox(height: 16),
                  AppTextField(
                    controller: _display,
                    label: 'Checkout instructions',
                    hint: 'e.g. Scan the QR code, then keep your receipt',
                    maxLines: 2,
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'These details are shown at checkout. Do not enter passwords or API keys. Gateway processing uses the existing integration.',
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Enabled'),
                    value: _enabled,
                    activeThumbColor: Colors.white,
                    activeTrackColor: AppColors.primary,
                    onChanged: (value) => setState(() => _enabled = value),
                  ),
                ],
              ),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: _submit,
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
            ),
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}