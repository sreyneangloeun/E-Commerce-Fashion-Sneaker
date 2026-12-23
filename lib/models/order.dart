import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import 'user.dart';

enum OrderStatus {
  placed,
  confirmed,
  packed,
  shipped,
  outForDelivery,
  delivered,
  cancelled,
}

extension OrderStatusX on OrderStatus {
  String get label => switch (this) {
    OrderStatus.placed => 'Placed',
    OrderStatus.confirmed => 'Confirmed',
    OrderStatus.packed => 'Packed',
    OrderStatus.shipped => 'Shipped',
    OrderStatus.outForDelivery => 'Out for delivery',
    OrderStatus.delivered => 'Delivered',
    OrderStatus.cancelled => 'Cancelled',
  };
  Color get color => switch (this) {
    OrderStatus.placed => AppColors.neutral,
    OrderStatus.confirmed => AppColors.info,
    OrderStatus.packed => AppColors.purple,
    OrderStatus.shipped => AppColors.warningText,
    OrderStatus.outForDelivery => AppColors.info,
    OrderStatus.delivered => AppColors.success,
    OrderStatus.cancelled => AppColors.danger,
  };
  bool get isFinal =>
      this == OrderStatus.delivered || this == OrderStatus.cancelled;
}

enum PaymentStatus { pending, processing, paid, failed, cancelled, refunded }

extension PaymentStatusX on PaymentStatus {
  String get label => switch (this) {
    PaymentStatus.pending => 'Pending',
    PaymentStatus.processing => 'Processing',
    PaymentStatus.paid => 'Paid',
    PaymentStatus.failed => 'Failed',
    PaymentStatus.cancelled => 'Cancelled',
    PaymentStatus.refunded => 'Refunded',
  };
  Color get color => switch (this) {
    PaymentStatus.pending => AppColors.warningText,
    PaymentStatus.processing => AppColors.purple,
    PaymentStatus.paid => AppColors.success,
    PaymentStatus.failed => AppColors.danger,
    PaymentStatus.cancelled => AppColors.neutral,
    PaymentStatus.refunded => AppColors.info,
  };
}

enum PaymentMethod { aba, acleda, wing, card, qr, cod }

extension PaymentMethodX on PaymentMethod {
  String get label => switch (this) {
    PaymentMethod.aba => 'ABA Bank',
    PaymentMethod.acleda => 'ACLEDA Bank',
    PaymentMethod.wing => 'Wing Bank',
    PaymentMethod.card => 'Credit / Debit card',
    PaymentMethod.qr => 'QR payment',
    PaymentMethod.cod => 'Cash on delivery',
  };
  IconData get icon => switch (this) {
    PaymentMethod.aba => Icons.account_balance_rounded,
    PaymentMethod.acleda => Icons.account_balance_outlined,
    PaymentMethod.wing => Icons.account_balance_wallet_outlined,
    PaymentMethod.card => Icons.credit_card_rounded,
    PaymentMethod.qr => Icons.qr_code_2_rounded,
    PaymentMethod.cod => Icons.payments_outlined,
  };
  bool get isOnline => this != PaymentMethod.cod;
  String get checkoutDescription => switch (this) {
    PaymentMethod.aba => 'Pay with ABA Mobile (KHQR)',
    PaymentMethod.acleda => 'ACLEDA Mobile / transfer',
    PaymentMethod.wing => 'Pay with your Wing account',
    PaymentMethod.card => 'Visa, Mastercard, UnionPay',
    PaymentMethod.qr => 'Scan a QR code to pay',
    PaymentMethod.cod => 'Pay when your order arrives',
  };
}

/// Checkout display configuration for an existing payment integration.
class PaymentMethodConfiguration {
  final String id;
  final String name;
  final PaymentMethod method;
  final String provider;
  final String accountInformation;
  final String displayInformation;
  final bool enabled;
  const PaymentMethodConfiguration({
    required this.id,
    required this.name,
    required this.method,
    required this.provider,
    this.accountInformation = '',
    this.displayInformation = '',
    this.enabled = true,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'method': method.name,
    'provider': provider,
    'accountInformation': accountInformation,
    'displayInformation': displayInformation,
    'enabled': enabled,
  };
  factory PaymentMethodConfiguration.fromJson(Map<String, dynamic> json) =>
      PaymentMethodConfiguration(
        id: json['id'] as String,
        name: json['name'] as String,
        method: PaymentMethod.values.byName(json['method'] as String),
        provider: json['provider'] as String,
        accountInformation: json['accountInformation'] as String? ?? '',
        displayInformation: json['displayInformation'] as String? ?? '',
        enabled: json['enabled'] as bool? ?? true,
      );
}

enum DeliveryMethod { standard, express, pickup }

extension DeliveryMethodX on DeliveryMethod {
  String get label => switch (this) {
    DeliveryMethod.standard => 'Standard delivery',
    DeliveryMethod.express => 'Express delivery',
    DeliveryMethod.pickup => 'Store pickup',
  };
  String get eta => switch (this) {
    DeliveryMethod.standard => '3 – 5 business days',
    DeliveryMethod.express => 'Next business day',
    DeliveryMethod.pickup => 'Ready in 2 hours',
  };
  double get baseFee => switch (this) {
    DeliveryMethod.standard => 5.99,
    DeliveryMethod.express => 14.99,
    DeliveryMethod.pickup => 0,
  };
}

class CartItem {
  final String productId;
  final String size;
  final String colorName;
  final int qty;
  const CartItem({
    required this.productId,
    required this.size,
    required this.colorName,
    required this.qty,
  });
  String get key => '$productId|$size|$colorName';
  CartItem copyWith({int? qty}) => CartItem(
    productId: productId,
    size: size,
    colorName: colorName,
    qty: qty ?? this.qty,
  );
}

class OrderItem {
  final String productId;
  final String name;
  final String image;
  final String size;
  final String colorName;
  final double price;
  final int qty;
  const OrderItem({
    required this.productId,
    required this.name,
    required this.image,
    required this.size,
    required this.colorName,
    required this.price,
    required this.qty,
  });
  double get total => price * qty;
}

class Order {
  final String id;
  final String userId;
  final String customerName;
  final List<OrderItem> items;
  final double subtotal;
  final double discount;
  final double deliveryFee;
  final double total;
  final OrderStatus status;
  final PaymentStatus paymentStatus;
  final PaymentMethod paymentMethod;
  final DeliveryMethod deliveryMethod;
  final Address address;
  final String? couponCode;
  final DateTime createdAt;
  final Map<OrderStatus, DateTime> timeline;

  /// Gateway / simulator transaction reference.
  final String? paymentRef;
  final DateTime? paidAt;

  /// Assigned only once payment is confirmed.
  final String? invoiceNo;

  /// true when the payment result came from the local demo simulator.
  final bool simulated;

  const Order({
    required this.id,
    required this.userId,
    required this.customerName,
    required this.items,
    required this.subtotal,
    required this.discount,
    required this.deliveryFee,
    required this.total,
    required this.status,
    required this.paymentStatus,
    required this.paymentMethod,
    required this.deliveryMethod,
    required this.address,
    this.couponCode,
    required this.createdAt,
    required this.timeline,
    this.paymentRef,
    this.paidAt,
    this.invoiceNo,
    this.simulated = true,
  });

  int get itemCount => items.fold(0, (a, b) => a + b.qty);

  Order copyWith({
    OrderStatus? status,
    PaymentStatus? paymentStatus,
    Map<OrderStatus, DateTime>? timeline,
    String? paymentRef,
    DateTime? paidAt,
    String? invoiceNo,
    bool? simulated,
  }) => Order(
    id: id,
    userId: userId,
    customerName: customerName,
    items: items,
    subtotal: subtotal,
    discount: discount,
    deliveryFee: deliveryFee,
    total: total,
    status: status ?? this.status,
    paymentStatus: paymentStatus ?? this.paymentStatus,
    paymentMethod: paymentMethod,
    deliveryMethod: deliveryMethod,
    address: address,
    couponCode: couponCode,
    createdAt: createdAt,
    timeline: timeline ?? this.timeline,
    paymentRef: paymentRef ?? this.paymentRef,
    paidAt: paidAt ?? this.paidAt,
    invoiceNo: invoiceNo ?? this.invoiceNo,
    simulated: simulated ?? this.simulated,
  );
}

enum CouponType { percent, fixed, freeShipping }

class Coupon {
  final String code;
  final CouponType type;
  final double value;
  final double minSubtotal;
  final bool active;
  final DateTime expiry;
  final int used;
  final String description;
  const Coupon({
    required this.code,
    required this.type,
    required this.value,
    this.minSubtotal = 0,
    this.active = true,
    required this.expiry,
    this.used = 0,
    this.description = '',
  });
  bool get expired => expiry.isBefore(DateTime.now());
  String get valueLabel => switch (type) {
    CouponType.percent => '${value.toStringAsFixed(0)}% off',
    CouponType.fixed => '\$${value.toStringAsFixed(0)} off',
    CouponType.freeShipping => 'Free shipping',
  };
  Coupon copyWith({
    CouponType? type,
    double? value,
    double? minSubtotal,
    bool? active,
    DateTime? expiry,
    int? used,
    String? description,
  }) => Coupon(
    code: code,
    type: type ?? this.type,
    value: value ?? this.value,
    minSubtotal: minSubtotal ?? this.minSubtotal,
    active: active ?? this.active,
    expiry: expiry ?? this.expiry,
    used: used ?? this.used,
    description: description ?? this.description,
  );
}

class AppNotification {
  final String id;
  final String userId;
  final String title;
  final String body;
  final DateTime time;
  final bool read;
  final IconData icon;
  const AppNotification({
    required this.id,
    required this.userId,
    required this.title,
    required this.body,
    required this.time,
    this.read = false,
    this.icon = Icons.notifications_none_rounded,
  });
  AppNotification copyWith({bool? read}) => AppNotification(
    id: id,
    userId: userId,
    title: title,
    body: body,
    time: time,
    read: read ?? this.read,
    icon: icon,
  );
}
