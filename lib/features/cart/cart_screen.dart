
import 'package:flutter/material.dart' hide Text;
import 'package:provider/provider.dart';

import '../../core/widgets/tr_text.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/format.dart';
import '../../core/utils/l10n.dart';
import '../../core/utils/nav.dart';
import '../../core/widgets/widgets.dart';
import '../../models/order.dart';
import '../../services/cart_store.dart';
import '../../services/catalog_store.dart';
import '../checkout/checkout_screen.dart';
import '../product/product_detail_screen.dart';
import '../shell/customer_shell.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  final _code = TextEditingController();

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  void _apply(String code) {
    final err = context.read<CartStore>().applyCoupon(code);

    if (err != null) {
      snack(context, err, error: true);
    } else {
      _code.clear();
      FocusScope.of(context).unfocus();
      snack(context, 'Coupon ${code.trim().toUpperCase()} applied');
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartStore>();
    final catalog = context.watch<CatalogStore>();
    final settings = cart;
    final isDark = isDarkCtx(context);

    final coupons = catalog.coupons
        .where((c) => c.active && !c.expired)
        .toList();

    final successAccent = AppColors.foreground(
      AppColors.success,
      Theme.of(context).brightness,
    );

    final accent = AppColors.foreground(
      AppColors.primary,
      Theme.of(context).brightness,
    );

    final couponBackground = isDark
        ? const Color(0xFF302719)
        : const Color(0xFFFFF5E9);

    final couponBorder = isDark
        ? const Color(0xFF76502B)
        : const Color(0xFFFFD6A8);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          '${context.tr('Cart')}${cart.count > 0 ? ' (${cart.count})' : ''}',
        ),
        actions: [
          if (!cart.isEmpty)
            IconButton(
              tooltip: trs('Clear cart'),
              icon: const Icon(Icons.delete_outline_rounded),
              onPressed: () async {
                if (await confirm(
                  context,
                  'Clear cart?',
                  'Remove all items from your cart.',
                  action: 'Clear',
                  danger: true,
                )) {
                  cart.clear();
                }
              },
            ),
        ],
      ),
      body: ResponsiveBody(
        maxWidth: 980,
        child: cart.isEmpty
            ? EmptyState(
          icon: Icons.shopping_bag_outlined,
          title: 'Your cart is empty',
          message: 'Looks like you haven\'t added anything yet.',
          action: 'Start shopping',
          onAction: () => CustomerShell.goTo(context, 1),
        )
            : ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 30),
          children: [
            for (final item in cart.items)
              if (cart.productOf(item) case final p?)
                Dismissible(
                  key: ValueKey(item.key),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 24),
                    margin: const EdgeInsets.only(bottom: 14),
                    decoration: BoxDecoration(
                      color: AppColors.danger,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: const Icon(
                      Icons.delete_outline,
                      color: Colors.white,
                    ),
                  ),
                  onDismissed: (_) => cart.remove(item),
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 14),
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: cardColor(context),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: borderColor(context)),
                    ),
                    child: Row(
                      children: [
                        GestureDetector(
                          onTap: () => push(
                            context,
                            ProductDetailScreen(productId: p.id),
                          ),
                          child: AppImage(
                            p.image,
                            width: 92,
                            height: 92,
                            radius: BorderRadius.circular(14),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                p.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${p.brand} · ${item.colorName} · ${item.size}',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall,
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      money(p.price * item.qty),
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w900,
                                        fontSize: 16,
                                      ),
                                    ),
                                  ),
                                  QtyStepper(
                                    compact: true,
                                    qty: item.qty,
                                    onChanged: (v) {
                                      final err = cart.setQty(item, v);
                                      if (err != null) {
                                        snack(
                                          context,
                                          err,
                                          error: true,
                                        );
                                      }
                                    },
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

            const SizedBox(height: 8),

            Text(
              'Promo code',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 12),

            // Applied coupon
            if (cart.coupon != null)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: successAccent.withValues(
                    alpha: isDark ? 0.14 : 0.08,
                  ),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: successAccent.withValues(alpha: 0.45),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: successAccent.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        Icons.check_circle_rounded,
                        color: successAccent,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            cart.coupon!.code,
                            style: const TextStyle(
                              fontWeight: FontWeight.w900,
                              fontSize: 15,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            '${cart.coupon!.valueLabel} discount applied',
                            style: TextStyle(
                              color: successAccent,
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    TextButton(
                      onPressed: cart.removeCoupon,
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.danger,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 8,
                        ),
                      ),
                      child: const Text(
                        'Remove',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
              )
            else ...[
              // Coupon input
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _code,
                      textCapitalization: TextCapitalization.characters,
                      onSubmitted: _apply,
                      decoration: InputDecoration(
                        hintText: trs('Enter code'),
                        prefixIcon: Icon(
                          Icons.local_offer_outlined,
                          size: 20,
                          color: accent,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  SizedBox(
                    width: 100,
                    child: ElevatedButton(
                      onPressed: () => _apply(_code.text),
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size.fromHeight(54),
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: const Text(
                        'Apply',
                        style: TextStyle(fontWeight: FontWeight.w800),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 14),

              // Available coupon chips
              if (coupons.isNotEmpty) ...[
                Text(
                  'Available coupons',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  height: 48,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      for (final c in coupons.take(4))
                        Padding(
                          padding: const EdgeInsets.only(right: 10),
                          child: ActionChip(
                            avatar: Icon(
                              Icons.local_offer_rounded,
                              size: 16,
                              color: accent,
                            ),
                            label: Text(
                              '${c.code} · ${c.valueLabel}',
                              style: TextStyle(
                                color: isDark
                                    ? const Color(0xFFFFC078)
                                    : const Color(0xFF9A4D00),
                                fontSize: 12.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            backgroundColor: couponBackground,
                            side: BorderSide(
                              color: couponBorder,
                              width: 1,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 6,
                            ),
                            onPressed: () => _apply(c.code),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ],

            const SizedBox(height: 24),

            AppCard(
              child: Column(
                children: [
                  SummaryRow(
                    context.tr('Subtotal'),
                    money(cart.subtotal),
                  ),
                  if (cart.savings > 0)
                    SummaryRow(
                      'Sale savings (already applied)',
                      '-${money(cart.savings)}',
                      color: AppColors.success,
                    ),
                  if (cart.discount > 0)
                    SummaryRow(
                      context.tr('Discount'),
                      '-${money(cart.discount)}',
                      color: AppColors.success,
                    ),
                  SummaryRow(
                    context.tr('Delivery'),
                    cart.deliveryFee(DeliveryMethod.standard) == 0
                        ? 'Free'
                        : 'from ${money(DeliveryMethod.standard.baseFee)}',
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 8),
                    child: Divider(),
                  ),
                  SummaryRow(
                    context.tr('Total'),
                    money(cart.total(DeliveryMethod.standard)),
                    bold: true,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 18),

            PrimaryButton(
              '${context.tr('Checkout')}  ·  ${money(cart.total(DeliveryMethod.standard))}',
              accent: true,
              icon: Icons.lock_outline_rounded,
              onPressed: () => push(context, const CheckoutScreen()),
            ),

            if (settings.subtotal < 150)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Center(
                  child: Text(
                    'Add ${money(150 - settings.subtotal)} more for free standard delivery',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
