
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

  void _selectFormat({
    bool? invoice,
    ReceiptPaperSize? paperSize,
  }) {
    final nextInvoice = invoice ?? _showInvoice;
    final nextPaperSize = paperSize ?? _paperSize;

    if (nextInvoice == _showInvoice &&
        nextPaperSize == _paperSize) {
      return;
    }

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

    if (document != null &&
        document.kind != InvoiceKind.pending) {
      try {
        await InvoiceService.saveLocal(document);
      } catch (_) {}
    }

    if (mounted &&
        invoice == _showInvoice &&
        paperSize == _paperSize) {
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
        snack(
          context,
          'Could not open the print interface',
          error: true,
        );
      }
    } finally {
      if (mounted) {
        setState(() => _printing = false);
      }
    }
  }

  Future<void> _saveDocument() async {
    final document = _doc;
    if (document == null) return;

    try {
      final path = await InvoiceService.saveLocal(document);

      if (mounted) {
        snack(context, 'Saved successfully: $path');
      }
    } catch (_) {
      if (mounted) {
        snack(
          context,
          'Could not save the document',
          error: true,
        );
      }
    }
  }

  Future<void> _shareDocument() async {
    final document = _doc;
    if (document == null) return;

    try {
      await InvoiceService.share(document);
    } catch (_) {
      if (mounted) {
        snack(
          context,
          'Could not share the document',
          error: true,
        );
      }
    }
  }

  // --------------------------------------------------
  // FORMAT SELECTION
  // --------------------------------------------------

  Widget _formatControls(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Column(
        children: [
          SegmentedButton<bool>(
            segments: const [
              ButtonSegment(
                value: false,
                label: Text('Receipt'),
              ),
              ButtonSegment(
                value: true,
                label: Text('A4 invoice'),
              ),
            ],
            selected: {_showInvoice},
            showSelectedIcon: false,
            style: ButtonStyle(
              foregroundColor:
              WidgetStateProperty.resolveWith<Color>(
                    (states) {
                  if (states.contains(WidgetState.selected)) {
                    return Colors.white;
                  }
                  return const Color(0xFF374151);
                },
              ),
              backgroundColor:
              WidgetStateProperty.resolveWith<Color>(
                    (states) {
                  if (states.contains(WidgetState.selected)) {
                    return AppColors.primaryHover;
                  }
                  return Colors.white;
                },
              ),
              side: WidgetStateProperty.all(
                const BorderSide(
                  color: Color(0xFFD1D5DB),
                ),
              ),
            ),
            onSelectionChanged: (selection) {
              _selectFormat(invoice: selection.first);
            },
          ),

          if (!_showInvoice) ...[
            const SizedBox(height: 10),

            Wrap(
              spacing: 8,
              children: [
                for (final size in const [
                  ReceiptPaperSize.roll80,
                  ReceiptPaperSize.a4,
                ])
                  ChoiceChip(
                    label: Text(
                      size == ReceiptPaperSize.a4
                          ? 'A4 paper'
                          : '80 mm',
                    ),
                    selected: _paperSize == size,
                    backgroundColor: Colors.white,
                    selectedColor: AppColors.primaryHover,
                    labelStyle: TextStyle(
                      color: _paperSize == size
                          ? Colors.white
                          : const Color(0xFF374151),
                      fontWeight: FontWeight.w600,
                    ),
                    side: const BorderSide(
                      color: Color(0xFFD1D5DB),
                    ),
                    onSelected: (_) {
                      _selectFormat(paperSize: size);
                    },
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  // --------------------------------------------------
  // RECEIPT COLORS AND TEXT
  // --------------------------------------------------

  static const Color _ink = Color(0xFF111827);
  static const Color _muted = Color(0xFF6B7280);
  static const Color _line = Color(0xFFE5E7EB);

  TextStyle _style(
      double size, {
        Color color = _ink,
        bool bold = false,
      }) {
    return TextStyle(
      color: color,
      fontSize: size,
      fontWeight: bold
          ? FontWeight.w700
          : FontWeight.w400,
    );
  }

  Widget _row(
      String label,
      String value, {
        bool total = false,
      }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: _style(
              total ? 16 : 13,
              color: total ? _ink : _muted,
              bold: total,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: _style(
                total ? 22 : 13,
                bold: total,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --------------------------------------------------
  // RECEIPT CARD
  // --------------------------------------------------

  Widget _receiptCard(
      BuildContext context,
      Order order,
      String storeName,
      ) {
    final money = NumberFormat.currency(
      locale: 'en_US',
      symbol: '\$',
      decimalDigits: 2,
    );

    const divider = Divider(
      height: 32,
      color: _line,
    );

    return Center(
      child: Container(
        margin: const EdgeInsets.all(16),
        padding: const EdgeInsets.all(20),
        constraints: const BoxConstraints(
          maxWidth: 520,
        ),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: _line),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 15,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: DefaultTextStyle(
          style: const TextStyle(
            color: _ink,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Image.asset(
                    Brand.logo,
                    width: 44,
                    height: 44,
                    errorBuilder: (_, _, _) {
                      return Icon(
                        Icons.storefront_rounded,
                        size: 40,
                        color: AppColors.primaryHover,
                      );
                    },
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment:
                      CrossAxisAlignment.start,
                      children: [
                        Text(
                          storeName,
                          style: _style(17, bold: true),
                        ),
                        Text(
                          AppConfig.storeAddress,
                          style: _style(
                            12,
                            color: _muted,
                          ),
                        ),
                        Text(
                          AppConfig.storePhone,
                          style: _style(
                            12,
                            color: _muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              divider,

              Center(
                child: Column(
                  children: [
                    Text(
                      money.format(order.total),
                      style: _style(34, bold: true),
                    ),
                    const SizedBox(height: 8),
                    StatusChip(
                      order.paymentStatus.label,
                      order.paymentStatus.color,
                    ),
                  ],
                ),
              ),

              divider,

              _row(
                'Receipt no.',
                order.invoiceNo ?? order.id,
              ),

              _row(
                'Date',
                DateFormat('MMM d, yyyy, h:mm a')
                    .format(order.paidAt ?? order.createdAt),
              ),

              _row(
                'Customer',
                order.customerName,
              ),

              _row(
                'Paid with',
                order.paymentMethod.label,
              ),

              divider,

              for (final item in order.items)
                Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: Row(
                    crossAxisAlignment:
                    CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment:
                          CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.name,
                              style: _style(
                                14,
                                bold: true,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Size ${item.size}, ${item.colorName}',
                              style: _style(
                                12,
                                color: _muted,
                              ),
                            ),
                            Text(
                              '${item.qty} × ${money.format(item.price)}',
                              style: _style(
                                12,
                                color: _muted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        money.format(item.total),
                        style: _style(14),
                      ),
                    ],
                  ),
                ),

              const Divider(
                height: 18,
                color: _line,
              ),

              _row(
                'Subtotal',
                money.format(order.subtotal),
              ),

              if (order.discount > 0)
                _row(
                  'Discount',
                  '-${money.format(order.discount)}',
                ),

              _row(
                'Delivery fee',
                order.deliveryFee == 0
                    ? 'Free'
                    : money.format(order.deliveryFee),
              ),

              const SizedBox(height: 6),

              _row(
                'Total',
                money.format(order.total),
                total: true,
              ),

              divider,

              Text(
                'Thank you for shopping with us!',
                textAlign: TextAlign.center,
                style: _style(
                  13,
                  color: _muted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // --------------------------------------------------
  // BOTTOM ACTIONS
  // --------------------------------------------------

  Widget _bottomActions() {
    final ready = _doc != null;

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          16,
          8,
          16,
          12,
        ),
        child: Row(
          children: [
            IconButton.outlined(
              tooltip: 'Share',
              onPressed: ready ? _shareDocument : null,
              icon: const Icon(Icons.ios_share_rounded),
            ),

            const SizedBox(width: 8),

            IconButton.outlined(
              tooltip: 'Save',
              onPressed: ready ? _saveDocument : null,
              icon: const Icon(Icons.download_rounded),
            ),

            const SizedBox(width: 12),

            Expanded(
              child: FilledButton.icon(
                onPressed:
                ready && !_printing
                    ? _printDocument
                    : null,
                icon: const Icon(Icons.print_rounded),
                label: Text(
                  _printing ? 'Opening...' : 'Print',
                ),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primaryHover,
                  foregroundColor: Colors.white,
                  minimumSize: const Size.fromHeight(48),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --------------------------------------------------
  // MAIN SCREEN
  // --------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final order = context
        .watch<OrderStore>()
        .byId(widget.orderId);

    final kind = order == null
        ? null
        : InvoiceService.kindFor(order);

    final title = kind == InvoiceKind.pending
        ? 'Payment confirmation'
        : _showInvoice
        ? 'Invoice'
        : 'Receipt';

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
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
                  if (snapshot.connectionState !=
                      ConnectionState.done) {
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
                      message: snapshot.error?.toString() ??
                          'Please try again.',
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
                      message:
                      'A document is not available for this order or payment status.',
                    );
                  }

                  if (!_showInvoice) {
                    return ListView(
                      padding: EdgeInsets.zero,
                      children: [
                        _receiptCard(
                          context,
                          order,
                          context
                              .watch<SettingsStore>()
                              .storeName,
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
                      color: Theme.of(context).brightness ==
                          Brightness.dark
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
