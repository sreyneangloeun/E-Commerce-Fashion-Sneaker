
import 'package:flutter/material.dart' hide Text;
import 'package:provider/provider.dart';

import '../../core/widgets/tr_text.dart';
import '../../core/utils/format.dart';
import '../../core/utils/nav.dart';
import '../../core/widgets/widgets.dart';
import '../../models/order.dart';
import '../../services/order_store.dart';
import 'admin_order_detail_screen.dart';
import '../../core/utils/l10n.dart';

class AdminOrdersScreen extends StatefulWidget {
  const AdminOrdersScreen({super.key});

  @override
  State<AdminOrdersScreen> createState() => _AdminOrdersScreenState();
}

class _AdminOrdersScreenState extends State<AdminOrdersScreen> {
  String _q = '';
  OrderStatus? _status;

  static const Color _selectedRed = Color(0xFFB91C1C);
  static const Color _selectedBorder = Color(0xFF991B1B);

  Widget _buildFilterChip({
    required BuildContext context,
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(
          label,
          style: TextStyle(
            color: selected
                ? Colors.white
                : isDark
                ? Colors.white
                : Colors.black,
            fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
          ),
        ),
        selected: selected,
        onSelected: (_) => onTap(),
        backgroundColor: isDark
            ? const Color(0xFF292929)
            : Colors.white,
        selectedColor: _selectedRed,
        side: BorderSide(
          color: selected
              ? _selectedBorder
              : const Color(0xFF64748B),
          width: selected ? 1.4 : 1,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        showCheckmark: false,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<OrderStore>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final q = _q.toLowerCase();

    final list = store.all.where((o) {
      if (_status != null && o.status != _status) return false;

      return q.isEmpty ||
          '${o.id} ${o.customerName}'.toLowerCase().contains(q);
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text('Orders (${store.all.length})'),
        centerTitle: false,
      ),
      body: ResponsiveBody(
        maxWidth: 1040,
        child: Column(
          children: [
            // ==========================================
            // SEARCH FIELD
            // ==========================================

            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 10),
              child: TextField(
                onChanged: (v) => setState(() => _q = v),
                style: TextStyle(
                  color: isDark ? Colors.white : Colors.black,
                  fontWeight: FontWeight.w500,
                ),
                cursorColor: const Color(0xFFB91C1C),
                decoration: InputDecoration(
                  hintText: trs('Search order ID or customer'),
                  hintStyle: TextStyle(
                    color: isDark
                        ? Colors.white60
                        : Colors.black54,
                  ),
                  prefixIcon: Icon(
                    Icons.search_rounded,
                    color: isDark ? Colors.white70 : Colors.black87,
                  ),
                  filled: true,
                  fillColor: isDark
                      ? const Color(0xFF292929)
                      : Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(
                      color: isDark
                          ? const Color(0xFF64748B)
                          : const Color(0xFFCBD5E1),
                    ),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(
                      color: isDark
                          ? const Color(0xFF64748B)
                          : const Color(0xFFCBD5E1),
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(
                      color: Color(0xFFB91C1C),
                      width: 1.6,
                    ),
                  ),
                ),
              ),
            ),

            // ==========================================
            // STATUS FILTERS
            // ==========================================

            SizedBox(
              height: 56 *
                  MediaQuery.textScalerOf(context)
                      .scale(1)
                      .clamp(1.0, 2.0),
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                children: [
                  _buildFilterChip(
                    context: context,
                    label: 'All (${store.all.length})',
                    selected: _status == null,
                    onTap: () {
                      setState(() => _status = null);
                    },
                  ),

                  for (final s in OrderStatus.values)
                    _buildFilterChip(
                      context: context,
                      label:
                      '${s.label} (${store.all.where((o) => o.status == s).length})',
                      selected: _status == s,
                      onTap: () {
                        setState(() {
                          _status = _status == s ? null : s;
                        });
                      },
                    ),
                ],
              ),
            ),

            // ==========================================
            // ORDER LIST
            // ==========================================

            Expanded(
              child: list.isEmpty
                  ? const EmptyState(
                icon: Icons.receipt_long_outlined,
                title: 'No orders',
                message: 'Nothing matches your filters.',
              )
                  : ListView.separated(
                padding: const EdgeInsets.fromLTRB(
                  20,
                  12,
                  20,
                  30,
                ),
                itemCount: list.length,
                separatorBuilder: (_, _) =>
                const SizedBox(height: 10),
                itemBuilder: (_, i) {
                  final o = list[i];

                  return AppCard(
                    onTap: () => push(
                      context,
                      AdminOrderDetailScreen(orderId: o.id),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // ORDER ID AND STATUS

                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                o.id,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ),
                            StatusChip(
                              o.status.label,
                              o.status.color,
                            ),
                          ],
                        ),

                        const SizedBox(height: 4),

                        // CUSTOMER AND DATE

                        Text(
                          '${o.customerName} · ${dateTime(o.createdAt)}',
                          style: Theme.of(context)
                              .textTheme
                              .bodySmall,
                        ),

                        const SizedBox(height: 12),

                        // PAYMENT AND TOTAL

                        Row(
                          children: [
                            Flexible(
                              child: StatusChip(
                                o.paymentStatus.label,
                                o.paymentStatus.color,
                              ),
                            ),

                            const SizedBox(width: 8),

                            Text(
                              '${o.itemCount} item(s)',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall,
                            ),

                            const Spacer(),

                            Text(
                              money(o.total),
                              style: const TextStyle(
                                fontWeight: FontWeight.w900,
                                fontSize: 16,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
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
