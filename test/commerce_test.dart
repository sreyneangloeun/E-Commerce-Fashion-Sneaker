import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:e_commerce/features/checkout/checkout_screen.dart';
import 'package:e_commerce/features/payments/invoice_screen.dart';
import 'package:e_commerce/features/product/product_detail_screen.dart';

import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:pdf/pdf.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:e_commerce/models/order.dart';
import 'package:e_commerce/services/auth_store.dart';
import 'package:e_commerce/services/cart_store.dart';
import 'package:e_commerce/services/catalog_store.dart';
import 'package:e_commerce/services/google_auth_service.dart';
import 'package:e_commerce/services/invoice_service.dart';
import 'package:e_commerce/services/order_store.dart';
import 'package:e_commerce/services/settings_store.dart';

Future<
  ({CatalogStore catalog, AuthStore auth, CartStore cart, OrderStore orders})
>
_setup() async {
  TestWidgetsFlutterBinding.ensureInitialized();
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  final settings = SettingsStore(prefs);
  final auth = AuthStore(prefs);
  final catalog = CatalogStore();
  final cart = CartStore(catalog, settings, prefs);
  final orders = OrderStore(catalog, auth);
  return (catalog: catalog, auth: auth, cart: cart, orders: orders);
}

void main() {
  testWidgets('submitting product feedback adds the review and closes sheet', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(800, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final s = await _setup();
    final settings = SettingsStore(await SharedPreferences.getInstance());
    final customer = s.auth.customers.first;
    s.auth.login(customer.email, customer.password);
    final product = s.catalog.products.first;

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: settings),
          ChangeNotifierProvider.value(value: s.auth),
          ChangeNotifierProvider.value(value: s.catalog),
          ChangeNotifierProvider.value(value: s.cart),
        ],
        child: MaterialApp(home: ProductDetailScreen(productId: product.id)),
      ),
    );
    await tester.pump(const Duration(seconds: 1));
    final writeReview = find.widgetWithText(TextButton, 'Write review');
    await tester.ensureVisible(writeReview.at(0));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(writeReview.at(0));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.enterText(find.byType(TextField), 'Great product quality');
    await tester.pump(const Duration(milliseconds: 300));
    await tester.ensureVisible(find.text('Submit review'));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('Submit review'));
    await tester.pump(const Duration(seconds: 1));

    expect(
      s.catalog.reviewsOf(product.id).first.comment,
      'Great product quality',
    );
    expect(tester.takeException(), isNull);
  });

  test('profile photo persists per account and can be removed', () async {
    final s = await _setup();
    final prefs = await SharedPreferences.getInstance();
    final user = s.auth.customers.first;
    final png = base64Decode(
      'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAwMCAO+jOfoAAAAASUVORK5CYII=',
    );
    final photo = Uri.dataFromBytes(png, mimeType: 'image/png').toString();
    await expectLater(s.auth.updateProfilePhoto(photo), throwsStateError);
    s.auth.login(user.email, user.password);
    await expectLater(
      s.auth.updateProfilePhoto('https://example.test/photo.png'),
      throwsArgumentError,
    );
    await s.auth.updateProfilePhoto(photo);
    expect(s.auth.current!.photoUrl, photo);
    final restored = AuthStore(prefs);
    expect(restored.current!.photoUrl, photo);
    restored.logout();
    final other = restored.customers.firstWhere((entry) => entry.id != user.id);
    restored.login(other.email, other.password);
    expect(restored.current!.photoUrl, isNot(photo));
    restored.logout();
    restored.login(user.email, user.password);
    await restored.updateProfilePhoto(null);
    expect(AuthStore(prefs).current!.photoUrl, '');
  });

  test(
    'payment configuration persists and requires an administrator',
    () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final settings = SettingsStore(prefs);
      final auth = AuthStore(prefs);
      final admin = auth.users.firstWhere((user) => user.isAdmin);
      const method = PaymentMethodConfiguration(
        id: 'custom-cod',
        name: 'Pay on arrival',
        method: PaymentMethod.cod,
        provider: 'Store',
        accountInformation: 'Front desk',
        displayInformation: 'Pay at delivery',
      );
      await expectLater(
        settings.savePaymentMethod(method, auth),
        throwsStateError,
      );
      expect(auth.login(admin.email, admin.password), isNull);
      await settings.savePaymentMethod(method, auth);
      final restored = SettingsStore(prefs);
      expect(
        restored.activePaymentMethod(method.id)?.accountInformation,
        'Front desk',
      );
      await settings.savePaymentMethod(
        PaymentMethodConfiguration.fromJson({
          ...method.toJson(),
          'enabled': false,
        }),
        auth,
      );
      expect(SettingsStore(prefs).activePaymentMethod(method.id), isNull);
      expect(SettingsStore(prefs).paymentMethods.last.name, method.name);
    },
  );

  testWidgets('checkout reflects configured names and disabled methods', (
    tester,
  ) async {
    final s = await _setup();
    final prefs = await SharedPreferences.getInstance();
    final settings = SettingsStore(prefs);
    final admin = s.auth.users.firstWhere((user) => user.isAdmin);
    s.auth.login(admin.email, admin.password);
    for (final method in settings.paymentMethods) {
      await settings.savePaymentMethod(
        PaymentMethodConfiguration.fromJson({
          ...method.toJson(),
          'enabled': false,
        }),
        s.auth,
      );
    }
    const configured = PaymentMethodConfiguration(
      id: 'store-cod',
      name: 'Pay at your door',
      method: PaymentMethod.cod,
      provider: 'Store',
      displayInformation: 'Have payment ready',
    );
    await settings.savePaymentMethod(configured, s.auth);
    final customer = s.auth.customers.first;
    s.auth.login(customer.email, customer.password);
    final product = s.catalog.products.first;
    s.cart.add(
      product,
      size: product.sizes.first,
      colorName: product.colors.first.name,
    );
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: settings),
          ChangeNotifierProvider.value(value: s.auth),
          ChangeNotifierProvider.value(value: s.cart),
          ChangeNotifierProvider.value(value: s.catalog),
          ChangeNotifierProvider.value(value: s.orders),
        ],
        child: const MaterialApp(home: CheckoutScreen()),
      ),
    );
    await tester.scrollUntilVisible(find.text(configured.name), 250);
    expect(find.text(configured.name), findsOneWidget);
    expect(find.text('ABA Bank'), findsNothing);
    s.auth.login(admin.email, admin.password);
    await settings.savePaymentMethod(
      PaymentMethodConfiguration.fromJson({
        ...configured.toJson(),
        'enabled': false,
      }),
      s.auth,
    );
    await tester.pump();
    expect(find.text(configured.name), findsNothing);
    expect(
      find.textContaining('No payment methods are currently available'),
      findsOneWidget,
    );
  });

  test('invoice and receipt formats fit one and fifteen item orders', () async {
    final s = await _setup();
    final user = s.auth.customers.first;
    final product = s.catalog.products.first;
    s.cart.add(
      product,
      size: product.sizes.first,
      colorName: product.colors.first.name,
    );
    final draft = s.cart.draft(
      address: user.addresses.first,
      delivery: DeliveryMethod.standard,
      payment: PaymentMethod.cod,
    );
    final original = s.orders.place(user, draft, paid: true, cart: s.cart);
    for (final count in [1, 15]) {
      final order = Order(
        id: original.id,
        userId: original.userId,
        customerName: 'សុខា',
        items: List.generate(count, (_) => original.items.first),
        subtotal: original.subtotal * count,
        discount: original.discount,
        deliveryFee: original.deliveryFee,
        total: original.subtotal * count + original.deliveryFee,
        status: original.status,
        paymentStatus: original.paymentStatus,
        paymentMethod: original.paymentMethod,
        deliveryMethod: original.deliveryMethod,
        address: original.address,
        createdAt: original.createdAt,
        timeline: original.timeline,
        invoiceNo: original.invoiceNo,
        paidAt: original.paidAt,
      );
      final invoice = await InvoiceService.build(
        order,
        customer: user,
        skuOf: (_) => product.sku,
        storeName: 'Test shop',
        storeEmail: 'shop@example.test',
      );
      expect(invoice, isNotNull);
      expect(invoice!.pageFormat.width, PdfPageFormat.a4.width);
      expect(
        RegExp(r'/Type\s*/Page\b')
            .allMatches(latin1.decode(invoice.bytes))
            .length,
        1,
        reason: 'invoice count=$count',
      );

      for (final paperSize in ReceiptPaperSize.values) {
        final doc = await InvoiceService.build(
          order,
          customer: user,
          skuOf: (_) => product.sku,
          shortReceipt: true,
          receiptPaperSize: paperSize,
          storeName: 'Test shop',
          storeEmail: 'shop@example.test',
        );
        expect(doc, isNotNull);
        final pdf = latin1.decode(doc!.bytes);
        final pages = RegExp(r'/Type\s*/Page\b').allMatches(pdf).length;
        expect(
          doc.pageFormat.width,
          paperSize == ReceiptPaperSize.a4
              ? PdfPageFormat.a4.width
              : 80 * PdfPageFormat.mm,
        );
        expect(
          pages,
          paperSize == ReceiptPaperSize.a4 && count == 15 ? greaterThan(1) : 1,
          reason: 'count=$count, paper=$paperSize',
        );
        expect(pdf.startsWith('%PDF-'), isTrue);
        expect(doc.fileName, startsWith('Receipt-'));
      }
    }
  });

  testWidgets('receipt screen prepares the saved order preview', (
    tester,
  ) async {
    final s = await _setup();
    final settings = SettingsStore(await SharedPreferences.getInstance());
    final user = s.auth.customers.first;
    final product = s.catalog.products.first;
    s.cart.add(
      product,
      size: product.sizes.first,
      colorName: product.colors.first.name,
    );
    final draft = s.cart.draft(
      address: user.addresses.first,
      delivery: DeliveryMethod.standard,
      payment: PaymentMethod.cod,
    );
    final order = s.orders.place(user, draft, paid: true, cart: s.cart);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: settings),
          ChangeNotifierProvider.value(value: s.auth),
          ChangeNotifierProvider.value(value: s.catalog),
          ChangeNotifierProvider.value(value: s.cart),
          ChangeNotifierProvider.value(value: s.orders),
        ],
        child: MaterialApp(home: InvoiceScreen(orderId: order.id)),
      ),
    );
    await tester.runAsync(() async {
      await Future<void>.delayed(const Duration(seconds: 5));
    });
    await tester.pump();

    expect(find.text('Could not prepare document'), findsNothing);
    expect(find.text('ITEMS BOUGHT'), findsOneWidget);
    expect(find.text('Share PDF'), findsOneWidget);
  });

  test('all saved mock orders prepare receipt and invoice documents', () async {
    final s = await _setup();
    final orders = s.orders.all.where(
      (order) => InvoiceService.kindFor(order) != null,
    );

    for (final order in orders) {
      for (final isReceipt in [true, false]) {
        final document = await InvoiceService.build(
          order,
          customer: null,
          skuOf: (id) => s.catalog.byId(id)?.sku ?? '-',
          shortReceipt: isReceipt,
          storeName: 'Test shop',
        );
        expect(
          document,
          isNotNull,
          reason: 'order=${order.id}, receipt=$isReceipt',
        );
        expect(
          String.fromCharCodes(document!.bytes.take(5)),
          '%PDF-',
          reason: 'order=${order.id}, receipt=$isReceipt',
        );
      }
    }
  });

  test('catalog has 30+ products with images', () async {
    final s = await _setup();
    expect(s.catalog.allProducts.length, greaterThanOrEqualTo(30));
    expect(
      s.catalog.allProducts.every((p) => p.image.startsWith('https://')),
      isTrue,
    );
  });

  test('cart totals, coupon and delivery fee', () async {
    final s = await _setup();
    final p = s.catalog.allProducts.first;
    expect(
      s.cart.add(
        p,
        size: p.sizes.first,
        colorName: p.colors.first.name,
        qty: 2,
      ),
      isNull,
    );
    expect(s.cart.subtotal, closeTo(p.price * 2, 0.001));
    final bad = s.cart.applyCoupon('NOPE');
    expect(bad, isNotNull);
    final expired = s.cart.applyCoupon('OLD15');
    expect(expired, isNotNull);
    expect(
      s.cart.total(DeliveryMethod.pickup),
      closeTo(s.cart.subtotal, 0.001),
    );
  });

  test(
    'payment lifecycle: pending order gets invoice only when paid',
    () async {
      final s = await _setup();
      final user = s.auth.customers.first;
      final p = s.catalog.allProducts.first;
      s.cart.add(p, size: p.sizes.first, colorName: p.colors.first.name);
      final draft = s.cart.draft(
        address: user.addresses.first,
        delivery: DeliveryMethod.standard,
        payment: PaymentMethod.aba,
      );
      final o = s.orders.place(user, draft, paid: false, cart: s.cart);
      expect(o.paymentStatus, PaymentStatus.pending);
      expect(o.invoiceNo, isNull);
      expect(o.paidAt, isNull);
      expect(InvoiceService.kindFor(o), InvoiceKind.pending);

      s.orders.updatePayment(
        o.id,
        PaymentStatus.processing,
        ref: 'T-1',
        simulated: false,
      );
      expect(s.orders.byId(o.id)!.paymentStatus, PaymentStatus.processing);
      expect(s.orders.byId(o.id)!.invoiceNo, isNull);

      s.orders.updatePayment(o.id, PaymentStatus.failed);
      var cur = s.orders.byId(o.id)!;
      expect(cur.invoiceNo, isNull);
      expect(
        InvoiceService.kindFor(cur),
        isNull,
        reason: 'no receipt for failed payments',
      );

      s.orders.updatePayment(o.id, PaymentStatus.pending);
      s.orders.updatePayment(
        o.id,
        PaymentStatus.paid,
        ref: 'T-1',
        simulated: false,
      );
      cur = s.orders.byId(o.id)!;
      expect(cur.paymentStatus, PaymentStatus.paid);
      expect(cur.status, OrderStatus.confirmed);
      expect(cur.invoiceNo, matches(RegExp(r'^INV-\d{4}-\d{6}$')));
      expect(cur.paymentRef, 'T-1');
      expect(cur.paidAt, isNotNull);
      expect(cur.simulated, isFalse);
      expect(InvoiceService.kindFor(cur), InvoiceKind.paid);

      final inv = cur.invoiceNo;
      s.orders.updatePayment(o.id, PaymentStatus.refunded);
      expect(
        s.orders.byId(o.id)!.invoiceNo,
        inv,
        reason: 'invoice number is stable',
      );
    },
  );

  test(
    'cancelling an unpaid order cancels its payment and restores stock',
    () async {
      final s = await _setup();
      final user = s.auth.customers.first;
      final p = s.catalog.allProducts.first;
      final before = s.catalog.byId(p.id)!.stock;
      s.cart.add(p, size: p.sizes.first, colorName: p.colors.first.name);
      final o = s.orders.place(
        user,
        s.cart.draft(
          address: user.addresses.first,
          delivery: DeliveryMethod.standard,
          payment: PaymentMethod.aba,
        ),
        paid: false,
        cart: s.cart,
      );
      expect(s.catalog.byId(p.id)!.stock, before - 1);
      s.orders.updateStatus(o.id, OrderStatus.cancelled);
      expect(s.orders.byId(o.id)!.paymentStatus, PaymentStatus.cancelled);
      expect(s.catalog.byId(p.id)!.stock, before);
    },
  );

  test(
    'PDF invoice is generated for paid + pending orders, not failed',
    () async {
      final s = await _setup();
      final user = s.auth.customers.first;
      // several items to exercise the multi-row table
      for (final p in s.catalog.allProducts.take(25)) {
        s.cart.add(p, size: p.sizes.first, colorName: p.colors.first.name);
      }
      final o = s.orders.place(
        user,
        s.cart.draft(
          address: user.addresses.first,
          delivery: DeliveryMethod.express,
          payment: PaymentMethod.card,
        ),
        paid: true,
        cart: s.cart,
      );
      String sku(String id) => s.catalog.byId(id)?.sku ?? '-';
      final paid = await InvoiceService.build(
        s.orders.byId(o.id)!,
        customer: user,
        skuOf: sku,
      );
      expect(paid, isNotNull);
      expect(String.fromCharCodes(paid!.bytes.take(5)), '%PDF-');
      expect(paid.bytes.length, greaterThan(3000));
      expect(paid.fileName, endsWith('.pdf'));
      expect(paid.kind, InvoiceKind.paid);

      final cod = s.orders.all.firstWhere(
        (x) =>
            x.paymentMethod == PaymentMethod.cod &&
            x.paymentStatus == PaymentStatus.pending,
      );
      final pend = await InvoiceService.build(cod, customer: user, skuOf: sku);
      expect(pend!.kind, InvoiceKind.pending);
      expect(pend.fileName, startsWith('Payment-pending-'));

      s.orders.updatePayment(o.id, PaymentStatus.failed);
      // a paid-then-failed order keeps no receipt
      expect(
        await InvoiceService.build(
          s.orders.byId(o.id)!,
          customer: user,
          skuOf: sku,
        ),
        isNull,
      );
    },
    timeout: const Timeout(Duration(seconds: 90)),
  );

  test(
    'Google login creates a customer, then signs the same one in again',
    () async {
      final s = await _setup();
      const g = GoogleAuthResult(
        GoogleAuthOutcome.success,
        id: '123',
        name: 'Sok Dara',
        email: 'new.person@gmail.com',
        photoUrl: 'https://example.com/a.png',
      );
      var created = false;
      expect(s.auth.loginWithGoogle(g, onDone: (c) => created = c), isNull);
      expect(created, isTrue);
      expect(s.auth.current!.email, 'new.person@gmail.com');
      expect(s.auth.current!.provider, 'google');
      expect(s.auth.current!.photoUrl, 'https://example.com/a.png');
      final id = s.auth.current!.id;
      s.auth.logout();
      expect(s.auth.isLoggedIn, isFalse);
      expect(s.auth.loginWithGoogle(g, onDone: (c) => created = c), isNull);
      expect(created, isFalse);
      expect(s.auth.current!.id, id);
      // password login must not work for a Google-only account
      s.auth.logout();
      expect(s.auth.login('new.person@gmail.com', ''), isNotNull);
      // admins cannot be signed in through Google
      s.auth.logout();
      expect(
        s.auth.loginWithGoogle(
          const GoogleAuthResult(
            GoogleAuthOutcome.success,
            email: 'admin@demo.com',
          ),
        ),
        isNotNull,
      );
    },
  );
}
