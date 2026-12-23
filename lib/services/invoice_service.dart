import 'dart:io';
import 'dart:typed_data';

import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../core/branding.dart';
import '../core/config.dart';
import '../models/order.dart';
import '../models/user.dart';

enum InvoiceKind { paid, pending, refunded }

class InvoiceDoc {
  final Uint8List bytes;
  final String fileName;
  final InvoiceKind kind;

  const InvoiceDoc(this.bytes, this.fileName, this.kind);
}

class InvoiceService {
  static InvoiceKind? kindFor(Order o) => switch (o.paymentStatus) {
    PaymentStatus.paid => InvoiceKind.paid,
    PaymentStatus.pending || PaymentStatus.processing => InvoiceKind.pending,
    PaymentStatus.refunded => o.invoiceNo != null ? InvoiceKind.refunded : null,
    _ => null,
  };

  static final _money = NumberFormat.currency(
    locale: 'en_US',
    symbol: '\$',
    decimalDigits: 2,
  );

  static String _m(num value) => _money.format(value);

  static final _dateFormat = DateFormat('MMM d, yyyy • h:mm a', 'en_US');

  static const _ink = PdfColor.fromInt(0xFF172033);
  static const _primary = PdfColor.fromInt(0xFFB91C1C);
  static const _gray = PdfColor.fromInt(0xFF64748B);
  static const _light = PdfColor.fromInt(0xFFF8FAFC);
  static const _line = PdfColor.fromInt(0xFFE2E8F0);
  static const _green = PdfColor.fromInt(0xFF15803D);
  static const _greenLight = PdfColor.fromInt(0xFFDCFCE7);
  static const _amber = PdfColor.fromInt(0xFFB45309);
  static const _amberLight = PdfColor.fromInt(0xFFFFF7ED);
  static const _blue = PdfColor.fromInt(0xFF1D4ED8);
  static const _blueLight = PdfColor.fromInt(0xFFDBEAFE);

  static Future<pw.MemoryImage?> _logo() async {
    try {
      final data = await rootBundle.load(Brand.logo);
      return pw.MemoryImage(
        data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
      );
    } catch (_) {
      return null;
    }
  }

  static Future<pw.ThemeData> _theme() async {
    try {
      final regular = await PdfGoogleFonts.notoSansRegular();
      final bold = await PdfGoogleFonts.notoSansBold();
      final khmer = await PdfGoogleFonts.notoSansKhmerRegular();

      return pw.ThemeData.withFont(
        base: regular,
        bold: bold,
        fontFallback: [khmer],
      );
    } catch (_) {
      return pw.ThemeData.withFont(
        base: pw.Font.helvetica(),
        bold: pw.Font.helveticaBold(),
      );
    }
  }

  static PdfColor _statusColor(InvoiceKind kind) => switch (kind) {
    InvoiceKind.paid => _green,
    InvoiceKind.pending => _amber,
    InvoiceKind.refunded => _blue,
  };

  static PdfColor _statusBackground(InvoiceKind kind) => switch (kind) {
    InvoiceKind.paid => _greenLight,
    InvoiceKind.pending => _amberLight,
    InvoiceKind.refunded => _blueLight,
  };

  static String _statusText(InvoiceKind kind) => switch (kind) {
    InvoiceKind.paid => 'PAID',
    InvoiceKind.pending => 'PAYMENT PENDING',
    InvoiceKind.refunded => 'REFUNDED',
  };

  static String _title(InvoiceKind kind) => switch (kind) {
    InvoiceKind.paid => 'Invoice / Receipt',
    InvoiceKind.pending => 'Payment Confirmation',
    InvoiceKind.refunded => 'Refund Receipt',
  };

  static List<({OrderItem item, int quantity})> _consolidateItems(
    List<OrderItem> items,
  ) {
    final consolidated = <({OrderItem item, int quantity})>[];
    for (final item in items) {
      final index = consolidated.indexWhere((entry) {
        final existing = entry.item;
        return existing.productId == item.productId &&
            existing.name == item.name &&
            existing.size == item.size &&
            existing.colorName == item.colorName &&
            existing.price == item.price;
      });
      if (index < 0) {
        consolidated.add((item: item, quantity: item.qty));
      } else {
        final existing = consolidated[index];
        consolidated[index] = (
          item: existing.item,
          quantity: existing.quantity + item.qty,
        );
      }
    }
    return consolidated;
  }

  static Future<InvoiceDoc?> build(
    Order o, {
    required AppUser? customer,
    required String Function(String productId) skuOf,
    String storeName = AppConfig.storeName,
    String storeEmail = AppConfig.storeEmail,
    bool shortReceipt = false,
  }) async {
    final kind = kindFor(o);
    if (kind == null) return null;

    final theme = await _theme();

    if (shortReceipt) {
      return _buildReceipt(o, customer, kind, theme, storeName, storeEmail);
    }

    final logo = await _logo();

    return _buildInvoice(
      o,
      customer,
      kind,
      theme,
      logo,
      skuOf,
      storeName,
      storeEmail,
    );
  }

  // ------------------------------------------------------------
  // A4 INVOICE
  // ------------------------------------------------------------

  static Future<InvoiceDoc> _buildInvoice(
    Order o,
    AppUser? customer,
    InvoiceKind kind,
    pw.ThemeData theme,
    pw.MemoryImage? logo,
    String Function(String productId) skuOf,
    String storeName,
    String storeEmail,
  ) async {
    final doc = pw.Document(
      title: '$storeName ${_title(kind)}',
      author: storeName,
    );

    final number = o.invoiceNo ?? 'Ref ${o.id}';
    final isPaid = kind == InvoiceKind.paid;
    final amountPaid = isPaid ? o.total : 0.0;
    final balance = o.total - amountPaid;

    pw.Widget sectionTitle(String value) {
      return pw.Padding(
        padding: const pw.EdgeInsets.only(bottom: 7),
        child: pw.Text(
          value.toUpperCase(),
          style: pw.TextStyle(
            fontSize: 8,
            color: _primary,
            fontWeight: pw.FontWeight.bold,
            letterSpacing: 1,
          ),
        ),
      );
    }

    pw.Widget infoCard(String title, List<pw.Widget> children) {
      return pw.Container(
        padding: const pw.EdgeInsets.all(12),
        decoration: pw.BoxDecoration(
          color: _light,
          border: pw.Border.all(color: _line),
          borderRadius: pw.BorderRadius.circular(7),
        ),
        child: pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [sectionTitle(title), ...children],
        ),
      );
    }

    pw.Widget infoLine(String label, String value, {bool bold = false}) {
      return pw.Padding(
        padding: const pw.EdgeInsets.only(bottom: 5),
        child: pw.Row(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.SizedBox(
              width: 85,
              child: pw.Text(
                label,
                style: const pw.TextStyle(fontSize: 8.5, color: _gray),
              ),
            ),
            pw.Expanded(
              child: pw.Text(
                value,
                style: pw.TextStyle(
                  fontSize: 8.5,
                  fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
                ),
              ),
            ),
          ],
        ),
      );
    }

    pw.Widget tableHeader(
      String text, {
      pw.TextAlign align = pw.TextAlign.left,
    }) {
      return pw.Padding(
        padding: const pw.EdgeInsets.symmetric(horizontal: 7, vertical: 9),
        child: pw.Text(
          text,
          textAlign: align,
          style: pw.TextStyle(
            color: PdfColors.white,
            fontSize: 8,
            fontWeight: pw.FontWeight.bold,
          ),
        ),
      );
    }

    pw.Widget tableCell(
      String text, {
      pw.TextAlign align = pw.TextAlign.left,
      bool bold = false,
    }) {
      return pw.Padding(
        padding: const pw.EdgeInsets.symmetric(horizontal: 7, vertical: 9),
        child: pw.Text(
          text,
          textAlign: align,
          style: pw.TextStyle(
            fontSize: 8.5,
            fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
          ),
        ),
      );
    }

    pw.Widget totalLine(
      String label,
      String value, {
      bool emphasized = false,
      PdfColor? valueColor,
    }) {
      return pw.Padding(
        padding: const pw.EdgeInsets.symmetric(vertical: 4),
        child: pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text(
              label,
              style: pw.TextStyle(
                fontSize: emphasized ? 12 : 9,
                color: emphasized ? _ink : _gray,
                fontWeight: emphasized
                    ? pw.FontWeight.bold
                    : pw.FontWeight.normal,
              ),
            ),
            pw.Text(
              value,
              style: pw.TextStyle(
                fontSize: emphasized ? 15 : 9,
                color: valueColor ?? _ink,
                fontWeight: pw.FontWeight.bold,
              ),
            ),
          ],
        ),
      );
    }

    final invoiceItems = _consolidateItems(o.items);
    final productRows = <pw.TableRow>[
      pw.TableRow(
        decoration: const pw.BoxDecoration(color: _ink),
        children: [
          tableHeader('PRODUCT'),
          tableHeader('QTY', align: pw.TextAlign.center),
          tableHeader('UNIT PRICE', align: pw.TextAlign.right),
          tableHeader('AMOUNT', align: pw.TextAlign.right),
        ],
      ),
      for (final entry in invoiceItems)
        pw.TableRow(
          decoration: const pw.BoxDecoration(
            border: pw.Border(bottom: pw.BorderSide(color: _line, width: 0.6)),
          ),
          children: [
            pw.Padding(
              padding: const pw.EdgeInsets.symmetric(
                horizontal: 7,
                vertical: 9,
              ),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    entry.item.name,
                    style: pw.TextStyle(
                      fontSize: 9,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                  pw.SizedBox(height: 3),
                  pw.Text(
                    'SKU: ${skuOf(entry.item.productId)}',
                    style: const pw.TextStyle(fontSize: 7.5, color: _gray),
                  ),
                  pw.Text(
                    'Size: ${entry.item.size}  •  Color: ${entry.item.colorName}',
                    style: const pw.TextStyle(fontSize: 7.5, color: _gray),
                  ),
                ],
              ),
            ),
            tableCell('${entry.quantity}', align: pw.TextAlign.center),
            tableCell(_m(entry.item.price), align: pw.TextAlign.right),
            tableCell(
              _m(entry.item.price * entry.quantity),
              align: pw.TextAlign.right,
              bold: true,
            ),
          ],
        ),
    ];

    doc.addPage(
      pw.Page(
        pageTheme: pw.PageTheme(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.fromLTRB(30, 30, 30, 38),
          theme: theme,
        ),
        build: (context) => pw.FittedBox(
          fit: pw.BoxFit.scaleDown,
          alignment: pw.Alignment.topCenter,
          child: pw.SizedBox(
            width: PdfPageFormat.a4.width - 60,
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.stretch,
              children: [
                // Store header
                pw.Container(
                  padding: const pw.EdgeInsets.all(16),
                  decoration: pw.BoxDecoration(
                    color: _ink,
                    borderRadius: pw.BorderRadius.circular(9),
                  ),
                  child: pw.Row(
                    crossAxisAlignment: pw.CrossAxisAlignment.center,
                    children: [
                      if (logo != null)
                        pw.Container(
                          width: 48,
                          height: 48,
                          padding: const pw.EdgeInsets.all(4),
                          decoration: pw.BoxDecoration(
                            color: PdfColors.white,
                            borderRadius: pw.BorderRadius.circular(6),
                          ),
                          child: pw.Image(logo, fit: pw.BoxFit.contain),
                        )
                      else
                        pw.Container(
                          width: 48,
                          height: 48,
                          alignment: pw.Alignment.center,
                          decoration: pw.BoxDecoration(
                            color: _primary,
                            borderRadius: pw.BorderRadius.circular(6),
                          ),
                          child: pw.Text(
                            'E',
                            style: pw.TextStyle(
                              color: PdfColors.white,
                              fontSize: 25,
                              fontWeight: pw.FontWeight.bold,
                            ),
                          ),
                        ),
                      pw.SizedBox(width: 12),
                      pw.Expanded(
                        child: pw.Column(
                          crossAxisAlignment: pw.CrossAxisAlignment.start,
                          children: [
                            pw.Text(
                              storeName,
                              style: pw.TextStyle(
                                color: PdfColors.white,
                                fontSize: 17,
                                fontWeight: pw.FontWeight.bold,
                              ),
                            ),
                            pw.SizedBox(height: 4),
                            pw.Text(
                              AppConfig.storeTagline,
                              style: const pw.TextStyle(
                                color: PdfColor.fromInt(0xFFCBD5E1),
                                fontSize: 8,
                              ),
                            ),
                          ],
                        ),
                      ),
                      pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.end,
                        children: [
                          pw.Text(
                            _title(kind).toUpperCase(),
                            style: pw.TextStyle(
                              color: PdfColors.white,
                              fontSize: 10,
                              fontWeight: pw.FontWeight.bold,
                            ),
                          ),
                          pw.SizedBox(height: 5),
                          pw.Text(
                            number,
                            style: pw.TextStyle(
                              color: const PdfColor.fromInt(0xFFFCA5A5),
                              fontSize: 10,
                              fontWeight: pw.FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                pw.SizedBox(height: 14),

                // Status
                pw.Container(
                  padding: const pw.EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 8,
                  ),
                  decoration: pw.BoxDecoration(
                    color: _statusBackground(kind),
                    borderRadius: pw.BorderRadius.circular(5),
                  ),
                  child: pw.Row(
                    children: [
                      pw.Text(
                        _statusText(kind),
                        style: pw.TextStyle(
                          color: _statusColor(kind),
                          fontSize: 9,
                          fontWeight: pw.FontWeight.bold,
                          letterSpacing: 0.7,
                        ),
                      ),
                      pw.Spacer(),
                      pw.Text(
                        'Order date: ${_dateFormat.format(o.createdAt)}',
                        style: const pw.TextStyle(fontSize: 8, color: _gray),
                      ),
                    ],
                  ),
                ),

                if (kind == InvoiceKind.pending) ...[
                  pw.SizedBox(height: 9),
                  pw.Container(
                    padding: const pw.EdgeInsets.all(10),
                    decoration: pw.BoxDecoration(
                      color: _amberLight,
                      border: pw.Border.all(color: _amber),
                      borderRadius: pw.BorderRadius.circular(5),
                    ),
                    child: pw.Text(
                      'IMPORTANT: Payment has not been received yet. This is only a payment confirmation, NOT a paid receipt. A receipt will be available after payment is confirmed.',
                      style: const pw.TextStyle(fontSize: 8.5, color: _ink),
                    ),
                  ),
                ],

                pw.SizedBox(height: 12),

                // Store and customer information
                pw.Row(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Expanded(
                      child: infoCard('Sold by', [
                        pw.Text(
                          storeName,
                          style: pw.TextStyle(
                            fontSize: 10,
                            fontWeight: pw.FontWeight.bold,
                          ),
                        ),
                        pw.SizedBox(height: 5),
                        pw.Text(
                          AppConfig.storeAddress,
                          style: const pw.TextStyle(fontSize: 8),
                        ),
                        pw.Text(
                          AppConfig.storePhone,
                          style: const pw.TextStyle(fontSize: 8),
                        ),
                        pw.Text(
                          storeEmail,
                          style: const pw.TextStyle(fontSize: 8),
                        ),
                      ]),
                    ),
                    pw.SizedBox(width: 10),
                    pw.Expanded(
                      child: infoCard('Customer', [
                        pw.Text(
                          o.customerName,
                          style: pw.TextStyle(
                            fontSize: 10,
                            fontWeight: pw.FontWeight.bold,
                          ),
                        ),
                        if (customer?.email.isNotEmpty ?? false)
                          pw.Text(
                            customer!.email,
                            style: const pw.TextStyle(fontSize: 8),
                          ),
                        pw.Text(
                          o.address.phone.isNotEmpty
                              ? o.address.phone
                              : (customer?.phone ?? '-'),
                          style: const pw.TextStyle(fontSize: 8),
                        ),
                        pw.SizedBox(height: 4),
                        pw.Text(
                          'Delivery address',
                          style: const pw.TextStyle(
                            fontSize: 7.5,
                            color: _gray,
                          ),
                        ),
                        pw.Text(
                          '${o.address.name}\n${o.address.full}',
                          style: const pw.TextStyle(fontSize: 8),
                        ),
                      ]),
                    ),
                  ],
                ),

                pw.SizedBox(height: 10),

                // Order and payment details
                pw.Row(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Expanded(
                      child: infoCard('Order details', [
                        infoLine('Order ID', o.id, bold: true),
                        if (o.invoiceNo != null)
                          infoLine('Invoice no.', o.invoiceNo!),
                        infoLine(
                          'Delivery',
                          '${o.deliveryMethod.label} (${o.deliveryMethod.eta})',
                        ),
                        if (o.couponCode != null)
                          infoLine('Coupon', o.couponCode!),
                      ]),
                    ),
                    pw.SizedBox(width: 10),
                    pw.Expanded(
                      child: infoCard('Payment details', [
                        infoLine('Method', o.paymentMethod.label),
                        infoLine('Status', o.paymentStatus.label, bold: true),
                        if (o.paymentRef != null)
                          infoLine('Reference', o.paymentRef!),
                        infoLine(
                          'Paid on',
                          o.paidAt != null
                              ? _dateFormat.format(o.paidAt!)
                              : 'Not yet received',
                        ),
                        if (o.simulated && isPaid)
                          infoLine('Payment mode', 'Demo / test'),
                      ]),
                    ),
                  ],
                ),

                pw.SizedBox(height: 16),

                pw.Text(
                  'ORDER ITEMS',
                  style: pw.TextStyle(
                    fontSize: 9,
                    color: _primary,
                    fontWeight: pw.FontWeight.bold,
                    letterSpacing: 1,
                  ),
                ),

                pw.SizedBox(height: 7),

                pw.Table(
                  columnWidths: {
                    0: const pw.FlexColumnWidth(5),
                    1: const pw.FixedColumnWidth(38),
                    2: const pw.FixedColumnWidth(76),
                    3: const pw.FixedColumnWidth(76),
                  },
                  defaultVerticalAlignment:
                      pw.TableCellVerticalAlignment.middle,
                  children: productRows,
                ),

                pw.SizedBox(height: 14),

                // Totals
                pw.Row(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Expanded(
                      child: pw.Container(
                        padding: const pw.EdgeInsets.all(12),
                        decoration: pw.BoxDecoration(
                          color: _statusBackground(kind),
                          borderRadius: pw.BorderRadius.circular(7),
                        ),
                        child: pw.Column(
                          crossAxisAlignment: pw.CrossAxisAlignment.start,
                          children: [
                            pw.Text(
                              _statusText(kind),
                              style: pw.TextStyle(
                                fontSize: 10,
                                color: _statusColor(kind),
                                fontWeight: pw.FontWeight.bold,
                              ),
                            ),
                            pw.SizedBox(height: 7),
                            pw.Text(
                              kind == InvoiceKind.pending
                                  ? 'Please complete your payment to confirm this order.'
                                  : kind == InvoiceKind.refunded
                                  ? 'This order has been refunded.'
                                  : 'Thank you! Your payment has been received.',
                              style: const pw.TextStyle(
                                fontSize: 8,
                                color: _ink,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    pw.SizedBox(width: 12),
                    pw.Container(
                      width: 205,
                      padding: const pw.EdgeInsets.all(12),
                      decoration: pw.BoxDecoration(
                        color: _light,
                        border: pw.Border.all(color: _line),
                        borderRadius: pw.BorderRadius.circular(7),
                      ),
                      child: pw.Column(
                        children: [
                          totalLine('Subtotal', _m(o.subtotal)),
                          if (o.discount > 0)
                            totalLine(
                              'Discount',
                              '-${_m(o.discount)}',
                              valueColor: _green,
                            ),
                          totalLine(
                            'Delivery fee',
                            o.deliveryFee == 0 ? 'FREE' : _m(o.deliveryFee),
                          ),
                          pw.Divider(color: _line),
                          totalLine('TOTAL', _m(o.total), emphasized: true),
                          pw.SizedBox(height: 5),
                          totalLine(
                            'Amount paid',
                            _m(amountPaid),
                            valueColor: isPaid ? _green : _gray,
                          ),
                          if (kind == InvoiceKind.refunded)
                            totalLine(
                              'Refunded',
                              _m(o.total),
                              valueColor: _blue,
                            )
                          else
                            totalLine(
                              'Balance due',
                              _m(balance),
                              valueColor: balance > 0 ? _amber : _green,
                            ),
                        ],
                      ),
                    ),
                  ],
                ),

                pw.SizedBox(height: 16),

                // Footer message
                pw.Container(
                  width: double.infinity,
                  padding: const pw.EdgeInsets.all(12),
                  decoration: pw.BoxDecoration(
                    border: pw.Border.all(color: _line),
                    borderRadius: pw.BorderRadius.circular(7),
                  ),
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        'Thank you for shopping with $storeName!',
                        style: pw.TextStyle(
                          fontSize: 11,
                          color: _primary,
                          fontWeight: pw.FontWeight.bold,
                        ),
                      ),
                      pw.SizedBox(height: 5),
                      pw.Text(
                        'Return policy: ${AppConfig.returnPolicy}',
                        style: const pw.TextStyle(fontSize: 8, color: _gray),
                      ),
                      pw.SizedBox(height: 3),
                      pw.Text(
                        'Support: $storeEmail • ${AppConfig.storePhone}',
                        style: const pw.TextStyle(fontSize: 8, color: _gray),
                      ),
                      pw.Text(
                        'Website: ${AppConfig.storeWebsite}',
                        style: const pw.TextStyle(fontSize: 8, color: _gray),
                      ),
                      if (o.simulated && isPaid) ...[
                        pw.SizedBox(height: 5),
                        pw.Text(
                          'Demo/test payment. No real money was transferred.',
                          style: const pw.TextStyle(
                            fontSize: 7.5,
                            color: _gray,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    final bytes = await doc.save();

    final fileName = kind == InvoiceKind.pending
        ? 'Payment-pending-${o.id}.pdf'
        : '${o.invoiceNo ?? o.id}.pdf';

    return InvoiceDoc(bytes, fileName, kind);
  }

  // ------------------------------------------------------------
  // SHORT RECEIPT (80mm)
  // ------------------------------------------------------------

  static Future<InvoiceDoc> _buildReceipt(
    Order o,
    AppUser? customer,
    InvoiceKind kind,
    pw.ThemeData theme,
    String storeName,
    String storeEmail,
  ) async {
    final logo = await _logo();
    final paid = kind == InvoiceKind.paid;
    final number = o.invoiceNo ?? o.id;

    final doc = pw.Document(title: '$storeName - $number', author: storeName);

    final width = 80 * PdfPageFormat.mm;
    final receiptItems = _consolidateItems(o.items);
    final receiptHeight = 1200.0 + receiptItems.length * 100;

    pw.Widget divider() => pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 5),
      child: pw.Divider(color: _line),
    );

    pw.Widget line(
      String label,
      String value, {
      bool bold = false,
      PdfColor? color,
    }) {
      return pw.Padding(
        padding: const pw.EdgeInsets.symmetric(vertical: 3),
        child: pw.Row(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Expanded(
              flex: 5,
              child: pw.Text(
                label,
                style: pw.TextStyle(
                  fontSize: 8,
                  color: color ?? _gray,
                  fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
                ),
              ),
            ),
            pw.Expanded(
              flex: 5,
              child: pw.Text(
                value,
                textAlign: pw.TextAlign.right,
                style: pw.TextStyle(
                  fontSize: 8,
                  color: color ?? _ink,
                  fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
                ),
              ),
            ),
          ],
        ),
      );
    }

    doc.addPage(
      pw.MultiPage(
        pageTheme: pw.PageTheme(
          pageFormat: PdfPageFormat(width, receiptHeight, marginAll: 10),
          theme: theme,
        ),
        build: (context) => [
          if (logo != null)
            pw.Center(
              child: pw.Image(
                logo,
                width: 55,
                height: 55,
                fit: pw.BoxFit.contain,
              ),
            ),

          pw.SizedBox(height: 5),

          pw.Text(
            storeName,
            textAlign: pw.TextAlign.center,
            style: pw.TextStyle(
              fontSize: 13,
              fontWeight: pw.FontWeight.bold,
              color: _ink,
            ),
          ),

          pw.SizedBox(height: 4),

          for (final value in [
            AppConfig.storeAddress,
            AppConfig.storePhone,
            storeEmail,
          ])
            if (value.isNotEmpty)
              pw.Text(
                value,
                textAlign: pw.TextAlign.center,
                style: const pw.TextStyle(fontSize: 7.5, color: _gray),
              ),

          divider(),

          pw.Container(
            padding: const pw.EdgeInsets.symmetric(vertical: 7),
            decoration: pw.BoxDecoration(
              color: _statusBackground(kind),
              borderRadius: pw.BorderRadius.circular(4),
            ),
            child: pw.Column(
              children: [
                pw.Text(
                  _statusText(kind),
                  textAlign: pw.TextAlign.center,
                  style: pw.TextStyle(
                    fontSize: 10,
                    fontWeight: pw.FontWeight.bold,
                    color: _statusColor(kind),
                  ),
                ),
                if (kind == InvoiceKind.pending)
                  pw.Padding(
                    padding: const pw.EdgeInsets.only(top: 4),
                    child: pw.Text(
                      'NOT A PAID RECEIPT',
                      style: pw.TextStyle(
                        fontSize: 7,
                        color: _amber,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                  ),
              ],
            ),
          ),

          divider(),

          line(
            kind == InvoiceKind.pending ? 'Order reference' : 'Receipt no.',
            number,
          ),
          line('Order ID', o.id),
          line('Date', _dateFormat.format(o.paidAt ?? o.createdAt)),
          line('Customer', o.customerName),
          if (o.address.phone.isNotEmpty)
            line('Phone', o.address.phone)
          else if (customer?.phone.isNotEmpty ?? false)
            line('Phone', customer!.phone),
          if (customer?.email.isNotEmpty ?? false)
            line('Email', customer!.email),

          divider(),

          pw.Text(
            'ITEMS',
            style: pw.TextStyle(
              fontSize: 9,
              fontWeight: pw.FontWeight.bold,
              color: _primary,
            ),
          ),

          pw.SizedBox(height: 7),

          for (final entry in receiptItems) ...[
            pw.Text(
              entry.item.name,
              style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold),
            ),
            pw.SizedBox(height: 2),
            pw.Text(
              'Size: ${entry.item.size} • Color: ${entry.item.colorName}',
              style: const pw.TextStyle(fontSize: 7, color: _gray),
            ),
            pw.SizedBox(height: 2),
            line(
              '${entry.quantity} × ${_m(entry.item.price)}',
              _m(entry.item.price * entry.quantity),
            ),
            pw.SizedBox(height: 5),
          ],

          divider(),

          line('Subtotal', _m(o.subtotal)),
          if (o.discount > 0)
            line('Discount', '-${_m(o.discount)}', color: _green),
          line('Delivery', o.deliveryFee == 0 ? 'FREE' : _m(o.deliveryFee)),

          pw.SizedBox(height: 5),

          pw.Container(
            padding: const pw.EdgeInsets.all(8),
            decoration: pw.BoxDecoration(
              color: _light,
              borderRadius: pw.BorderRadius.circular(5),
            ),
            child: pw.Column(
              children: [
                line('TOTAL', _m(o.total), bold: true),
                line(
                  'Amount paid',
                  _m(paid ? o.total : 0),
                  bold: true,
                  color: paid ? _green : _gray,
                ),
                if (kind == InvoiceKind.refunded)
                  line('Refunded', _m(o.total), bold: true, color: _blue)
                else
                  line(
                    'Balance due',
                    _m(paid ? 0 : o.total),
                    bold: true,
                    color: paid ? _green : _amber,
                  ),
              ],
            ),
          ),

          divider(),

          line('Payment method', o.paymentMethod.label),
          line('Payment status', o.paymentStatus.label, bold: true),

          if (o.paymentRef != null) line('Transaction ref', o.paymentRef!),

          if (o.simulated && paid) ...[
            pw.SizedBox(height: 7),
            pw.Text(
              'Demo/test payment. No real money was transferred.',
              textAlign: pw.TextAlign.center,
              style: const pw.TextStyle(fontSize: 7, color: _gray),
            ),
          ],

          pw.SizedBox(height: 12),

          pw.Text(
            'Thank you for shopping with us!',
            textAlign: pw.TextAlign.center,
            style: pw.TextStyle(
              fontSize: 9,
              fontWeight: pw.FontWeight.bold,
              color: _primary,
            ),
          ),

          pw.SizedBox(height: 4),

          pw.Text(
            AppConfig.storeWebsite,
            textAlign: pw.TextAlign.center,
            style: const pw.TextStyle(fontSize: 7, color: _gray),
          ),
        ],
      ),
    );

    return InvoiceDoc(await doc.save(), 'Receipt-$number.pdf', kind);
  }

  // ------------------------------------------------------------
  // SAVE AND SHARE
  // ------------------------------------------------------------

  static Future<String> saveLocal(InvoiceDoc document) async {
    final directory = await getApplicationDocumentsDirectory();

    final file = File(
      '${directory.path}'
      '${Platform.pathSeparator}invoices'
      '${Platform.pathSeparator}${document.fileName}',
    );

    await file.parent.create(recursive: true);
    await file.writeAsBytes(document.bytes, flush: true);

    return file.path;
  }

  static Future<void> share(InvoiceDoc document) {
    return Printing.sharePdf(
      bytes: document.bytes,
      filename: document.fileName,
    );
  }

  static Future<void> printDocument(InvoiceDoc document) {
    return Printing.layoutPdf(
      name: document.fileName,
      onLayout: (format) async => document.bytes,
    );
  }
}
