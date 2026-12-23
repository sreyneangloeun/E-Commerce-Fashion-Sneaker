import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:e_commerce/app.dart';
import 'package:e_commerce/core/branding.dart';

void main() {
  testWidgets('App boots to the splash screen', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(SoleApp(prefs: prefs));
    expect(
      find.byType(BrandLogo),
      findsOneWidget,
      reason: 'splash shows the brand logo',
    );
    // image loaders animate while loading, so pump a fixed time instead of settling
    await tester.pump(const Duration(seconds: 4));
    await tester.pump(const Duration(seconds: 1));
    expect(
      find.text('Skip'),
      findsOneWidget,
      reason: 'first run should reach onboarding',
    );
  });
}
