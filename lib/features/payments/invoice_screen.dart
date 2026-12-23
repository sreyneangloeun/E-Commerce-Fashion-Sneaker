
import 'package:flutter/material.dart' hide Text;
import 'package:provider/provider.dart';
import 'package:printing/printing.dart';

import '../../core/widgets/tr_text.dart';
import '../../core/branding.dart';
import '../../core/utils/nav.dart';
import '../../core/widgets/widgets.dart';
import '../../services/auth_store.dart';
import '../../services/catalog_store.dart';
import '../../services/invoice_service.dart';
import '../../services/order_store.dart';
import '../../services/settings_store.dart';
import '../../core/utils/l10n.dart';

class InvoiceScreen extends StatefulWidget {
  final String orderId;

  const InvoiceScreen({
    super.key,
    required this.orderId,
  });

  @override
  State<InvoiceScreen> createState() => _InvoiceScreenState();
}

class _InvoiceScreenState extends State<InvoiceScreen> {
  Future<InvoiceDoc?>? _future;
  InvoiceDoc? _doc;
  bool _shortReceipt = false;
  bool _printing = false;

  void _selectFormat(bool receipt) {
    if (_shortReceipt == receipt) return;

    setState(() {
      _shortReceipt = receipt;
      _doc = null;
      _future = _load();
    });
  }

  Future<InvoiceDoc?> _load() async {
    final orders = context.read<OrderStore>();
    final auth = context.read<AuthStore>();
    final catalog = context.read<CatalogStore>();
    final settings = context.read<SettingsStore>();

    final receipt = _shortReceipt;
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
      shortReceipt: receipt,
    );

    if (document != null && document.kind != InvoiceKind.pending) {
      try {
        await InvoiceService.saveLocal(document);
      } catch (_) {}
    }

    if (mounted && receipt == _shortReceipt) {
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
    } catch (e) {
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
    } catch (e) {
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
    } catch (e) {
      if (mounted) {
        snack(
          context,
          'Could not share the document',
          error: true,
        );
      }
    }
  }

  Widget _formatOption({
    required BuildContext context,
    required String title,
    required String subtitle,
    required IconData icon,
    required bool selected,
    required VoidCallback onTap,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final foreground = selected
        ? Colors.white
        : Theme.of(context).colorScheme.onSurface;

    final background = selected
        ? const Color(0xFFB91C1C)
        : isDark
        ? const Color(0xFF252B36)
        : Colors.white;

    final border = selected
        ? const Color(0xFF991B1B)
        : isDark
        ? Colors.white24
        : const Color(0xFFD1D5DB);

    return Expanded(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 13,
            ),
            decoration: BoxDecoration(
              color: background,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: border,
                width: selected ? 1.5 : 1,
              ),
            ),
            child: Row(
              children: [
                Icon(
                  icon,
                  color: foreground,
                  size: 23,
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: foreground,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: foreground.withValues(alpha: 0.8),
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                ),
                if (selected)
                  const Icon(
                    Icons.check_circle,
                    color: Colors.white,
                    size: 18,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final order = context.watch<OrderStore>().byId(widget.orderId);
    final kind = order == null
        ? null
        : InvoiceService.kindFor(order);

    final title = kind == InvoiceKind.pending
        ? 'Payment confirmation'
        : _shortReceipt
        ? 'Short receipt'
        : 'Invoice';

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
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: AppCard(
                child: Row(
                  children: [
                    Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        color: const Color(0xFFB91C1C).withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.receipt_long_rounded,
                        color: Color(0xFFB91C1C),
                        size: 25,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            'Order #${widget.orderId}',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            kind == InvoiceKind.pending
                                ? 'Payment has not been received. This is not a paid receipt.'
                                : kind == InvoiceKind.refunded
                                ? 'This document shows the refunded order.'
                                : 'Preview, print, save, or share your document.',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Document format selector
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: Row(
                children: [
                  _formatOption(
                    context: context,
                    title: 'A4 Invoice',
                    subtitle: 'Full document',
                    icon: Icons.description_outlined,
                    selected: !_shortReceipt,
                    onTap: () => _selectFormat(false),
                  ),
                  const SizedBox(width: 10),
                  _formatOption(
                    context: context,
                    title: 'Short Receipt',
                    subtitle: 'Compact 80mm',
                    icon: Icons.receipt_outlined,
                    selected: _shortReceipt,
                    onTap: () => _selectFormat(true),
                  ),
                ],
              ),
            ),

            // Preview and print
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
                      message: 'Please try again.',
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

                  if (document == null) {
                    return const EmptyState(
                      icon: Icons.receipt_long_outlined,
                      title: 'No document available',
                      message:
                      'A document is not available for this order or payment status.',
                    );
                  }

                  return Column(
                    children: [
                      Expanded(
                        child: PdfPreview(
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
                        ),
                      ),

                      // Clear actions below the preview
                      SafeArea(
                        top: false,
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(
                            16,
                            10,
                            16,
                            12,
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: _saveDocument,
                                  icon: const Icon(
                                    Icons.download_rounded,
                                  ),
                                  label: const Text('Save'),
                                  style: OutlinedButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 14,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                flex: 2,
                                child: ElevatedButton.icon(
                                  onPressed: _printing
                                      ? null
                                      : _printDocument,
                                  icon: _printing
                                      ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                      : const Icon(
                                    Icons.print_rounded,
                                  ),
                                  label: Text(
                                    _printing
                                        ? 'Opening...'
                                        : 'Print document',
                                  ),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor:
                                    const Color(0xFFB91C1C),
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 14,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
