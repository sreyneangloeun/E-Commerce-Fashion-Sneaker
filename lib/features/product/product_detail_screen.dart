import 'package:flutter/material.dart' hide Text;

import '../../core/widgets/tr_text.dart';

import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/format.dart';
import '../../core/utils/nav.dart';
import '../../core/widgets/widgets.dart';
import '../../models/product.dart';
import '../../models/user.dart';
import '../../services/auth_store.dart';
import '../../services/cart_store.dart';
import '../../services/catalog_store.dart';
import '../shell/customer_shell.dart';
import 'product_card.dart';
import 'product_list_screen.dart';
import '../../core/utils/l10n.dart';

class ProductDetailScreen extends StatefulWidget {
  final String productId;
  const ProductDetailScreen({super.key, required this.productId});
  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  final _pc = PageController();
  int _img = 0;
  String? _size;
  String? _color;
  int _qty = 1;
  bool _sizeError = false;

  @override
  void dispose() {
    _pc.dispose();
    super.dispose();
  }

  void _openGallery(Product p) {
    showDialog(
      context: context,
      builder: (_) => Dialog.fullscreen(
        backgroundColor: Colors.black,
        child: Stack(
          children: [
            PageView.builder(
              controller: PageController(initialPage: _img),
              itemCount: p.images.length,
              itemBuilder: (_, i) => InteractiveViewer(
                minScale: 1,
                maxScale: 4,
                child: Center(
                  child: AppImage(p.images[i], fit: BoxFit.contain),
                ),
              ),
            ),
            SafeArea(
              child: Align(
                alignment: Alignment.topRight,
                child: IconButton(
                  icon: const Icon(
                    Icons.close_rounded,
                    color: Colors.white,
                    size: 28,
                  ),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  bool _validate(Product p) {
    if (_size == null && p.sizes.length > 1) {
      setState(() => _sizeError = true);
      snack(context, 'Please select a size', error: true);
      return false;
    }
    return true;
  }

  String? _add(Product p) {
    final size = _size ?? p.sizes.first;
    final color = _color ?? p.colors.first.name;
    return context.read<CartStore>().add(
      p,
      size: size,
      colorName: color,
      qty: _qty,
    );
  }

  @override
  Widget build(BuildContext context) {
    final cat = context.watch<CatalogStore>();
    final p = cat.byId(widget.productId);
    if (p == null) {
      return Scaffold(
        appBar: AppBar(),
        body: ResponsiveBody(
          maxWidth: 920,
          child: const EmptyState(
            icon: Icons.inventory_2_outlined,
            title: 'Product unavailable',
            message: 'This product was removed from the store.',
          ),
        ),
      );
    }
    final wished = context.select<CartStore, bool>((c) => c.isWished(p.id));
    final reviews = cat.reviewsOf(p.id);
    final related = cat.related(p);
    final selColor = _color ?? p.colors.first.name;

    return Scaffold(
      body: ResponsiveBody(
        maxWidth: 1120,
        child: CustomScrollView(
          slivers: [
            SliverAppBar(
              pinned: true,
              expandedHeight: MediaQuery.sizeOf(context).width >= 900
                  ? 480
                  : MediaQuery.sizeOf(context).width.clamp(320, 520),
              backgroundColor: Theme.of(context).scaffoldBackgroundColor,
              leading: _circleBtn(
                context,
                Icons.arrow_back_rounded,
                () => Navigator.pop(context),
              ),
              actions: [
                _circleBtn(
                  context,
                  wished
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  () {
                    final added = context.read<CartStore>().toggleWish(p.id);
                    snack(
                      context,
                      added ? 'Saved to wishlist' : 'Removed from wishlist',
                    );
                  },
                  color: wished
                      ? AppColors.foreground(
                          AppColors.primary,
                          Theme.of(context).brightness,
                        )
                      : null,
                ),
                const SizedBox(width: 8),
              ],
              flexibleSpace: FlexibleSpaceBar(
                background: Stack(
                  children: [
                    PageView.builder(
                      controller: _pc,
                      itemCount: p.images.length,
                      onPageChanged: (i) => setState(() => _img = i),
                      itemBuilder: (_, i) => GestureDetector(
                        onTap: () => _openGallery(p),
                        child: i == 0
                            ? Hero(
                                tag: 'product-${p.id}',
                                child: AppImage(p.images[i]),
                              )
                            : AppImage(p.images[i]),
                      ),
                    ),
                    if (p.images.length > 1)
                      Positioned(
                        bottom: 14,
                        left: 0,
                        right: 0,
                        child: Center(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.black54,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                for (var i = 0; i < p.images.length; i++)
                                  AnimatedContainer(
                                    duration: const Duration(milliseconds: 200),
                                    margin: const EdgeInsets.symmetric(
                                      horizontal: 3,
                                    ),
                                    width: i == _img ? 22 : 7,
                                    height: 7,
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  20,
                  18,
                  20,
                  (MediaQuery.sizeOf(context).width < 400 ? 210 : 130) +
                      MediaQuery.paddingOf(context).bottom,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (p.images.length > 1)
                      SizedBox(
                        height: 64,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: p.images.length,
                          separatorBuilder: (_, _) => const SizedBox(width: 10),
                          itemBuilder: (_, i) => GestureDetector(
                            onTap: () => _pc.animateToPage(
                              i,
                              duration: const Duration(milliseconds: 300),
                              curve: Curves.easeOut,
                            ),
                            child: Container(
                              width: 64,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: i == _img
                                      ? AppColors.foreground(
                                          AppColors.primary,
                                          Theme.of(context).brightness,
                                        )
                                      : borderColor(context),
                                  width: i == _img ? 2 : 1,
                                ),
                              ),
                              padding: const EdgeInsets.all(2),
                              child: AppImage(
                                p.images[i],
                                radius: BorderRadius.circular(11),
                              ),
                            ),
                          ),
                        ),
                      ),
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        GestureDetector(
                          onTap: () => push(
                            context,
                            ProductListScreen(title: p.brand, brand: p.brand),
                          ),
                          child: Text(
                            p.brand.toUpperCase(),
                            style: TextStyle(
                              color: AppColors.foreground(
                                AppColors.primary,
                                Theme.of(context).brightness,
                              ),
                              fontWeight: FontWeight.w900,
                              letterSpacing: 1.5,
                              fontSize: 12,
                            ),
                          ),
                        ),
                        const Spacer(),
                        if (!p.inStock)
                          const StatusChip('Out of stock', AppColors.danger)
                        else if (p.lowStock)
                          StatusChip('Only ${p.stock} left', AppColors.warning)
                        else
                          const StatusChip('In stock', AppColors.success),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      p.name,
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        RatingStars(p.rating, size: 17, count: p.reviewCount),
                        const Spacer(),
                        Text(
                          'SKU ${p.sku}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Price(p.price, original: p.originalPrice, size: 26),
                        const SizedBox(width: 10),
                        if (p.onSale) Pill('SAVE ${p.discountPercent}%'),
                      ],
                    ),
                    const SizedBox(height: 26),
                    Text(
                      'Color: $selColor',
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onSurface,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 12,
                      children: [
                        for (final c in p.colors)
                          GestureDetector(
                            onTap: () => setState(() => _color = c.name),
                            child: Container(
                              width: 44,
                              height: 44,
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: selColor == c.name
                                      ? AppColors.foreground(
                                          AppColors.primary,
                                          Theme.of(context).brightness,
                                        )
                                      : borderColor(context),
                                  width: selColor == c.name ? 2.2 : 1,
                                ),
                              ),
                              child: Container(
                                decoration: BoxDecoration(
                                  color: c.color,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: c.color.computeLuminance() > 0.5
                                        ? Colors.black54
                                        : Colors.white70,
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 26),
                    Row(
                      children: [
                        Text(
                          'Size${_size == null ? '' : ': $_size'}',
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.onSurface,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        if (_sizeError)
                          Text(
                            '  · select a size',
                            style: TextStyle(
                              color: AppColors.foreground(
                                AppColors.danger,
                                Theme.of(context).brightness,
                              ),
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        for (final s in p.sizes)
                          GestureDetector(
                            onTap: () => setState(() {
                              _size = s;
                              _sizeError = false;
                            }),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 150),
                              constraints: const BoxConstraints(
                                minWidth: 56,
                                minHeight: 48,
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 13,
                              ),
                              decoration: BoxDecoration(
                                color: _size == s
                                    ? AppColors.primary
                                    : Colors.white,
                                borderRadius: BorderRadius.circular(15),
                                border: Border.all(
                                  color: _size == s
                                      ? AppColors.primary
                                      : (_sizeError
                                            ? AppColors.foreground(
                                                AppColors.danger,
                                                Theme.of(context).brightness,
                                              )
                                            : const Color(0xFF9CA3AF)),
                                ),
                              ),
                              child: Text(
                                s,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: _size == s
                                      ? Colors.white
                                      : const Color(0xFF1F2937),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 28),
                    Text(
                      'Description',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      p.description,
                      style: Theme.of(context).textTheme.bodyMedium
                          ?.copyWith(height: 1.55),
                    ),
                    const SizedBox(height: 22),
                    AppCard(
                      child: Column(
                        children: [
                          _info(
                            Icons.local_shipping_outlined,
                            'Free standard delivery on orders over \$150',
                          ),
                          const SizedBox(height: 12),
                          _info(Icons.replay_rounded, '30-day easy returns'),
                          const SizedBox(height: 12),
                          _info(
                            Icons.verified_outlined,
                            '100% authentic products',
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 30),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Reviews (${p.reviewCount})',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                        ),
                        TextButton.icon(
                          onPressed: () => _writeReview(context, p),
                          icon: const Icon(Icons.edit_outlined, size: 17),
                          label: const Text('Write review'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Text(
                          p.rating.toStringAsFixed(1),
                          style: const TextStyle(
                            fontSize: 42,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            RatingStars(p.rating, size: 20, showValue: false),
                            const SizedBox(height: 4),
                            Text(
                              'Based on ${p.reviewCount} ratings',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    if (reviews.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 20),
                        child: Text(
                          'No written reviews yet. Be the first!',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ),
                    for (final r in reviews)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: AppCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  AvatarCircle(
                                    r.userName.substring(0, 1),
                                    size: 34,
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      r.userName,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                  Text(
                                    timeAgo(r.date),
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodySmall,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              RatingStars(r.rating, size: 15, showValue: false),
                              const SizedBox(height: 6),
                              Text(r.comment),
                            ],
                          ),
                        ),
                      ),
                    if (related.isNotEmpty) ...[
                      const SizedBox(height: 18),
                      Text(
                        'You may also like',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 14),
                      SizedBox(
                        height:
                            160 +
                            140 *
                                MediaQuery.textScalerOf(context)
                                    .scale(1)
                                    .clamp(1.0, 2.0),
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          clipBehavior: Clip.none,
                          itemCount: related.length,
                          separatorBuilder: (_, _) => const SizedBox(width: 14),
                          itemBuilder: (_, i) =>
                              ProductCard(related[i], width: 160),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomSheet: Container(
        padding: EdgeInsets.fromLTRB(
          20,
          12,
          20,
          12 + MediaQuery.paddingOf(context).bottom,
        ),
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
          border: Border(top: BorderSide(color: borderColor(context))),
        ),
        child: LayoutBuilder(
          builder: (context, constraints) => OverflowBar(
            spacing: 14,
            overflowSpacing: 12,
            alignment: MainAxisAlignment.spaceBetween,
            children: [
              QtyStepper(
                qty: _qty,
                onChanged: (v) => setState(
                  () => _qty = v.clamp(1, p.stock < 1 ? 1 : p.stock),
                ),
              ),
              SizedBox(
                width: constraints.maxWidth < 360
                    ? constraints.maxWidth
                    : constraints.maxWidth - 150,
                child: PrimaryButton(
                  p.inStock
                      ? 'Add to cart  ·  ${money(p.price * _qty)}'
                      : 'Out of stock',
                  icon: Icons.shopping_bag_outlined,
                  accent: true,
                  onPressed: !p.inStock
                      ? null
                      : () {
                          if (!_validate(p)) return;
                          final err = _add(p);
                          if (err != null) {
                            snack(context, err, error: true);
                            return;
                          }
                          ScaffoldMessenger.of(context).hideCurrentSnackBar();
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: const Text('Added to cart'),
                              action: SnackBarAction(
                                label: 'VIEW CART',
                                textColor:
                                    Theme.of(context).brightness ==
                                        Brightness.dark
                                    ? AppColors.primary
                                    : Colors.white,
                                onPressed: () => CustomerShell.goTo(context, 3),
                              ),
                            ),
                          );
                        },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _info(IconData i, String t) => Row(
    children: [
      Icon(
        i,
        size: 20,
        color: AppColors.foreground(
          AppColors.primary,
          Theme.of(context).brightness,
        ),
      ),
      const SizedBox(width: 12),
      Expanded(
        child: Text(
          t,
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13.5),
        ),
      ),
    ],
  );

  Widget _circleBtn(
    BuildContext c,
    IconData i,
    VoidCallback f, {
    Color? color,
  }) => Padding(
    padding: const EdgeInsets.all(5),
    child: Material(
      color: isDarkCtx(c) ? AppColors.darkCard : Colors.white,
      shape: const CircleBorder(),
      child: InkWell(
        onTap: f,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: 44,
          height: 44,
          child: Icon(
            i,
            size: 21,
            color: color ?? Theme.of(c).colorScheme.onSurface,
          ),
        ),
      ),
    ),
  );

  void _writeReview(BuildContext context, Product p) {
    final user = context.read<AuthStore>().current;
    if (user == null) return;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) =>
          _WriteReviewSheet(product: p, user: user, pageContext: context),
    );
  }
}

class _WriteReviewSheet extends StatefulWidget {
  final Product product;
  final AppUser user;
  final BuildContext pageContext;

  const _WriteReviewSheet({
    required this.product,
    required this.user,
    required this.pageContext,
  });

  @override
  State<_WriteReviewSheet> createState() => _WriteReviewSheetState();
}

class _WriteReviewSheetState extends State<_WriteReviewSheet> {
  final _controller = TextEditingController();
  double _rating = 5;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final comment = _controller.text.trim();
    if (comment.length < 5) {
      snack(context, 'Please write a short comment', error: true);
      return;
    }

    context.read<CatalogStore>().addReview(
      Review(
        id: 'r-${DateTime.now().microsecondsSinceEpoch}',
        productId: widget.product.id,
        userName: widget.user.name,
        rating: _rating,
        comment: comment,
        date: DateTime.now(),
      ),
    );
    FocusScope.of(context).unfocus();
    Navigator.of(widget.pageContext).pop();
    snack(widget.pageContext, 'Thanks for your review!');
  }

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
    child: Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Review ${widget.product.name}',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              for (var i = 1; i <= 5; i++)
                IconButton(
                  onPressed: () => setState(() => _rating = i.toDouble()),
                  icon: Icon(
                    i <= _rating
                        ? Icons.star_rounded
                        : Icons.star_outline_rounded,
                    color: AppColors.foreground(
                      AppColors.primary,
                      Theme.of(context).brightness,
                    ),
                    size: 36,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _controller,
            maxLines: 4,
            decoration: InputDecoration(
              hintText: trs('Share your experience with this product…'),
            ),
          ),
          const SizedBox(height: 16),
          PrimaryButton('Submit review', onPressed: _submit),
        ],
      ),
    ),
  );
}
