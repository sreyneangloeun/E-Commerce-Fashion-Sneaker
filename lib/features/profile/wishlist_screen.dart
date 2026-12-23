import 'package:flutter/material.dart' hide Text;

import '../../core/widgets/tr_text.dart';

import 'package:provider/provider.dart';

import '../../core/utils/l10n.dart';
import '../../core/utils/nav.dart';
import '../../core/widgets/widgets.dart';
import '../../services/cart_store.dart';
import '../product/product_card.dart';
import '../shell/customer_shell.dart';

class WishlistScreen extends StatelessWidget {
  const WishlistScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartStore>();
    final items = cart.wishlist;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          '${context.tr('Wishlist')}${items.isEmpty ? '' : ' (${items.length})'}',
        ),
        actions: [
          if (items.isNotEmpty)
            TextButton(
              onPressed: () async {
                if (await confirm(
                  context,
                  'Clear wishlist?',
                  'Remove all saved items.',
                  action: 'Clear',
                  danger: true,
                )) {
                  for (final p in items) {
                    cart.toggleWish(p.id);
                  }
                }
              },
              child: const Text('Clear'),
            ),
        ],
      ),
      body: ResponsiveBody(
        maxWidth: 1200,
        child: items.isEmpty
            ? EmptyState(
                icon: Icons.favorite_border_rounded,
                title: 'Nothing saved yet',
                message: 'Tap the heart on any product to save it for later.',
                action: 'Explore products',
                onAction: () => CustomerShell.goTo(context, 1),
              )
            : ProductGrid(
                items,
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              ),
      ),
    );
  }
}
