import 'package:flutter/material.dart' hide Text;

import '../../core/widgets/tr_text.dart';
import '../../core/branding.dart';

import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/l10n.dart';
import '../../core/utils/nav.dart';
import '../../core/widgets/widgets.dart';
import '../../services/auth_store.dart';
import '../../services/settings_store.dart';
import '../../core/theme/holiday_theme_tile.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final s = context.watch<SettingsStore>();
    Widget head(String t) => Padding(
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 6),
      child: Text(
        t.toUpperCase(),
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w800,
          color: AppColors.gray400,
          letterSpacing: 1.2,
        ),
      ),
    );
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('Settings'))),
      body: ResponsiveBody(
        maxWidth: 840,
        child: ListView(
          children: [
            head(context.tr('Appearance')),
            SettingsTile(
              icon: Icons.dark_mode_outlined,
              title: context.tr('Dark mode'),
              trailing: Switch(
                value: s.themeMode == ThemeMode.dark,
                onChanged: (v) =>
                    s.setTheme(v ? ThemeMode.dark : ThemeMode.light),
              ),
            ),
            SettingsTile(
              icon: Icons.phone_android_rounded,
              title: 'Follow system theme',
              trailing: Switch(
                value: s.themeMode == ThemeMode.system,
                onChanged: (v) =>
                    s.setTheme(v ? ThemeMode.system : ThemeMode.light),
              ),
            ),
            SettingsTile(
              icon: Icons.language_rounded,
              title: context.tr('Language'),
              subtitle: supportedLanguages[s.language],
              onTap: () => push(context, const HolidayThemeTile(),),
            ),
            head('Notifications'),
            SettingsTile(
              icon: Icons.notifications_active_outlined,
              title: 'Push notifications',
              trailing: Switch(
                value: s.pushNotifications,
                onChanged: s.setPush,
              ),
            ),
            SettingsTile(
              icon: Icons.local_shipping_outlined,
              title: 'Order updates',
              trailing: Switch(
                value: s.orderUpdates,
                onChanged: s.setOrderUpdates,
              ),
            ),
            SettingsTile(
              icon: Icons.local_offer_outlined,
              title: 'Promotions & offers',
              trailing: Switch(value: s.promoEmails, onChanged: s.setPromo),
            ),
            head(context.tr('Account')),
            SettingsTile(
              icon: Icons.lock_outline_rounded,
              title: 'Change password',
              onTap: () => showChangePassword(context),
            ),
            SettingsTile(
              icon: Icons.history_rounded,
              title: 'Clear search history',
              onTap: () {
                s.clearHistory();
                snack(context, 'Search history cleared');
              },
            ),
            head('About'),
            const SettingsTile(
              icon: Icons.info_outline_rounded,
              title: 'E-Commerce Fashion & Sneaker',
              subtitle: 'Version 1.0.0 · frontend demo build',
            ),
            const SizedBox(height: 24),
            const Center(child: BrandLogo.lockup(height: 40)),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }
}

void showChangePassword(BuildContext context) {
  final form = GlobalKey<FormState>();
  final old = TextEditingController();
  final pw = TextEditingController();
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    builder: (ctx) => Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        4,
        20,
        20 + MediaQuery.viewInsetsOf(ctx).bottom,
      ),
      child: Form(
        key: form,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Change password', style: Theme.of(ctx).textTheme.titleLarge),
            const SizedBox(height: 18),
            AppTextField(
              controller: old,
              label: 'Current password',
              obscure: true,
              icon: Icons.lock_outline,
              validator: (v) => (v ?? '').isEmpty ? 'Required' : null,
            ),
            const SizedBox(height: 14),
            AppTextField(
              controller: pw,
              label: 'New password',
              obscure: true,
              icon: Icons.lock_reset_rounded,
              validator: (v) {
                final s = v ?? '';
                if (s.length < 8) return 'At least 8 characters';
                if (!RegExp(r'[A-Za-z]').hasMatch(s) ||
                    !RegExp(r'\d').hasMatch(s)) {
                  return 'Use letters and numbers';
                }
                return null;
              },
            ),
            const SizedBox(height: 18),
            PrimaryButton(
              'Update password',
              onPressed: () {
                if (!form.currentState!.validate()) return;
                final err = context.read<AuthStore>().changePassword(
                  old.text,
                  pw.text,
                );
                if (err != null) {
                  snack(ctx, err, error: true);
                  return;
                }
                Navigator.pop(ctx);
                snack(context, 'Password updated');
              },
            ),
          ],
        ),
      ),
    ),
  ).whenComplete(() {
    old.dispose();
    pw.dispose();
  });
}

class LanguageScreen extends StatelessWidget {
  const LanguageScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final s = context.watch<SettingsStore>();
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('Language'))),
      body: ResponsiveBody(
        maxWidth: 840,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            for (final e in supportedLanguages.entries)
              ChoiceTile(
                selected: s.language == e.key,
                onTap: () {
                  s.setLanguage(e.key);
                  snack(context, 'Language set to ${e.value}');
                },
                icon: Icons.translate_rounded,
                title: e.value,
              ),
            const SizedBox(height: 8),
            Text(
              'Choose the language used across the app.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}
