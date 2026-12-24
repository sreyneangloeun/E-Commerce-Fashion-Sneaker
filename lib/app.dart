import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/branding.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/holiday_theme.dart';
import 'features/auth/splash_screen.dart';
import 'services/auth_store.dart';
import 'services/cart_store.dart';
import 'services/catalog_store.dart';
import 'services/order_store.dart';
import 'services/settings_store.dart';

class SoleApp extends StatelessWidget {
  final SharedPreferences prefs;
  const SoleApp({super.key, required this.prefs});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => SettingsStore(prefs)),
        ChangeNotifierProvider(create: (_) => AuthStore(prefs)),
        ChangeNotifierProvider(create: (_) => CatalogStore()),
        ChangeNotifierProvider(
          create: (c) =>
              CartStore(c.read<CatalogStore>(), c.read<SettingsStore>(), prefs),
        ),
        ChangeNotifierProvider(
          create: (c) =>
              OrderStore(c.read<CatalogStore>(), c.read<AuthStore>()),
        ),
      ],
      child: Consumer<SettingsStore>(
        builder: (_, s, _) {
          final holiday = HolidayTheme.current();
          return MaterialApp(
            title: Brand.fullName,
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light(holiday),
            darkTheme: AppTheme.dark(holiday),
            themeMode: s.themeMode,
            locale: Locale(s.language),
            supportedLocales: const [Locale('en'), Locale('km')],
            localizationsDelegates: const [
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            home: const SplashScreen(),
          );
        },
      ),
    );
  }
}
