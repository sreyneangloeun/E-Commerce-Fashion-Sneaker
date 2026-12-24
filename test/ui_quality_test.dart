import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:e_commerce/core/theme/app_theme.dart';
import 'package:e_commerce/core/theme/holiday_theme.dart';
import 'package:e_commerce/features/admin/admin_categories_screen.dart';
import 'package:e_commerce/features/admin/admin_coupons_screen.dart';
import 'package:e_commerce/features/admin/admin_customers_screen.dart';
import 'package:e_commerce/features/admin/admin_dashboard_screen.dart';
import 'package:e_commerce/features/admin/admin_inventory_screen.dart';
import 'package:e_commerce/features/admin/admin_orders_screen.dart';
import 'package:e_commerce/features/admin/admin_payments_screen.dart';
import 'package:e_commerce/features/admin/admin_payment_methods_screen.dart';
import 'package:e_commerce/features/admin/admin_products_screen.dart';
import 'package:e_commerce/features/admin/admin_product_form_screen.dart';
import 'package:e_commerce/features/admin/admin_reports_screen.dart';
import 'package:e_commerce/features/admin/admin_settings_screen.dart';
import 'package:e_commerce/features/auth/login_screen.dart';
import 'package:e_commerce/features/auth/register_screen.dart';
import 'package:e_commerce/features/auth/forgot_password_screen.dart';
import 'package:e_commerce/features/checkout/address_screens.dart';
import 'package:e_commerce/features/checkout/checkout_screen.dart';
import 'package:e_commerce/features/home/home_screen.dart';
import 'package:e_commerce/features/home/shop_screen.dart';
import 'package:e_commerce/features/orders/orders_screen.dart';
import 'package:e_commerce/features/payments/payment_history_screen.dart';
import 'package:e_commerce/features/product/product_list_screen.dart';
import 'package:e_commerce/features/product/search_screen.dart';
import 'package:e_commerce/features/profile/edit_profile_screen.dart';
import 'package:e_commerce/features/profile/notifications_screen.dart';
import 'package:e_commerce/features/profile/profile_screen.dart';
import 'package:e_commerce/features/profile/settings_screen.dart';
import 'package:e_commerce/features/profile/wishlist_screen.dart';
import 'package:e_commerce/services/auth_store.dart';
import 'package:e_commerce/services/cart_store.dart';
import 'package:e_commerce/services/catalog_store.dart';
import 'package:e_commerce/services/order_store.dart';
import 'package:e_commerce/services/settings_store.dart';

double contrast(Color a, Color b) {
  final x = a.computeLuminance(), y = b.computeLuminance();
  return x > y ? (x + .05) / (y + .05) : (y + .05) / (x + .05);
}

Future<Widget> harness(
  Widget page, {
  bool dark = false,
  double scale = 1,
}) async {
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  final settings = SettingsStore(prefs);
  final auth = AuthStore(prefs)..login('admin@demo.com', 'Admin123');
  final catalog = CatalogStore();
  final cart = CartStore(catalog, settings, prefs);
  final orders = OrderStore(catalog, auth);
  return MultiProvider(
    providers: [
      ChangeNotifierProvider(create: (_) => settings),
      ChangeNotifierProvider(create: (_) => auth),
      ChangeNotifierProvider(create: (_) => catalog),
      ChangeNotifierProvider(create: (_) => cart),
      ChangeNotifierProvider(create: (_) => orders),
    ],
    child: MaterialApp(
      theme: dark ? AppTheme.dark() : AppTheme.light(),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(scale)),
        child: child!,
      ),
      home: page,
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    await initializeDateFormatting();
    // Use the SDK's shipped font when available, avoiding Ahem's artificial
    // one-em-wide glyphs. No network or added production font dependency.
    final sdk = Platform.environment['FLUTTER_ROOT'];
    if (sdk != null) {
      final font = File(
        '$sdk/bin/cache/artifacts/material_fonts/roboto-regular.ttf',
      );
      if (font.existsSync()) {
        final loader = FontLoader('Roboto')
          ..addFont(Future.value(ByteData.sublistView(font.readAsBytesSync())));
        await loader.load();
      }
    }
  });

  test('holiday calendar selects themed holidays and normal dates', () {
    expect(HolidayTheme.current(DateTime(2026, 1, 1)).isHoliday, isFalse);
    expect(
      HolidayTheme.current(DateTime(2026, 2, 17)).title,
      'Happy Chinese New Year',
    );
    expect(
      HolidayTheme.current(DateTime(2026, 4, 14)).title,
      'Happy Khmer New Year',
    );
    expect(
      HolidayTheme.current(DateTime(2026, 10, 11)).title,
      'Happy Pchum Ben',
    );
    expect(
      HolidayTheme.current(DateTime(2026, 11, 25)).title,
      'Happy Water Festival',
    );
    expect(
      HolidayTheme.current(DateTime(2026, 12, 24)).title,
      'Merry Christmas',
    );
  });

  test('holiday palettes tint both themes without changing normal palette', () {
    final holiday = HolidayTheme.current(DateTime(2026, 4, 14));
    final normal = HolidayTheme.current(DateTime(2026, 1, 1));

    expect(AppTheme.light(holiday).colorScheme.primary, holiday.accent);
    expect(
      AppTheme.dark(holiday).colorScheme.primaryContainer,
      holiday.darkTint,
    );
    expect(AppTheme.light(normal).scaffoldBackgroundColor, AppColors.gray50);
    expect(AppTheme.light(normal).colorScheme.primary, const Color(0xFFDC2626));
  });

  test('foreground tokens meet AA on their intended surfaces', () {
    for (final brightness in Brightness.values) {
      final bg = brightness == Brightness.dark
          ? AppColors.darkCard
          : AppColors.white;
      for (final token in [
        AppColors.black,
        AppColors.gray400,
        AppColors.gray600,
        AppColors.primary,
        AppColors.success,
        AppColors.warning,
        AppColors.danger,
        AppColors.neutral,
        AppColors.info,
        AppColors.purple,
        AppColors.warningText,
      ]) {
        final fg = AppColors.foreground(token, brightness);
        expect(
          contrast(fg, bg),
          greaterThanOrEqualTo(4.5),
          reason: '$token on $bg',
        );
      }
    }
    expect(
      contrast(Colors.white, AppColors.primary),
      greaterThanOrEqualTo(4.5),
    );
  });

  test('status chip, disabled button, and outline colors remain visible', () {
    for (final brightness in Brightness.values) {
      final dark = brightness == Brightness.dark;
      final surface = dark ? AppColors.darkCard : AppColors.white;
      final theme = dark ? AppTheme.dark() : AppTheme.light();

      for (final token in [
        AppColors.primary,
        AppColors.success,
        AppColors.warning,
        AppColors.danger,
        AppColors.neutral,
        AppColors.info,
        AppColors.purple,
      ]) {
        final foreground = AppColors.foreground(token, brightness);
        final tint = foreground.withValues(alpha: dark ? 0.12 : 0.08);
        final chipBackground = Color.alphaBlend(tint, surface);
        expect(
          contrast(foreground, chipBackground),
          greaterThanOrEqualTo(4.5),
          reason: 'status $token on $chipBackground',
        );
      }

      final buttonStyle = theme.elevatedButtonTheme.style!;
      final disabledForeground = buttonStyle.foregroundColor!.resolve({
        WidgetState.disabled,
      })!;
      final disabledBackground = buttonStyle.backgroundColor!.resolve({
        WidgetState.disabled,
      })!;
      expect(
        contrast(disabledForeground, disabledBackground),
        greaterThanOrEqualTo(4.5),
        reason: 'disabled button, dark=$dark',
      );
      expect(
        contrast(theme.colorScheme.outline, surface),
        greaterThanOrEqualTo(3),
        reason: 'outline, dark=$dark',
      );
    }
  });

  for (final dark in [false, true]) {
    testWidgets(
      'chip labels remain readable in all selection states, dark=$dark',
      (tester) async {
        final theme = dark ? AppTheme.dark() : AppTheme.light();
        for (final selected in [true, false]) {
          final states = selected
              ? <WidgetState>{WidgetState.selected}
              : <WidgetState>{};
          final labelStyle = theme.chipTheme.labelStyle!;
          final style = labelStyle is WidgetStateTextStyle
              ? labelStyle.resolve(states)
              : labelStyle;
          final bg = theme.chipTheme.color!.resolve(states)!;
          expect(
            contrast(style.color!, bg),
            greaterThanOrEqualTo(4.5),
            reason: 'selected=$selected, dark=$dark',
          );
        }
      },
    );
  }

  final screens = <String, Widget>{
    'dashboard': const AdminDashboardScreen(),
    'products': const AdminProductsScreen(),
    'product form': const AdminProductFormScreen(),
    'orders': const AdminOrdersScreen(),
    'customers': const AdminCustomersScreen(),
    'inventory': const AdminInventoryScreen(),
    'categories': const AdminCategoriesScreen(),
    'coupons': const AdminCouponsScreen(),
    'payments': const AdminPaymentsScreen(),
    'payment methods': const AdminPaymentMethodsScreen(),
    'reports': const AdminReportsScreen(),
    'admin settings': const AdminSettingsScreen(),
    'login': const LoginScreen(),
    'register': const RegisterScreen(),
    'forgot password': const ForgotPasswordScreen(),
    'home': const HomeScreen(),
    'shop': const ShopScreen(),
    'catalog': const ProductListScreen(title: 'All products'),
    'search': const SearchScreen(),
    'checkout': const CheckoutScreen(),
    'addresses': const AddressListScreen(),
    'address form': const AddressFormScreen(),
    'my orders': const OrdersScreen(),
    'payment history': const PaymentHistoryScreen(),
    'profile': const ProfileScreen(),
    'edit profile': const EditProfileScreen(),
    'settings': const SettingsScreen(),
    'notifications': const NotificationsScreen(),
    'wishlist': const WishlistScreen(),
  };
  for (final config in [
    (320.0, false, 1.0),
    (768.0, false, 1.0),
    (1440.0, false, 1.0),
    (420.0, true, 1.3),
  ]) {
    for (final entry in screens.entries) {
      testWidgets(
        '${entry.key}: ${config.$1}px, dark=${config.$2}, scale=${config.$3}',
        (tester) async {
          await tester.binding.setSurfaceSize(Size(config.$1, 900));
          addTearDown(() => tester.binding.setSurfaceSize(null));
          await tester.pumpWidget(
            await harness(entry.value, dark: config.$2, scale: config.$3),
          );
          await tester.pump(const Duration(milliseconds: 300));
          expect(tester.takeException(), isNull);
          await tester.pumpWidget(const SizedBox.shrink());
          await tester.pump(const Duration(seconds: 1));
        },
      );
    }
  }

  testWidgets('adding a custom product color does not throw', (tester) async {
    await tester.pumpWidget(await harness(const AdminProductFormScreen()));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Colors'),
      400,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Custom').last);
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(TextButton, 'Add').last);
    await tester.pumpAndSettle();
    expect(find.text('Enter a color name.'), findsOneWidget);

    await tester.enterText(find.byType(TextField).last, 'Red');
    await tester.tap(find.widgetWithText(TextButton, 'Add').last);
    await tester.pumpAndSettle();
    expect(find.text('A color with this name already exists.'), findsOneWidget);

    await tester.enterText(find.byType(TextField).last, 'Lavender');
    await tester.tap(find.widgetWithText(TextButton, 'Add').last);
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Selected: Lavender'), findsOneWidget);
  });

  testWidgets('adding a custom product size validates and selects it', (
    tester,
  ) async {
    await tester.pumpWidget(await harness(const AdminProductFormScreen()));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Sizes'),
      400,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Shoes'));
    await tester.pumpAndSettle();
    final customSizeButton = find.text('Custom').first;
    await tester.ensureVisible(customSizeButton);
    await tester.pumpAndSettle();
    await tester.tap(customSizeButton);
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(TextButton, 'Add').last);
    await tester.pumpAndSettle();
    expect(find.text('Enter a size.'), findsOneWidget);

    await tester.enterText(find.byType(TextField).last, '38');
    await tester.tap(find.widgetWithText(TextButton, 'Add').last);
    await tester.pumpAndSettle();
    expect(find.text('This size is already added.'), findsOneWidget);

    await tester.enterText(find.byType(TextField).last, 'EU 42');
    await tester.tap(find.widgetWithText(TextButton, 'Add').last);
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('EU 42'), findsOneWidget);

    await tester.ensureVisible(find.text('Custom').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Custom').first);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'XS');
    await tester.tap(find.widgetWithText(TextButton, 'Add').last);
    await tester.pumpAndSettle();
    expect(find.text('This size is already added.'), findsOneWidget);
  });
}
