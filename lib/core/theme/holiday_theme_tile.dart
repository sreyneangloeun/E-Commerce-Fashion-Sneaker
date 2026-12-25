import 'package:flutter/material.dart' hide Text;

import '../utils/nav.dart';
import '../widgets/tr_text.dart';
import '../widgets/widgets.dart';
import 'app_theme.dart';
import 'holiday_effect.dart';
import 'holiday_theme.dart';

/// A settings row that opens the theme page. Add it to any settings screen.
class HolidayThemeTile extends StatelessWidget {
  const HolidayThemeTile({super.key});

  @override
  Widget build(BuildContext context) {
    return SettingsTile(
      icon: Icons.palette_outlined,
      title: 'App theme',
      onTap: () => push(context, const ThemePickerScreen()),
    );
  }
}

/// The user taps a preview card to choose a theme.
class ThemePickerScreen extends StatelessWidget {
  const ThemePickerScreen({super.key});

  // Value saved, label shown, preview icon. Null means automatic.
  static const List<(String?, String, IconData)> _options = [
    (null, 'Automatic', Icons.event_rounded),
    ('normal', 'Classic Red', Icons.storefront_rounded),
    ('christmas', 'Christmas', Icons.park_rounded),
    ('chinese', 'Chinese New Year', Icons.celebration_rounded),
    ('khmer', 'Khmer New Year', Icons.local_florist_rounded),
    ('pchumben', 'Pchum Ben', Icons.spa_rounded),
    ('water', 'Water Festival', Icons.sailing_rounded),
    ('newyear', 'New Year', Icons.auto_awesome),
    ('valentine', 'Valentine', Icons.favorite_rounded),
    ('sakura', 'Spring Bloom', Icons.local_florist_rounded),
    ('galaxy', 'Galaxy Night', Icons.nightlight_round),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('App theme')),
      body: ResponsiveBody(
        maxWidth: 720,
        child: ValueListenableBuilder<String?>(
          valueListenable: HolidayTheme.notifier,
          builder: (context, selected, _) => GridView.builder(
            padding: const EdgeInsets.all(20),
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 200,
              mainAxisExtent: 160,
              mainAxisSpacing: 14,
              crossAxisSpacing: 14,
            ),
            itemCount: _options.length,
            itemBuilder: (context, i) {
              final (value, label, icon) = _options[i];
              return _card(context, value, label, icon, selected == value);
            },
          ),
        ),
      ),
    );
  }

  Widget _card(
      BuildContext context,
      String? value,
      String label,
      IconData icon,
      bool selected,
      ) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final look = HolidayTheme.preview(value);

    return Semantics(
      button: true,
      selected: selected,
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => HolidayTheme.choose(value),
        child: HolidayEffect(
          theme: look,
          count: 10,
          child: Container(
            width: double.infinity,
            height: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  isDark ? look.darkTint : look.tint,
                  cardColor(context),
                ],
              ),
              border: Border.all(
                color: selected ? AppColors.primary : borderColor(context),
                width: selected ? 2.5 : 1,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (value != null && look.emojis.isNotEmpty)
                  Text(look.emojis.first, style: const TextStyle(fontSize: 38))
                else
                  Icon(
                    icon,
                    size: 38,
                    color: AppColors.foreground(look.accent, theme.brightness),
                  ),
                const SizedBox(height: 10),
                Text(
                  label,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                Icon(
                  selected
                      ? Icons.check_circle_rounded
                      : Icons.radio_button_unchecked_rounded,
                  size: 22,
                  color: selected
                      ? AppColors.primary
                      : theme.colorScheme.onSurfaceVariant,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}