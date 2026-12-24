import 'package:flutter/material.dart' hide Text;
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:printing/printing.dart';

import '../../core/branding.dart';
import '../../core/config.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/nav.dart';
import '../../core/widgets/tr_text.dart';
import '../../core/widgets/widgets.dart';
import '../../models/order.dart';
import '../../services/auth_store.dart';
import '../../services/catalog_store.dart';
import '../../services/invoice_service.dart';
import '../../services/order_store.dart';
import '../../services/settings_store.dart';

class InvoiceScreen extends StatefulWidget {
  final String orderId;

  const InvoiceScreen({super.key, required this.orderId});

  @override
  State<InvoiceScreen> createState() => _InvoiceScreenState();
}

class _InvoiceScreenState extends State<InvoiceScreen> {
  Future<InvoiceDoc?>? _future;
  InvoiceDoc? _doc;
  bool _showInvoice = false;
  ReceiptPaperSize _paperSize = ReceiptPaperSize.roll80;
  bool _printing = false;

  void _selectFormat({bool? invoice, ReceiptPaperSize? paperSize}) {
    final nextInvoice = invoice ?? _showInvoice;
    final nextPaperSize = paperSize ?? _paperSize;
    if (nextInvoice == _showInvoice && nextPaperSize == _paperSize) return;

    setState(() {
      _showInvoice = nextInvoice;
      _paperSize = nextPaperSize;
      _doc = null;
      _future = _load();
    });
  }

  Future<InvoiceDoc?> _load() async {
    final orders = context.read<OrderStore>();
    final auth = context.read<AuthStore>();
    final catalog = context.read<CatalogStore>();
    final settings = context.read<SettingsStore>();

    final invoice = _showInvoice;
    final paperSize = _paperSize;
    final order = orders.byId(widget.orderId);
    if (order == null) return null;

    final customer = auth.users
        .where((user) => user.id == order.userId)
        .firstOrNull;
    final document = await InvoiceService.build(
      order,
      customer: customer,
      skuOf: (id) => catalog.byId(id)?.sku ?? '-',
      storeName: settings.storeName,
      storeEmail: settings.currencyNote,
      shortReceipt: !invoice,
      receiptPaperSize: paperSize,
    );

    if (document != null && document.kind != InvoiceKind.pending) {
      try {
        await InvoiceService.saveLocal(document);
      } catch (_) {}
    }

    if (mounted && invoice == _showInvoice && paperSize == _paperSize) {
      setState(() => _doc = document);
    }
    return document;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _future ??= _load();
  }

  Future<void> _printDocument() async {
    final document = _doc;
    if (document == null || _printing) return;

    setState(() => _printing = true);
    try {
      await InvoiceService.printDocument(document);
    } catch (_) {
      if (mounted) {
        snack(context, 'Could not open the print interface', error: true);
      }
    } finally {
      if (mounted) setState(() => _printing = false);
    }
  }

  Future<void> _saveDocument() async {
    final document = _doc;
    if (document == null) return;

    try {
      final path = await InvoiceService.saveLocal(document);
      if (mounted) snack(context, 'Saved successfully: $path');
    } catch (_) {
      if (mounted) snack(context, 'Could not save the document', error: true);
    }
  }

  Future<void> _shareDocument() async {
    final document = _doc;
    if (document == null) return;

    try {
      await InvoiceService.share(document);
    } catch (_) {
      if (mounted) snack(context, 'Could not share the document', error: true);
    }
  }

  Widget _formatControls(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            children: [
              ChoiceChip(
                label: const Text('Receipt'),
                selected: !_showInvoice,
                onSelected: (_) => _selectFormat(invoice: false),
              ),
              ChoiceChip(
                label: const Text('A4 invoice'),
                selected: _showInvoice,
                onSelected: (_) => _selectFormat(invoice: true),
              ),
            ],
          ),
          if (!_showInvoice) ...[
            const SizedBox(height: 8),
            SegmentedButton<ReceiptPaperSize>(
              segments: const [
                ButtonSegment(
                  value: ReceiptPaperSize.roll80,
                  label: Text('80 mm'),
                ),
                ButtonSegment(
                  value: ReceiptPaperSize.a4,
                  label: Text('A4 paper'),
                ),
              ],
              selected: {_paperSize},
              showSelectedIcon: false,
              style: ButtonStyle(
                visualDensity: VisualDensity.compact,
                foregroundColor: WidgetStateProperty.resolveWith(
                  (states) => states.contains(WidgetState.selected)
                      ? colors.onPrimary
                      : colors.onSurface,
                ),
                backgroundColor: WidgetStateProperty.resolveWith(
                  (states) => states.contains(WidgetState.selected)
                      ? colors.primary
                      : colors.surface,
                ),
              ),
              onSelectionChanged: (selection) =>
                  _selectFormat(paperSize: selection.first),
            ),
          ],
        ],
      ),
    );
  }

  Widget _receiptLine(
    String label,
    String value, {
    bool bold = false,
    double fontSize = 14,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                color: Colors.black87,
                fontSize: fontSize,
                fontWeight: bold ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: TextStyle(
                color: Colors.black,
                fontSize: fontSize,
                fontWeight: bold ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _receiptCard(BuildContext context, Order order, String storeName) {
    final money = NumberFormat.currency(
      locale: 'en_US',
      symbol: '\$',
      decimalDigits: 2,
    );
    final number = order.invoiceNo ?? order.id;

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Container(
        width: double.infinity,
        constraints: const BoxConstraints(maxWidth: 700),
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE5E7EB)),
          boxShadow: const [
            BoxShadow(
              color: Color(0x12000000),
              blurRadius: 18,
              offset: Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Image.asset(
                  Brand.logo,
                  width: 52,
                  height: 52,
                  fit: BoxFit.contain,
                  errorBuilder: (_, _, _) => Icon(
                    Icons.storefront_rounded,
                    size: 44,
                    color: AppColors.primaryHover,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        storeName,
                        style: const TextStyle(
                          color: Colors.black,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        AppConfig.storeAddress,
                        style: TextStyle(color: Colors.black87, fontSize: 12),
                      ),
                      const SizedBox(height: 2),
                      const Text(
                        AppConfig.storePhone,
                        style: TextStyle(color: Colors.black87, fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const _DashedDivider(),
            const SizedBox(height: 10),
            Text(
              'RECEIPT  •  $number',
              style: const TextStyle(
                color: Colors.black,
                fontSize: 15,
                fontWeight: FontWeight.bold,
              ),
            ),
            _receiptLine(
              'Date and time',
              DateFormat('MMM d, yyyy • h:mm a')
                  .format(order.paidAt ?? order.createdAt),
            ),
            _receiptLine('Customer', order.customerName),
            _receiptLine('Payment method', order.paymentMethod.label),
            _receiptLine(
              'Payment status',
              order.paymentStatus.label,
              bold: true,
            ),
            const SizedBox(height: 6),
            const _DashedDivider(),
            const SizedBox(height: 12),
            const Text(
              'ITEMS BOUGHT',
              style: TextStyle(
                color: Colors.black,
                fontSize: 14,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.4,
              ),
            ),
            const SizedBox(height: 6),
            for (final item in order.items) ...[
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      item.name,
                      style: const TextStyle(
                        color: Colors.black,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'Size: ${item.size}  •  Color: ${item.colorName}',
                      style: const TextStyle(
                        color: Colors.black87,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 4),
                    _receiptLine(
                      '${item.qty} × ${money.format(item.price)}',
                      money.format(item.total),
                      fontSize: 13,
                    ),
                  ],
                ),
              ),
              const _DashedDivider(),
            ],
            const SizedBox(height: 8),
            const _DashedDivider(),
            const SizedBox(height: 8),
            _receiptLine('Subtotal', money.format(order.subtotal)),
            if (order.discount > 0)
              _receiptLine('Discount', '-${money.format(order.discount)}'),
            _receiptLine(
              'Delivery fee',
              order.deliveryFee == 0 ? 'FREE' : money.format(order.deliveryFee),
            ),
            const SizedBox(height: 6),
            _receiptLine(
              'TOTAL',
              money.format(order.total),
              bold: true,
              fontSize: 20,
            ),
            const SizedBox(height: 12),
            const _DashedDivider(),
            const SizedBox(height: 12),
            const Text(
              'Thank you for shopping with us!',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.black,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _bottomActions() {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
        child: Row(
          children: [
            if (_showInvoice) ...[
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _doc == null ? null : _saveDocument,
                  icon: const Icon(Icons.download_rounded),
                  label: const Text('Save'),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
            ] else ...[
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _doc == null ? null : _shareDocument,
                  icon: const Icon(Icons.ios_share_rounded),
                  label: const Text('Share PDF'),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
              const SizedBox(width: 10),
            ],
            if (_showInvoice) ...[const SizedBox(width: 10)],
            Expanded(
              child: ElevatedButton.icon(
                onPressed: _doc == null || _printing ? null : _printDocument,
                icon: _printing
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.print_rounded),
                label: Text(_printing ? 'Opening...' : 'Print'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryHover,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final order = context.watch<OrderStore>().byId(widget.orderId);
    final kind = order == null ? null : InvoiceService.kindFor(order);
    final title = kind == InvoiceKind.pending
        ? 'Payment confirmation'
        : _showInvoice
        ? 'Invoice'
        : 'Receipt';

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: [
          IconButton(
            tooltip: 'Save a copy',
            onPressed: _doc == null ? null : _saveDocument,
            icon: const Icon(Icons.download_rounded),
          ),
          IconButton(
            tooltip: 'Share document',
            onPressed: _doc == null ? null : _shareDocument,
            icon: const Icon(Icons.ios_share_rounded),
          ),
        ],
      ),
      body: ResponsiveBody(
        maxWidth: 1100,
        child: Column(
          children: [
            _formatControls(context),
            Expanded(
              child: FutureBuilder<InvoiceDoc?>(
                future: _future,
                builder: (context, snapshot) {
                  if (snapshot.connectionState != ConnectionState.done) {
                    return const Center(
                      child: BrandLoader(
                        size: 52,
                        label: 'Preparing your document...',
                      ),
                    );
                  }
                  if (snapshot.hasError) {
                    return EmptyState(
                      icon: Icons.error_outline,
                      title: 'Could not prepare document',
                      message:
                          snapshot.error?.toString() ?? 'Please try again.',
                      action: 'Retry',
                      onAction: () {
                        setState(() {
                          _doc = null;
                          _future = _load();
                        });
                      },
                    );
                  }

                  final document = snapshot.data;
                  if (document == null || order == null) {
                    return const EmptyState(
                      icon: Icons.receipt_long_outlined,
                      title: 'No document available',
                      message: 'A document is not available for this order or payment status.',
                    );
                  }

                  if (!_showInvoice) {
                    return ListView(
                      padding: EdgeInsets.zero,
                      children: [
                        _receiptCard(
                          context,
                          order,
                          context.watch<SettingsStore>().storeName,
                        ),
                      ],
                    );
                  }

                  return PdfPreview(
                    build: (_) async => document.bytes,
                    pdfFileName: document.fileName,
                    canChangePageFormat: false,
                    canChangeOrientation: false,
                    canDebug: false,
                    allowSharing: false,
                    allowPrinting: false,
                    maxPageWidth: 850,
                    pdfPreviewPageDecoration: BoxDecoration(
                      color: Theme.of(context).brightness == Brightness.dark
                          ? const Color(0xFF252B36)
                          : const Color(0xFFE9EDF3),
                    ),
                  );
                },
              ),
            ),
            _bottomActions(),
          ],
        ),
      ),
    );
  }
}

class _DashedDivider extends StatelessWidget {
  const _DashedDivider();

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 1,
    child: CustomPaint(
      painter: _DashedDividerPainter(),
      size: const Size(double.infinity, 1),
    ),
  );
}

class _DashedDividerPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF9CA3AF)
      ..strokeWidth = 1;
    const dashWidth = 5.0;
    const gap = 4.0;
    for (double x = 0; x < size.width; x += dashWidth + gap) {
      canvas.drawLine(
        Offset(x, size.height / 2),
        Offset((x + dashWidth).clamp(0, size.width), size.height / 2),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _DashedDividerPainter oldDelegate) => false;
}
