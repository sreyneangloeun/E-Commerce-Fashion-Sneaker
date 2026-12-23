import 'package:flutter/material.dart' hide Text;
import 'package:provider/provider.dart';

import '../../core/widgets/tr_text.dart';
import '../../core/widgets/widgets.dart';
import '../../core/utils/nav.dart';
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
    final form = GlobalKey<FormState>();
    final name = TextEditingController(text: existing?.name);
    final provider = TextEditingController(text: existing?.provider);
    final account = TextEditingController(text: existing?.accountInformation);
    final display = TextEditingController(text: existing?.displayInformation);
    var method = existing?.method ?? PaymentMethod.values.first;
    var enabled = existing?.enabled ?? true;
    final result = await showDialog<PaymentMethodConfiguration>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (_, update) => AlertDialog(
          title: Text(
            existing == null ? 'Add payment method' : 'Edit payment method',
          ),
          content: SizedBox(
            width: 440,
            child: SingleChildScrollView(
              child: Form(
                key: form,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AppTextField(
                      controller: name,
                      label: 'Payment name',
                      validator: (value) =>
                          (value ?? '').trim().isEmpty ? 'Required' : null,
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<PaymentMethod>(
                      initialValue: method,
                      decoration: const InputDecoration(
                        labelText: 'Payment integration',
                      ),
                      items: [
                        for (final type in PaymentMethod.values)
                          DropdownMenuItem(
                            value: type,
                            child: Text(type.label),
                          ),
                      ],
                      onChanged: (value) =>
                          update(() => method = value ?? method),
                    ),
                    const SizedBox(height: 16),
                    AppTextField(
                      controller: provider,
                      label: 'Provider',
                      validator: (value) =>
                          (value ?? '').trim().isEmpty ? 'Required' : null,
                    ),
                    const SizedBox(height: 16),
                    AppTextField(
                      controller: account,
                      label: 'Public account information',
                      maxLines: 2,
                    ),
                    const SizedBox(height: 16),
                    AppTextField(
                      controller: display,
                      label: 'Checkout instructions',
                      maxLines: 2,
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'These details are shown at checkout. Do not enter passwords or API keys. Gateway processing uses the existing integration.',
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Enabled'),
                      value: enabled,
                      onChanged: (value) => update(() => enabled = value),
                    ),
                  ],
                ),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                if (!form.currentState!.validate()) return;
                Navigator.pop(
                  dialogContext,
                  PaymentMethodConfiguration(
                    id:
                        existing?.id ??
                        'payment-${DateTime.now().microsecondsSinceEpoch}',
                    name: name.text.trim(),
                    method: method,
                    provider: provider.text.trim(),
                    accountInformation: account.text.trim(),
                    displayInformation: display.text.trim(),
                    enabled: enabled,
                  ),
                );
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
    // Wait for the dialog's closing animation before disposing its controllers.
    await Future<void>.delayed(const Duration(milliseconds: 250));
    for (final controller in [name, provider, account, display]) {
      controller.dispose();
    }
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
                                color: Theme.of(context).colorScheme.primary,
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
                          Text('${method.provider} ? ${method.method.label}'),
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
