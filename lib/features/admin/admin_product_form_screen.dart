import 'package:flutter/material.dart' hide Text;

import '../../core/widgets/tr_text.dart';

import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/nav.dart';
import '../../core/widgets/widgets.dart';
import '../../data/mock_data.dart';
import '../../models/product.dart';
import '../../services/catalog_store.dart';
import '../../core/utils/l10n.dart';

class AdminProductFormScreen extends StatefulWidget {
  final Product? existing;
  const AdminProductFormScreen({super.key, this.existing});
  @override
  State<AdminProductFormScreen> createState() => _AdminProductFormScreenState();
}

class _AdminProductFormScreenState extends State<AdminProductFormScreen> {
  final _form = GlobalKey<FormState>();
  late final Product? e = widget.existing;
  late final _name = TextEditingController(text: e?.name);
  late final _desc = TextEditingController(text: e?.description);
  late final _sku = TextEditingController(text: e?.sku);
  late final _price = TextEditingController(text: e?.price.toStringAsFixed(2));
  late final _orig = TextEditingController(
    text: e?.originalPrice?.toStringAsFixed(2),
  );
  late final _stock = TextEditingController(text: e?.stock.toString());
  String? _brand;
  String? _category;
  late final List<String> _images = [...?e?.images];
  late final Set<String> _sizes = {...?e?.sizes};
  late final List<ProductColor> _colors = [...?e?.colors];
  late bool _featured = e?.featured ?? false;
  late bool _isNew = e?.isNew ?? false;
  late bool _active = e?.active ?? true;
  bool _submitted = false;

  static const _sizePresets = {
    'Shoes': MockData.shoeSizes,
    'Heels': MockData.heelSizes,
    'Apparel': MockData.apparelSizes,
    'Denim': MockData.denimSizes,
    'One size': MockData.oneSize,
  };
  static const _colorPresets = [
    ProductColor('Black', 0xFF111111),
    ProductColor('White', 0xFFF5F5F5),
    ProductColor('Orange', 0xFFFF5A1F),
    ProductColor('Grey', 0xFF9A9AA0),
    ProductColor('Navy', 0xFF1E2A44),
    ProductColor('Olive', 0xFF6B7050),
    ProductColor('Red', 0xFFC8262B),
    ProductColor('Blue', 0xFF2F6BFF),
    ProductColor('Sand', 0xFFD9C7A3),
    ProductColor('Pink', 0xFFF2A7B8),
    ProductColor('Burgundy', 0xFF6B1F2B),
    ProductColor('Green', 0xFF2E8B57),
  ];

  @override
  void initState() {
    super.initState();
    final cat = context.read<CatalogStore>();
    _brand = cat.allBrands.any((b) => b.name == e?.brand) ? e?.brand : null;
    _category = cat.categoryById(e?.categoryId ?? '') != null
        ? e?.categoryId
        : null;
  }

  @override
  void dispose() {
    for (final c in [_name, _desc, _sku, _price, _orig, _stock]) {
      c.dispose();
    }
    super.dispose();
  }

  void _save() {
    setState(() => _submitted = true);
    final ok = _form.currentState!.validate();
    if (!ok ||
        _brand == null ||
        _category == null ||
        _images.isEmpty ||
        _sizes.isEmpty ||
        _colors.isEmpty) {
      snack(context, 'Please complete the highlighted fields', error: true);
      return;
    }
    final cat = context.read<CatalogStore>();
    final price = double.parse(_price.text);
    final origText = _orig.text.trim();
    final orig = origText.isEmpty ? null : double.parse(origText);
    final sizesOrdered = _sizes.toList()
      ..sort((a, b) {
        final na = double.tryParse(a), nb = double.tryParse(b);
        if (na != null && nb != null) return na.compareTo(nb);
        const order = ['XS', 'S', 'M', 'L', 'XL', 'XXL'];
        return order.indexOf(a).compareTo(order.indexOf(b));
      });
    final base =
        e ??
        Product(
          id: cat.nextProductId(),
          name: '',
          brand: '',
          description: '',
          categoryId: '',
          sku: '',
          images: const [],
          price: 0,
          sizes: const [],
          colors: const [],
          stock: 0,
          createdAt: DateTime.now(),
        );
    final saved = base.copyWith(
      name: _name.text.trim(),
      brand: _brand,
      description: _desc.text.trim(),
      categoryId: _category,
      sku: _sku.text.trim().toUpperCase(),
      images: _images,
      price: price,
      originalPrice: orig,
      clearOriginalPrice: orig == null,
      sizes: sizesOrdered,
      colors: _colors,
      stock: int.parse(_stock.text),
      featured: _featured,
      isNew: _isNew,
      active: _active,
    );
    cat.saveProduct(saved);
    Navigator.pop(context);
    snack(context, e == null ? 'Product added' : 'Product updated');
  }

  Future<void> _addImageUrl() async {
    final c = TextEditingController();
    final url = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add image URL'),
        content: TextField(
          controller: c,
          autofocus: true,
          keyboardType: TextInputType.url,
          decoration: InputDecoration(hintText: trs('https://…')),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              final v = c.text.trim();
              if (!v.startsWith('http://') && !v.startsWith('https://')) return;
              Navigator.pop(ctx, v);
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
    c.dispose();
    if (url != null) setState(() => _images.add(url));
  }

  void _pickSample() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.8,
        builder: (_, sc) => Column(
          children: [
            const Padding(
              padding: EdgeInsets.only(bottom: 10),
              child: Text(
                'Image library',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
              ),
            ),
            Expanded(
              child: GridView.builder(
                controller: sc,
                padding: const EdgeInsets.all(16),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                ),
                itemCount: 35,
                itemBuilder: (_, i) {
                  final url = MockData.photo(i);
                  final used = _images.contains(url);
                  return GestureDetector(
                    onTap: () {
                      setState(
                        () => used ? _images.remove(url) : _images.add(url),
                      );
                      Navigator.pop(ctx);
                    },
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        AppImage(
                          MockData.photo(i, w: 300),
                          radius: BorderRadius.circular(12),
                        ),
                        if (used)
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.black45,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Icons.check_circle,
                              color: Colors.white,
                              size: 32,
                            ),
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

  Future<void> _addColor() async {
    final nameC = TextEditingController();
    var hex = 0xFF888888;
    final c = await showDialog<ProductColor>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          title: const Text('Custom color'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameC,
                decoration: InputDecoration(hintText: trs('Color name')),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final v in [
                    0xFF2E8B57,
                    0xFFE6C229,
                    0xFF7B2CBF,
                    0xFF00A6A6,
                    0xFFB5651D,
                    0xFF888888,
                    0xFFFF8FA3,
                    0xFF0B3D91,
                  ])
                    GestureDetector(
                      onTap: () => setS(() => hex = v),
                      child: Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: Color(v),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: hex == v
                                ? AppColors.foreground(
                                    AppColors.primary,
                                    Theme.of(ctx).brightness,
                                  )
                                : Colors.transparent,
                            width: 3,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                if (nameC.text.trim().isEmpty) return;
                Navigator.pop(ctx, ProductColor(nameC.text.trim(), hex));
              },
              child: const Text('Add'),
            ),
          ],
        ),
      ),
    );
    nameC.dispose();
    if (c != null && !_colors.any((x) => x.name == c.name)) {
      setState(() => _colors.add(c));
    }
  }

  Widget _label(String t, {bool error = false}) => Padding(
    padding: const EdgeInsets.fromLTRB(0, 24, 0, 10),
    child: Text(
      t,
      style: TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w900,
        color: error
            ? AppColors.foreground(
                AppColors.danger,
                Theme.of(context).brightness,
              )
            : null,
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final cat = context.watch<CatalogStore>();
    final numFmt = [FilteringTextInputFormatter.allow(RegExp(r'[\d.]'))];
    final successColor = AppColors.foreground(
      AppColors.success,
      Theme.of(context).brightness,
    );
    return Scaffold(
      appBar: AppBar(title: Text(e == null ? 'Add product' : 'Edit product')),
      body: ResponsiveBody(
        maxWidth: 1040,
        child: Form(
          key: _form,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 40),
            children: [
              _label('Images', error: _submitted && _images.isEmpty),
              SizedBox(
                height: 104,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    for (var i = 0; i < _images.length; i++)
                      Container(
                        width: 104,
                        margin: const EdgeInsets.only(right: 10),
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            AppImage(
                              _images[i],
                              radius: BorderRadius.circular(14),
                            ),
                            if (i == 0)
                              const Positioned(
                                left: 6,
                                top: 6,
                                child: Pill('MAIN'),
                              ),
                            Positioned(
                              right: 2,
                              top: 2,
                              child: GestureDetector(
                                onTap: () =>
                                    setState(() => _images.removeAt(i)),
                                child: const CircleAvatar(
                                  radius: 12,
                                  backgroundColor: Colors.black54,
                                  child: Icon(
                                    Icons.close,
                                    size: 14,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                            if (i > 0)
                              Positioned(
                                left: 2,
                                bottom: 2,
                                child: GestureDetector(
                                  onTap: () => setState(
                                    () =>
                                        _images.insert(0, _images.removeAt(i)),
                                  ),
                                  child: const CircleAvatar(
                                    radius: 12,
                                    backgroundColor: Colors.black54,
                                    child: Icon(
                                      Icons.star_rounded,
                                      size: 14,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    _addBox(
                      Icons.photo_library_outlined,
                      'Library',
                      _pickSample,
                    ),
                    _addBox(Icons.link_rounded, 'URL', _addImageUrl),
                  ],
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'The first image is the main photo. Tap ★ to make an image the main one.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              _label('Basic information'),
              AppTextField(
                controller: _name,
                label: 'Product name',
                validator: (v) =>
                    (v ?? '').trim().length < 3 ? 'Enter a product name' : null,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: _brand,
                decoration: InputDecoration(labelText: trs('Brand')),
                items: [
                  for (final b in cat.allBrands)
                    DropdownMenuItem(value: b.name, child: Text(b.name)),
                ],
                onChanged: (v) => setState(() => _brand = v),
                validator: (v) => v == null ? 'Select a brand' : null,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: _category,
                decoration: InputDecoration(labelText: trs('Category')),
                items: [
                  for (final c in cat.allCategories)
                    DropdownMenuItem(value: c.id, child: Text(c.name)),
                ],
                onChanged: (v) => setState(() => _category = v),
                validator: (v) => v == null ? 'Select a category' : null,
              ),
              const SizedBox(height: 16),
              AppTextField(
                controller: _sku,
                label: 'SKU',
                hint: 'NIK-SNE-1001',
                validator: (v) {
                  final s = (v ?? '').trim().toUpperCase();
                  if (s.isEmpty) return 'Enter a SKU';
                  final dup = cat.allProducts.any(
                    (p) => p.sku.toUpperCase() == s && p.id != e?.id,
                  );
                  return dup ? 'This SKU is already used' : null;
                },
              ),
              const SizedBox(height: 16),
              AppTextField(
                controller: _desc,
                label: 'Description',
                maxLines: 4,
                validator: (v) => (v ?? '').trim().length < 10
                    ? 'Describe the product (10+ characters)'
                    : null,
              ),
              _label('Pricing & stock'),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: AppTextField(
                      controller: _price,
                      label: 'Sale price (\$)',
                      keyboard: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      formatters: numFmt,
                      onChanged: (_) => setState(() {}),
                      validator: (v) {
                        final n = double.tryParse(v ?? '');
                        return n == null || n <= 0
                            ? 'Enter a valid price'
                            : null;
                      },
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: AppTextField(
                      controller: _orig,
                      label: 'Original price (\$)',
                      hint: 'Optional',
                      keyboard: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      formatters: numFmt,
                      onChanged: (_) => setState(() {}),
                      validator: (v) {
                        if ((v ?? '').trim().isEmpty) return null;
                        final n = double.tryParse(v!);
                        final p = double.tryParse(_price.text);
                        if (n == null) return 'Invalid';
                        if (p != null && n <= p) {
                          return 'Must exceed sale price';
                        }
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              Builder(
                builder: (_) {
                  final p = double.tryParse(_price.text);
                  final o = double.tryParse(_orig.text);
                  if (p == null || o == null || o <= p) {
                    return const SizedBox.shrink();
                  }
                  return Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      'Discount: ${(((o - p) / o) * 100).round()}% off',
                      style: TextStyle(
                        color: successColor,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 16),
              AppTextField(
                controller: _stock,
                label: 'Stock quantity',
                keyboard: TextInputType.number,
                formatters: [FilteringTextInputFormatter.digitsOnly],
                validator: (v) => int.tryParse(v ?? '') == null
                    ? 'Enter stock quantity'
                    : null,
              ),
              _label('Sizes', error: _submitted && _sizes.isEmpty),
              Wrap(
                spacing: 8,
                children: [
                  for (final e in _sizePresets.entries)
                    ActionChip(
                      label: Text('+ ${e.key}'),
                      onPressed: () => setState(() => _sizes.addAll(e.value)),
                    ),
                ],
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final s in _sizes.toList()..sort())
                    InputChip(
                      label: Text(s),
                      onDeleted: () => setState(() => _sizes.remove(s)),
                    ),
                  ActionChip(
                    avatar: const Icon(Icons.add, size: 16),
                    label: const Text('Custom'),
                    onPressed: () async {
                      final c = TextEditingController();
                      final v = await showDialog<String>(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          title: const Text('Add size'),
                          content: TextField(
                            controller: c,
                            autofocus: true,
                            decoration: InputDecoration(
                              hintText: trs('e.g. 46'),
                            ),
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(ctx),
                              child: const Text('Cancel'),
                            ),
                            TextButton(
                              onPressed: () =>
                                  Navigator.pop(ctx, c.text.trim()),
                              child: const Text('Add'),
                            ),
                          ],
                        ),
                      );
                      c.dispose();
                      if (v != null && v.isNotEmpty) {
                        setState(() => _sizes.add(v));
                      }
                    },
                  ),
                ],
              ),
              _label('Colors', error: _submitted && _colors.isEmpty),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  for (final c in {..._colorPresets, ..._colors})
                    GestureDetector(
                      onTap: () => setState(() {
                        final i = _colors.indexWhere((x) => x.name == c.name);
                        i >= 0 ? _colors.removeAt(i) : _colors.add(c);
                      }),
                      child: Tooltip(
                        message: c.name,
                        child: Container(
                          width: 42,
                          height: 42,
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: _colors.any((x) => x.name == c.name)
                                  ? AppColors.foreground(
                                      AppColors.primary,
                                      Theme.of(context).brightness,
                                    )
                                  : borderColor(context),
                              width: _colors.any((x) => x.name == c.name)
                                  ? 2.4
                                  : 1,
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
                            child: _colors.any((x) => x.name == c.name)
                                ? Icon(
                                    Icons.check,
                                    size: 16,
                                    color: c.color.computeLuminance() > 0.5
                                        ? Colors.black
                                        : Colors.white,
                                  )
                                : null,
                          ),
                        ),
                      ),
                    ),
                  ActionChip(
                    avatar: const Icon(Icons.add, size: 16),
                    label: const Text('Custom'),
                    onPressed: _addColor,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                'Selected: ${_colors.map((c) => c.name).join(', ')}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              _label('Visibility'),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text(
                  'Featured product',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                subtitle: const Text('Shown in the Featured section'),
                value: _featured,
                onChanged: (v) => setState(() => _featured = v),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text(
                  'New arrival',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                value: _isNew,
                onChanged: (v) => setState(() => _isNew = v),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text(
                  'Active',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                subtitle: const Text(
                  'Inactive products are hidden from customers',
                ),
                value: _active,
                onChanged: (v) => setState(() => _active = v),
              ),
              const SizedBox(height: 20),
              PrimaryButton(
                e == null ? 'Add product' : 'Save changes',
                accent: true,
                onPressed: _save,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _addBox(IconData i, String l, VoidCallback f) {
    final accent = AppColors.foreground(
      AppColors.primary,
      Theme.of(context).brightness,
    );
    final background = isDarkCtx(context)
        ? const Color(0xFF491B22)
        : AppColors.orangeSoft;
    return GestureDetector(
      onTap: f,
      child: Container(
        width: 104,
        margin: const EdgeInsets.only(right: 10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: accent, width: 1.5),
          color: background,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(i, color: accent),
            const SizedBox(height: 4),
            Text(
              l,
              style: TextStyle(
                color: accent,
                fontWeight: FontWeight.w800,
                fontSize: 12.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
