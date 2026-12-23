import 'dart:convert';

import '../models/order.dart';
import 'auth_store.dart';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';

import '../core/branding.dart';
import '../core/utils/l10n.dart';

class SettingsStore extends ChangeNotifier {
  SettingsStore(this._prefs) {
    final savedMethods = _prefs.getString('paymentMethods');
    _paymentMethods = [
      for (final method in PaymentMethod.values)
        PaymentMethodConfiguration(
          id: method.name,
          name: method.label,
          method: method,
          provider: method.label,
          displayInformation: method.checkoutDescription,
        ),
    ];
    if (savedMethods != null) {
      try {
        _paymentMethods = (jsonDecode(savedMethods) as List)
            .map(
              (value) => PaymentMethodConfiguration.fromJson(
                value as Map<String, dynamic>,
              ),
            )
            .toList();
      } catch (_) {
        // Preserve the saved value for recovery; never silently replace it.
        _paymentMethods = [];
      }
    }
    final t = _prefs.getString('theme') ?? 'light';
    themeMode = switch (t) {
      'dark' => ThemeMode.dark,
      'system' => ThemeMode.system,
      _ => ThemeMode.light,
    };
    language = _prefs.getString('lang') ?? 'en';
    if (!supportedLanguages.containsKey(language)) language = 'en';
    Lang.code = language;
    Intl.defaultLocale = language == 'en' ? 'en_US' : language;
    pushNotifications = _prefs.getBool('push') ?? true;
    orderUpdates = _prefs.getBool('orderUpdates') ?? true;
    promoEmails = _prefs.getBool('promo') ?? false;
    onboarded = _prefs.getBool('onboarded') ?? false;
    history = _prefs.getStringList('searchHistory') ?? [];
    lowStockThreshold = _prefs.getInt('lowStock') ?? 10;
    storeName = _prefs.getString('storeName') ?? Brand.fullName;
    currencyNote =
        _prefs.getString('storeEmail') ?? 'support@ecommercefashion.example';
    taxPercent = _prefs.getDouble('tax') ?? 0;
    freeShippingOver = _prefs.getDouble('freeShip') ?? 150;
  }

  final SharedPreferences _prefs;
  late ThemeMode themeMode;
  late String language;
  late bool pushNotifications;
  late bool orderUpdates;
  late bool promoEmails;
  late bool onboarded;
  late List<String> history;
  late int lowStockThreshold;
  late String storeName;
  late String currencyNote; // store support email
  late double taxPercent;
  late double freeShippingOver;

  late List<PaymentMethodConfiguration> _paymentMethods;
  List<PaymentMethodConfiguration> get paymentMethods =>
      List.unmodifiable(_paymentMethods);
  List<PaymentMethodConfiguration> get activePaymentMethods =>
      _paymentMethods.where((method) => method.enabled).toList();

  PaymentMethodConfiguration? activePaymentMethod(String? id) =>
      activePaymentMethods.where((method) => method.id == id).firstOrNull;

  Future<void> savePaymentMethod(
    PaymentMethodConfiguration method,
    AuthStore auth,
  ) async {
    if (auth.current?.isAdmin != true || auth.current!.blocked) {
      throw StateError('Administrator access required.');
    }
    if (method.id.isEmpty ||
        method.name.trim().isEmpty ||
        method.provider.trim().isEmpty) {
      throw ArgumentError('Payment name and provider are required.');
    }
    if (_paymentMethods.any(
      (other) =>
          other.id != method.id &&
          other.name.toLowerCase() == method.name.toLowerCase(),
    )) {
      throw ArgumentError('A payment method with this name already exists.');
    }
    final updated = [..._paymentMethods];
    final index = updated.indexWhere((entry) => entry.id == method.id);
    if (index < 0) {
      updated.add(method);
    } else {
      updated[index] = method;
    }
    if (!await _prefs.setString(
      'paymentMethods',
      jsonEncode(updated.map((entry) => entry.toJson()).toList()),
    )) {
      throw StateError('Could not save payment methods.');
    }
    _paymentMethods = updated;
    notifyListeners();
  }

  bool get isDark => themeMode == ThemeMode.dark;

  void setTheme(ThemeMode m) {
    themeMode = m;
    _prefs.setString('theme', m.name);
    notifyListeners();
  }

  void setLanguage(String code) {
    language = code;
    Lang.code = code;
    Intl.defaultLocale = code == 'en' ? 'en_US' : code;
    _prefs.setString('lang', code);
    notifyListeners();
  }

  void setPush(bool v) {
    pushNotifications = v;
    _prefs.setBool('push', v);
    notifyListeners();
  }

  void setOrderUpdates(bool v) {
    orderUpdates = v;
    _prefs.setBool('orderUpdates', v);
    notifyListeners();
  }

  void setPromo(bool v) {
    promoEmails = v;
    _prefs.setBool('promo', v);
    notifyListeners();
  }

  void setOnboarded() {
    onboarded = true;
    _prefs.setBool('onboarded', true);
  }

  void addSearch(String q) {
    final s = q.trim();
    if (s.isEmpty) return;
    history.removeWhere((e) => e.toLowerCase() == s.toLowerCase());
    history.insert(0, s);
    if (history.length > 10) history = history.sublist(0, 10);
    _prefs.setStringList('searchHistory', history);
    notifyListeners();
  }

  void removeSearch(String q) {
    history.remove(q);
    _prefs.setStringList('searchHistory', history);
    notifyListeners();
  }

  void clearHistory() {
    history = [];
    _prefs.remove('searchHistory');
    notifyListeners();
  }

  void saveAdminSettings({
    required String name,
    required String email,
    required int lowStock,
    required double tax,
    required double freeShip,
  }) {
    storeName = name;
    currencyNote = email;
    lowStockThreshold = lowStock;
    taxPercent = tax;
    freeShippingOver = freeShip;
    _prefs.setString('storeName', name);
    _prefs.setString('storeEmail', email);
    _prefs.setInt('lowStock', lowStock);
    _prefs.setDouble('tax', tax);
    _prefs.setDouble('freeShip', freeShip);
    notifyListeners();
  }
}
