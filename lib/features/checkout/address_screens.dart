import 'package:flutter/material.dart' hide Text;

import '../../core/widgets/tr_text.dart';

import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/nav.dart';
import '../../core/widgets/widgets.dart';
import '../../models/user.dart';
import '../../services/auth_store.dart';

class AddressListScreen extends StatelessWidget {
  /// When true, tapping an address returns it to the caller.
  final bool select;
  final String? selectedId;
  const AddressListScreen({super.key, this.select = false, this.selectedId});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthStore>();
    final list = auth.current?.addresses ?? const <Address>[];
    final accent = AppColors.foreground(
      AppColors.primary,
      Theme.of(context).brightness,
    );
    final errorAccent = AppColors.foreground(
      AppColors.danger,
      Theme.of(context).brightness,
    );
    return Scaffold(
      appBar: AppBar(title: Text(select ? 'Choose address' : 'My addresses')),
      body: ResponsiveBody(
        maxWidth: 840,
        child: list.isEmpty
            ? EmptyState(
                icon: Icons.location_on_outlined,
                title: 'No addresses yet',
                message: 'Add a delivery address to check out faster.',
                action: 'Add address',
                onAction: () => push(context, const AddressFormScreen()),
              )
            : ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
                children: [
                  for (final a in list)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: AppCard(
                        onTap: select ? () => Navigator.pop(context, a) : null,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  a.label == 'Work'
                                      ? Icons.work_outline
                                      : Icons.home_outlined,
                                  color: accent,
                                  size: 20,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  a.label,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                if (a.isDefault)
                                  const StatusChip(
                                    'Default',
                                    AppColors.success,
                                  ),
                                const Spacer(),
                                if (select && a.id == selectedId)
                                  Icon(
                                    Icons.check_circle_rounded,
                                    color: accent,
                                  ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Text(
                              a.name,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              a.full,
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                            Text(
                              a.phone,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                TextButton.icon(
                                  onPressed: () => push(
                                    context,
                                    AddressFormScreen(existing: a),
                                  ),
                                  icon: const Icon(
                                    Icons.edit_outlined,
                                    size: 16,
                                  ),
                                  label: const Text('Edit'),
                                ),
                                if (!a.isDefault)
                                  TextButton(
                                    onPressed: () {
                                      auth.saveAddress(
                                        a.copyWith(isDefault: true),
                                      );
                                      snack(context, 'Default address updated');
                                    },
                                    child: const Text('Set default'),
                                  ),
                                const Spacer(),
                                IconButton(
                                  icon: Icon(
                                    Icons.delete_outline,
                                    color: errorAccent,
                                  ),
                                  onPressed: () async {
                                    if (await confirm(
                                      context,
                                      'Delete address?',
                                      a.full,
                                      action: 'Delete',
                                      danger: true,
                                    )) {
                                      auth.deleteAddress(a.id);
                                    }
                                  },
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
      ),
      floatingActionButton: list.isEmpty
          ? null
          : FloatingActionButton.extended(
              onPressed: () => push(context, const AddressFormScreen()),
              backgroundColor: AppColors.orange,
              foregroundColor: Colors.white,
              icon: const Icon(Icons.add_location_alt_outlined),
              label: const Text('Add address'),
            ),
    );
  }
}

class AddressFormScreen extends StatefulWidget {
  final Address? existing;
  const AddressFormScreen({super.key, this.existing});
  @override
  State<AddressFormScreen> createState() => _AddressFormScreenState();
}

class _AddressFormScreenState extends State<AddressFormScreen> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(
    text:
        widget.existing?.name ?? context.read<AuthStore>().current?.name ?? '',
  );
  late final _phone = TextEditingController(
    text:
        widget.existing?.phone ??
        context.read<AuthStore>().current?.phone ??
        '',
  );
  late final _line = TextEditingController(text: widget.existing?.line ?? '');
  late final _city = TextEditingController(text: widget.existing?.city ?? '');
  late String _label = widget.existing?.label ?? 'Home';
  late bool _default = widget.existing?.isDefault ?? false;

  @override
  void dispose() {
    for (final c in [_name, _phone, _line, _city]) {
      c.dispose();
    }
    super.dispose();
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    final a = Address(
      id: widget.existing?.id ?? 'a-${DateTime.now().millisecondsSinceEpoch}',
      label: _label,
      name: _name.text.trim(),
      phone: _phone.text.trim(),
      line: _line.text.trim(),
      city: _city.text.trim(),
      isDefault: _default,
    );
    context.read<AuthStore>().saveAddress(a);
    Navigator.pop(context, a);
    snack(context, 'Address saved');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.existing == null ? 'New address' : 'Edit address'),
      ),
      body: ResponsiveBody(
        maxWidth: 840,
        child: Form(
          key: _form,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Wrap(
                spacing: 10,
                children: [
                  for (final l in ['Home', 'Work', 'Other'])
                    ChoiceChip(
                      label: Text(l),
                      selected: _label == l,
                      onSelected: (_) => setState(() => _label = l),
                    ),
                ],
              ),
              const SizedBox(height: 20),
              AppTextField(
                controller: _name,
                label: 'Full name',
                icon: Icons.person_outline,
                validator: (v) =>
                    (v ?? '').trim().length < 2 ? 'Enter a name' : null,
              ),
              const SizedBox(height: 16),
              AppTextField(
                controller: _phone,
                label: 'Phone',
                icon: Icons.phone_outlined,
                keyboard: TextInputType.phone,
                validator: (v) =>
                    RegExp(r'^[+\d][\d\s-]{7,}$').hasMatch((v ?? '').trim())
                    ? null
                    : 'Enter a valid phone',
              ),
              const SizedBox(height: 16),
              AppTextField(
                controller: _line,
                label: 'Street address',
                icon: Icons.home_outlined,
                validator: (v) => (v ?? '').trim().length < 5
                    ? 'Enter your street address'
                    : null,
              ),
              const SizedBox(height: 16),
              AppTextField(
                controller: _city,
                label: 'City / Province',
                icon: Icons.location_city_outlined,
                validator: (v) =>
                    (v ?? '').trim().isEmpty ? 'Enter your city' : null,
              ),
              const SizedBox(height: 8),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text(
                  'Set as default address',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                value: _default,
                onChanged: (v) => setState(() => _default = v),
              ),
              const SizedBox(height: 16),
              PrimaryButton('Save address', onPressed: _save),
            ],
          ),
        ),
      ),
    );
  }
}
