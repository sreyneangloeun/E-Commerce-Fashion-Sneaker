import 'package:flutter/material.dart' as m;
import 'package:flutter/material.dart' hide Text;
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:e_commerce/app.dart';

final _latin = RegExp(r'[A-Za-z]{3,}');
final _seen = <String>{};

void _scan(String where) {
  for (final w
      in find.byType(m.Text).evaluate().map((e) => e.widget as m.Text)) {
    final t = w.data ?? w.textSpan?.toPlainText() ?? '';
    if (_latin.hasMatch(t)) _seen.add('[$where] ${t.replaceAll('\n', '\\n')}');
  }
}

/// Overflow reports are ignored (the Ahem test font is far wider than real
/// fonts, so they are not meaningful); every other error still fails the test.
void _ignoreOverflow() {
  final orig = FlutterError.onError;
  FlutterError.onError = (d) {
    if (d.exceptionAsString().contains('overflowed')) return;
    orig?.call(d);
  };
  addTearDown(() => FlutterError.onError = orig);
}

Future<void> _settle(WidgetTester t) async {
  await t.pump(const Duration(milliseconds: 600));
  await t.pump(const Duration(milliseconds: 600));
}

Future<void> _login(WidgetTester t, String email, String pw) async {
  final fields = find.byType(TextFormField);
  await t.enterText(fields.at(0), email);
  await t.enterText(fields.at(1), pw);
  await t.tap(find.text('ចូលគណនី').last);
  await _settle(t);
  await t.pump(const Duration(seconds: 2));
}

void main() {
  setUpAll(() => initializeDateFormatting());

  testWidgets('Khmer: customer screens', (t) async {
    _ignoreOverflow();
    SharedPreferences.setMockInitialValues({'lang': 'km', 'onboarded': true});
    final prefs = await SharedPreferences.getInstance();
    await t.binding.setSurfaceSize(const Size(420, 900));
    await t.pumpWidget(SoleApp(prefs: prefs));
    await t.pump(const Duration(seconds: 3));
    await _settle(t);
    _scan('login');
    await _login(t, 'customer@demo.com', 'Customer123');
    _scan('home');
    expect(
      find.text('ទំព័រដើម'),
      findsWidgets,
      reason: 'bottom nav should be Khmer',
    );
    final cn = find
        .descendant(
          of: find.byType(BottomNavigationBar),
          matching: find.byType(Icon),
        )
        .evaluate()
        .length;
    for (var i = 0; i < cn; i++) {
      await t.tap(
        find
            .descendant(
              of: find.byType(BottomNavigationBar),
              matching: find.byType(Icon),
            )
            .at(i),
      );
      await _settle(t);
      _scan('cust-tab$i');
    }
    // dump what we found
    // ignore: avoid_print
    print('KM_LEFTOVER_CUSTOMER:\n${_seen.join('\n')}');
  });

  testWidgets('Khmer: admin screens', (t) async {
    _ignoreOverflow();
    _seen.clear();
    SharedPreferences.setMockInitialValues({'lang': 'km', 'onboarded': true});
    final prefs = await SharedPreferences.getInstance();
    await t.binding.setSurfaceSize(const Size(420, 900));
    await t.pumpWidget(SoleApp(prefs: prefs));
    await t.pump(const Duration(seconds: 3));
    await _settle(t);
    await _login(t, 'admin@demo.com', 'Admin123');
    _scan('admin-dashboard');
    final navIcons = find.descendant(
      of: find.byType(BottomNavigationBar),
      matching: find.byType(Icon),
    );
    final n = navIcons.evaluate().length;
    for (var i = 0; i < n; i++) {
      await t.tap(
        find
            .descendant(
              of: find.byType(BottomNavigationBar),
              matching: find.byType(Icon),
            )
            .at(i),
      );
      await _settle(t);
      _scan('admin-tab$i');
    }
    // ignore: avoid_print
    print('KM_LEFTOVER_ADMIN:\n${_seen.join('\n')}');
  });
}
