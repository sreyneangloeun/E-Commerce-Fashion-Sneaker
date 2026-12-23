import 'package:flutter/material.dart';

import '../data/mock_data.dart';
import '../models/order.dart';
import '../models/user.dart';
import 'auth_store.dart';
import 'cart_store.dart';
import 'catalog_store.dart';

class DayRevenue {
  final DateTime day;
  final double revenue;
  final int orders;
  const DayRevenue(this.day, this.revenue, this.orders);
}

class OrderStore extends ChangeNotifier {
  OrderStore(this._catalog, this._auth) {
    _orders.addAll(MockData.orders(_catalog.allProducts, _auth.users));
    _notes.addAll(MockData.notifications('u-demo'));
    _notes.addAll(
      MockData.notifications('u-admin').map(
        (n) => AppNotification(
          id: 'a-${n.id}',
          userId: 'u-admin',
          title: n.title,
          body: n.body,
          time: n.time,
          icon: n.icon,
        ),
      ),
    );
  }

  final CatalogStore _catalog;
  final AuthStore _auth;
  final List<Order> _orders = [];
  final List<AppNotification> _notes = [];
  int _seq = 10300;
  int _invSeq = 20000;
  int _noteSeq = 0;

  List<Order> get all => List.unmodifiable(_orders);
  List<Order> forUser(String userId) =>
      _orders.where((o) => o.userId == userId).toList();
  Order? byId(String id) {
    for (final o in _orders) {
      if (o.id == id) return o;
    }
    return null;
  }

  // ---- notifications
  List<AppNotification> notificationsFor(String userId) =>
      _notes.where((n) => n.userId == userId).toList()
        ..sort((a, b) => b.time.compareTo(a.time));
  int unreadFor(String userId) =>
      _notes.where((n) => n.userId == userId && !n.read).length;

  void _notify(String userId, String title, String body, IconData icon) {
    _notes.add(
      AppNotification(
        id: 'n${++_noteSeq}-${DateTime.now().microsecondsSinceEpoch}',
        userId: userId,
        title: title,
        body: body,
        time: DateTime.now(),
        icon: icon,
      ),
    );
  }

  void markRead(String id) {
    final i = _notes.indexWhere((n) => n.id == id);
    if (i >= 0 && !_notes[i].read) {
      _notes[i] = _notes[i].copyWith(read: true);
      notifyListeners();
    }
  }

  void markAllRead(String userId) {
    for (var i = 0; i < _notes.length; i++) {
      if (_notes[i].userId == userId) {
        _notes[i] = _notes[i].copyWith(read: true);
      }
    }
    notifyListeners();
  }

  void clearNotifications(String userId) {
    _notes.removeWhere((n) => n.userId == userId);
    notifyListeners();
  }

  // ---- placing orders
  /// Creates the order from a paid/pending checkout draft, reduces stock and
  /// bumps coupon usage. Online methods arrive here already paid.
  Order place(
    AppUser user,
    CheckoutDraft d, {
    required bool paid,
    required CartStore cart,
    String? paymentRef,
    bool simulated = true,
  }) {
    final now = DateTime.now();
    final order = Order(
      id: 'ORD-${++_seq}',
      userId: user.id,
      customerName: user.name,
      items: d.items,
      subtotal: d.subtotal,
      discount: d.discount,
      deliveryFee: d.deliveryFee,
      total: d.total,
      status: paid ? OrderStatus.confirmed : OrderStatus.placed,
      paymentStatus: paid ? PaymentStatus.paid : PaymentStatus.pending,
      paymentMethod: d.payment,
      deliveryMethod: d.delivery,
      address: d.address,
      couponCode: d.couponCode,
      createdAt: now,
      timeline: {
        OrderStatus.placed: now,
        if (paid) OrderStatus.confirmed: now.add(const Duration(minutes: 1)),
      },
      paymentRef: paid ? (paymentRef ?? _newRef(simulated)) : null,
      paidAt: paid ? now : null,
      invoiceNo: paid ? _nextInvoiceNo(now) : null,
      simulated: simulated,
    );
    _orders.insert(0, order);
    for (final i in d.items) {
      _catalog.adjustStock(i.productId, -i.qty, sold: true);
    }
    if (d.couponCode != null) _catalog.useCoupon(d.couponCode!);
    cart.clear();
    _notify(
      user.id,
      'Order ${order.id} placed',
      'Thanks! We received your order of ${order.itemCount} item(s).',
      Icons.receipt_long_outlined,
    );
    _notify(
      'u-admin',
      'New order ${order.id}',
      '${user.name} placed an order · ${order.paymentStatus.label}.',
      Icons.shopping_bag_outlined,
    );
    notifyListeners();
    return order;
  }

  String _nextInvoiceNo(DateTime t) =>
      'INV-${t.year}-${(++_invSeq).toString().padLeft(6, '0')}';
  String _newRef(bool simulated) =>
      '${simulated ? 'SIM' : 'TXN'}-${DateTime.now().millisecondsSinceEpoch.toRadixString(36).toUpperCase()}';

  // ---- status management (customer + admin)
  static const flow = [
    OrderStatus.placed,
    OrderStatus.confirmed,
    OrderStatus.packed,
    OrderStatus.shipped,
    OrderStatus.outForDelivery,
    OrderStatus.delivered,
  ];

  bool canCancel(Order o) =>
      o.status == OrderStatus.placed || o.status == OrderStatus.confirmed;

  void updateStatus(String orderId, OrderStatus next) {
    final i = _orders.indexWhere((o) => o.id == orderId);
    if (i < 0) return;
    final o = _orders[i];
    if (o.status == next) return;
    final wasCancelled = o.status == OrderStatus.cancelled;
    final tl = {...o.timeline};
    // moving backwards trims later steps
    final nextIdx = flow.indexOf(next);
    if (nextIdx >= 0) {
      tl.removeWhere(
        (k, _) => flow.indexOf(k) > nextIdx || k == OrderStatus.cancelled,
      );
    }
    tl[next] = DateTime.now();
    var pay = o.paymentStatus;
    if (next == OrderStatus.cancelled) {
      if (pay == PaymentStatus.paid) pay = PaymentStatus.refunded;
      if (pay == PaymentStatus.pending || pay == PaymentStatus.processing) {
        pay = PaymentStatus.cancelled;
      }
      if (!wasCancelled) {
        for (final it in o.items) {
          _catalog.adjustStock(it.productId, it.qty, sold: true);
        }
      }
    } else {
      if (wasCancelled) {
        for (final it in o.items) {
          _catalog.adjustStock(it.productId, -it.qty, sold: true);
        }
        if (pay == PaymentStatus.refunded) pay = PaymentStatus.paid;
        if (pay == PaymentStatus.cancelled || pay == PaymentStatus.failed) {
          pay = PaymentStatus.pending;
        }
      }
      if (next == OrderStatus.delivered &&
          o.paymentMethod == PaymentMethod.cod &&
          pay == PaymentStatus.pending) {
        pay = PaymentStatus.paid;
      }
    }
    final nowPaid =
        pay == PaymentStatus.paid && o.paymentStatus != PaymentStatus.paid;
    final stamp = DateTime.now();
    _orders[i] = o.copyWith(
      status: next,
      paymentStatus: pay,
      timeline: tl,
      paidAt: nowPaid ? (o.paidAt ?? stamp) : null,
      invoiceNo: nowPaid ? (o.invoiceNo ?? _nextInvoiceNo(stamp)) : null,
      paymentRef: nowPaid ? (o.paymentRef ?? _newRef(o.simulated)) : null,
    );
    _notify(
      o.userId,
      'Order ${o.id} · ${next.label}',
      'Your order status is now "${next.label}".',
      Icons.local_shipping_outlined,
    );
    notifyListeners();
  }

  /// Updates the payment state. When the payment becomes [PaymentStatus.paid]
  /// the order is confirmed and an invoice number + payment time are assigned
  /// (once). Failed/cancelled never produce an invoice.
  void updatePayment(
    String orderId,
    PaymentStatus next, {
    String? ref,
    bool? simulated,
  }) {
    final i = _orders.indexWhere((o) => o.id == orderId);
    if (i < 0) return;
    final o = _orders[i];
    if (o.paymentStatus == next) return;
    var status = o.status;
    var tl = o.timeline;
    final now = DateTime.now();
    if (next == PaymentStatus.paid && o.status == OrderStatus.placed) {
      status = OrderStatus.confirmed;
      tl = {...tl, OrderStatus.confirmed: now};
    }
    final becomesPaid = next == PaymentStatus.paid;
    final sim = simulated ?? o.simulated;
    _orders[i] = o.copyWith(
      paymentStatus: next,
      status: status,
      timeline: tl,
      simulated: sim,
      paymentRef: becomesPaid ? (ref ?? o.paymentRef ?? _newRef(sim)) : ref,
      paidAt: becomesPaid ? (o.paidAt ?? now) : null,
      invoiceNo: becomesPaid ? (o.invoiceNo ?? _nextInvoiceNo(now)) : null,
    );
    _notify(
      o.userId,
      'Payment ${next.label.toLowerCase()}',
      'Payment for ${o.id} marked ${next.label.toLowerCase()}.',
      Icons.payments_outlined,
    );
    notifyListeners();
  }

  // ---- analytics
  bool _counts(Order o) =>
      o.status != OrderStatus.cancelled &&
      o.paymentStatus != PaymentStatus.refunded;

  double get revenue => _orders
      .where((o) => o.paymentStatus == PaymentStatus.paid)
      .fold(0.0, (a, o) => a + o.total);
  double get pendingRevenue => _orders
      .where(
        (o) =>
            o.paymentStatus == PaymentStatus.pending &&
            o.status != OrderStatus.cancelled,
      )
      .fold(0.0, (a, o) => a + o.total);
  double get refunded => _orders
      .where((o) => o.paymentStatus == PaymentStatus.refunded)
      .fold(0.0, (a, o) => a + o.total);
  int get activeOrders => _orders.where((o) => !o.status.isFinal).length;
  double get averageOrderValue {
    final c = _orders.where(_counts).toList();
    if (c.isEmpty) return 0;
    return c.fold(0.0, (a, o) => a + o.total) / c.length;
  }

  List<DayRevenue> lastDays(int days) {
    final today = DateTime.now();
    return [
      for (var i = days - 1; i >= 0; i--)
        () {
          final d = DateTime(
            today.year,
            today.month,
            today.day,
          ).subtract(Duration(days: i));
          final list = _orders.where(
            (o) =>
                _counts(o) &&
                o.createdAt.year == d.year &&
                o.createdAt.month == d.month &&
                o.createdAt.day == d.day,
          );
          return DayRevenue(
            d,
            list.fold(0.0, (a, o) => a + o.total),
            list.length,
          );
        }(),
    ];
  }

  Map<String, double> revenueByCategory() {
    final m = <String, double>{};
    for (final o in _orders.where(_counts)) {
      for (final it in o.items) {
        final p = _catalog.byId(it.productId);
        final name = p == null ? 'Other' : _catalog.categoryName(p.categoryId);
        m[name] = (m[name] ?? 0) + it.total;
      }
    }
    return m;
  }

  Map<String, int> topSellers() {
    final m = <String, int>{};
    for (final o in _orders.where(_counts)) {
      for (final it in o.items) {
        m[it.productId] = (m[it.productId] ?? 0) + it.qty;
      }
    }
    return m;
  }

  double spentBy(String userId) => _orders
      .where((o) => o.userId == userId && _counts(o))
      .fold(0.0, (a, o) => a + o.total);
  int ordersBy(String userId) =>
      _orders.where((o) => o.userId == userId).length;
}
