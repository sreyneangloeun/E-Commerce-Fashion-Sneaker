import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/order.dart';
import '../models/product.dart';
import '../models/user.dart';
import 'catalog_store.dart';
import 'settings_store.dart';

class CheckoutDraft {
  final PaymentMethodConfiguration? paymentConfiguration;
  final List<OrderItem> items;
  final Address address;
  final DeliveryMethod delivery;
  final PaymentMethod payment;
  final String? couponCode;
  final double subtotal;
  final double discount;
  final double deliveryFee;
  final double total;
  const CheckoutDraft({
    this.paymentConfiguration,
    required this.items,
    required this.address,
    required this.delivery,
    required this.payment,
    required this.couponCode,
    required this.subtotal,
    required this.discount,
    required this.deliveryFee,
    required this.total,
  });
}

class CartStore extends ChangeNotifier {
  CartStore(this._catalog, this._settings, this._prefs) {
    _wishlist.addAll(_prefs.getStringList('wishlist') ?? []);
    _catalog.addListener(_onCatalogChanged);
  }

  final CatalogStore _catalog;
  final SettingsStore _settings;
  final SharedPreferences _prefs;
  final List<CartItem> _items = [];
  final Set<String> _wishlist = {};
  Coupon? _coupon;

  void _onCatalogChanged() {
    // Keep the cart consistent with admin changes (deleted/inactive/low stock).
    var changed = false;
    _items.removeWhere((i) {
      final p = _catalog.byId(i.productId);
      final bad = p == null || !p.active || p.stock <= 0;
      changed |= bad;
      return bad;
    });
    for (var k = 0; k < _items.length; k++) {
      final p = _catalog.byId(_items[k].productId)!;
      if (_items[k].qty > p.stock) {
        _items[k] = _items[k].copyWith(qty: p.stock);
        changed = true;
      }
    }
    if (_coupon != null) {
      final fresh = _catalog.couponByCode(_coupon!.code);
      if (_catalog.validateCoupon(fresh, subtotal) != null) {
        _coupon = null;
        changed = true;
      } else {
        _coupon = fresh;
      }
    }
    if (changed) notifyListeners();
  }

  @override
  void dispose() {
    _catalog.removeListener(_onCatalogChanged);
    super.dispose();
  }

  // ---- cart
  List<CartItem> get items => List.unmodifiable(_items);
  int get count => _items.fold(0, (a, b) => a + b.qty);
  bool get isEmpty => _items.isEmpty;
  Coupon? get coupon => _coupon;

  Product? productOf(CartItem i) => _catalog.byId(i.productId);

  /// Returns an error message or null.
  String? add(
    Product p, {
    required String size,
    required String colorName,
    int qty = 1,
  }) {
    if (!p.inStock) return 'This item is out of stock.';
    final key = '${p.id}|$size|$colorName';
    final idx = _items.indexWhere((i) => i.key == key);
    final inCartForProduct = _items
        .where((i) => i.productId == p.id)
        .fold(0, (a, b) => a + b.qty);
    if (inCartForProduct + qty > p.stock) {
      return 'Only ${p.stock} left in stock.';
    }
    if (idx >= 0) {
      _items[idx] = _items[idx].copyWith(qty: _items[idx].qty + qty);
    } else {
      _items.add(
        CartItem(productId: p.id, size: size, colorName: colorName, qty: qty),
      );
    }
    _revalidateCoupon();
    notifyListeners();
    return null;
  }

  String? setQty(CartItem item, int qty) {
    final i = _items.indexWhere((x) => x.key == item.key);
    if (i < 0) return null;
    if (qty <= 0) {
      _items.removeAt(i);
    } else {
      final p = _catalog.byId(item.productId);
      final others = _items
          .where((x) => x.productId == item.productId && x.key != item.key)
          .fold(0, (a, b) => a + b.qty);
      if (p != null && qty + others > p.stock) {
        return 'Only ${p.stock} left in stock.';
      }
      _items[i] = item.copyWith(qty: qty);
    }
    _revalidateCoupon();
    notifyListeners();
    return null;
  }

  void remove(CartItem item) {
    _items.removeWhere((x) => x.key == item.key);
    _revalidateCoupon();
    notifyListeners();
  }

  void clear() {
    _items.clear();
    _coupon = null;
    notifyListeners();
  }

  // ---- totals
  double get subtotal => _items.fold(0.0, (a, i) {
    final p = _catalog.byId(i.productId);
    return a + (p?.price ?? 0) * i.qty;
  });

  double get savings => _items.fold(0.0, (a, i) {
    final p = _catalog.byId(i.productId);
    if (p == null || !p.onSale) return a;
    return a + (p.originalPrice! - p.price) * i.qty;
  });

  double get discount => _catalog.discountFor(_coupon, subtotal);

  double deliveryFee(DeliveryMethod m) {
    if (_items.isEmpty || m == DeliveryMethod.pickup) return 0;
    if (_coupon?.type == CouponType.freeShipping) return 0;
    if (m == DeliveryMethod.standard &&
        subtotal - discount >= _settings.freeShippingOver) {
      return 0;
    }
    return m.baseFee;
  }

  double total(DeliveryMethod m) {
    final t = subtotal - discount + deliveryFee(m);
    return t < 0 ? 0 : t;
  }

  // ---- coupon
  String? applyCoupon(String code) {
    final c = _catalog.couponByCode(code);
    final err = _catalog.validateCoupon(c, subtotal);
    if (err != null) return err;
    _coupon = c;
    notifyListeners();
    return null;
  }

  void removeCoupon() {
    _coupon = null;
    notifyListeners();
  }

  void _revalidateCoupon() {
    if (_coupon != null && _catalog.validateCoupon(_coupon, subtotal) != null) {
      _coupon = null;
    }
  }

  // ---- wishlist
  Set<String> get wishlistIds => Set.unmodifiable(_wishlist);
  bool isWished(String id) => _wishlist.contains(id);
  List<Product> get wishlist => _wishlist
      .map(_catalog.byId)
      .whereType<Product>()
      .where((p) => p.active)
      .toList();

  bool toggleWish(String id) {
    final added = _wishlist.add(id);
    if (!added) _wishlist.remove(id);
    _prefs.setStringList('wishlist', _wishlist.toList());
    notifyListeners();
    return added;
  }

  // ---- checkout
  CheckoutDraft draft({
    required Address address,
    required DeliveryMethod delivery,
    required PaymentMethod payment,
    PaymentMethodConfiguration? paymentConfiguration,
  }) {
    final lines = <OrderItem>[
      for (final i in _items)
        if (_catalog.byId(i.productId) case final p?)
          OrderItem(
            productId: p.id,
            name: p.name,
            image: p.image,
            size: i.size,
            colorName: i.colorName,
            price: p.price,
            qty: i.qty,
          ),
    ];
    return CheckoutDraft(
      paymentConfiguration: paymentConfiguration,
      items: lines,
      address: address,
      delivery: delivery,
      payment: payment,
      couponCode: _coupon?.code,
      subtotal: subtotal,
      discount: discount,
      deliveryFee: deliveryFee(delivery),
      total: total(delivery),
    );
  }
}
