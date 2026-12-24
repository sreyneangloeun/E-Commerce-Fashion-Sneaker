import 'package:flutter/material.dart' hide Text;
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/widgets/tr_text.dart';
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

  bool get _isDark => Theme.of(context).brightness == Brightness.dark;

  Color get _inputTextColor => _isDark ? Colors.white : Colors.black;

  Color get _hintColor => _isDark ? Colors.white54 : Colors.grey.shade500;

  Color get _chipBackground => _isDark ? const Color(0xFF292929) : Colors.white;

  Color get _chipTextColor => _isDark ? Colors.white : Colors.black;

  Color get _selectedChipColor => AppColors.primary;

  InputDecoration _dropdownDecoration(String label) {
    return InputDecoration(
      labelText: trs(label),
      labelStyle: TextStyle(color: _hintColor),
      hintStyle: TextStyle(color: _hintColor),
    );
  }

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
        final na = double.tryParse(a);
        final nb = double.tryParse(b);

        if (na != null && nb != null) {
          return na.compareTo(nb);
        }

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
          style: TextStyle(color: _inputTextColor),
          decoration: InputDecoration(
            hintText: trs('e.g. https://example.com/image.jpg'),
            hintStyle: TextStyle(color: _hintColor),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              final v = c.text.trim();

              if (!v.startsWith('http://') && !v.startsWith('https://')) {
                return;
              }

              Navigator.pop(ctx, v);
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );

    c.dispose();

    if (url != null) {
      setState(() => _images.add(url));
    }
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
                      setState(() {
                        used ? _images.remove(url) : _images.add(url);
                      });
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
    final existingNames = {
      ..._colorPresets,
      ..._colors,
    }.map((color) => color.name.trim().toLowerCase()).toSet();
    final c = await showDialog<ProductColor>(
      context: context,
      builder: (_) => _CustomColorDialog(existingNames: existingNames),
    );

    if (!mounted || c == null) return;
    if (_colors.any(
      (color) => color.name.trim().toLowerCase() == c.name.toLowerCase(),
    )) {
      snack(context, 'This color is already added', error: true);
      return;
    }
    setState(() => _colors.add(c));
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
            : _isDark
            ? Colors.white
            : Colors.black87,
      ),
    ),
  );

  Widget _customChip({required String label, required VoidCallback onPressed}) {
    return ActionChip(
      backgroundColor: _chipBackground,
      side: BorderSide(color: borderColor(context)),
      avatar: Icon(Icons.add, size: 16, color: _chipTextColor),
      label: Text(
        label,
        style: TextStyle(color: _chipTextColor, fontWeight: FontWeight.w600),
      ),
      onPressed: onPressed,
    );
  }

  Widget _sizeChip(String size) {
    final selected = _sizes.contains(size);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () {
          setState(() {
            if (selected) {
              _sizes.remove(size);
            } else {
              _sizes.add(size);
            }
          });
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 140),
          constraints: const BoxConstraints(minWidth: 72, minHeight: 48),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: selected ? _selectedChipColor : Colors.white,
            border: Border.all(
              color: selected ? _selectedChipColor : const Color(0xFF9CA3AF),
            ),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Center(
            child: Text(
              size,
              maxLines: 1,
              softWrap: false,
              style: TextStyle(
                color: selected ? Colors.white : const Color(0xFF1F2937),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _addCustomSize() async {
    final existingSizes = {
      ..._sizes,
      ..._sizePresets.values.expand((sizes) => sizes),
    };
    final size = await showDialog<String>(
      context: context,
      builder: (_) => _CustomSizeDialog(existingSizes: existingSizes),
    );

    if (!mounted || size == null) return;
    if (_sizes.any(
      (existing) => existing.trim().toLowerCase() == size.toLowerCase(),
    )) {
      snack(context, 'This size is already added', error: true);
      return;
    }

    setState(() => _sizes.add(size));
  }

  @override
  Widget build(BuildContext context) {
    final cat = context.watch<CatalogStore>();

    final numFmt = [FilteringTextInputFormatter.allow(RegExp(r'[\d.]'))];

    final successColor = AppColors.foreground(
      AppColors.success,
      Theme.of(context).brightness,
    );

    final formTheme = Theme.of(context).copyWith(
      textTheme: Theme.of(context).textTheme
          .apply(bodyColor: _inputTextColor, displayColor: _inputTextColor),
      inputDecorationTheme: Theme.of(context).inputDecorationTheme.copyWith(
        hintStyle: TextStyle(color: _hintColor),
        labelStyle: TextStyle(color: _hintColor),
      ),
    );

    return Scaffold(
      appBar: AppBar(title: Text(e == null ? 'Add product' : 'Edit product')),
      body: ResponsiveBody(
        maxWidth: 1040,
        child: Theme(
          data: formTheme,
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
                                      () => _images.insert(
                                        0,
                                        _images.removeAt(i),
                                      ),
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
                  hint: 'e.g. Nike Air Max 270',
                  validator: (v) => (v ?? '').trim().length < 3
                      ? 'Enter a product name'
                      : null,
                ),

                const SizedBox(height: 16),

                DropdownButtonFormField<String>(
                  initialValue: _brand,
                  decoration: _dropdownDecoration('Brand'),
                  style: TextStyle(color: _inputTextColor),
                  dropdownColor: Theme.of(context).cardColor,
                  items: [
                    for (final b in cat.allBrands)
                      DropdownMenuItem(
                        value: b.name,
                        child: Text(
                          b.name,
                          style: TextStyle(color: _inputTextColor),
                        ),
                      ),
                  ],
                  onChanged: (v) => setState(() => _brand = v),
                  validator: (v) => v == null ? 'Select a brand' : null,
                ),

                const SizedBox(height: 16),

                DropdownButtonFormField<String>(
                  initialValue: _category,
                  decoration: _dropdownDecoration('Category'),
                  style: TextStyle(color: _inputTextColor),
                  dropdownColor: Theme.of(context).cardColor,
                  items: [
                    for (final c in cat.allCategories)
                      DropdownMenuItem(
                        value: c.id,
                        child: Text(
                          c.name,
                          style: TextStyle(color: _inputTextColor),
                        ),
                      ),
                  ],
                  onChanged: (v) => setState(() => _category = v),
                  validator: (v) => v == null ? 'Select a category' : null,
                ),

                const SizedBox(height: 16),

                AppTextField(
                  controller: _sku,
                  label: 'SKU',
                  hint: 'e.g. NIK-SNE-1001',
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
                  hint: 'e.g. Comfortable running shoes with a lightweight design.',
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
                        hint: 'e.g. 89.99',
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
                        hint: 'e.g. 120.00 (optional)',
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
                  hint: 'e.g. 50',
                  keyboard: TextInputType.number,
                  formatters: [FilteringTextInputFormatter.digitsOnly],
                  validator: (v) => int.tryParse(v ?? '') == null
                      ? 'Enter stock quantity'
                      : null,
                ),

                _label('Sizes', error: _submitted && _sizes.isEmpty),

                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final preset in _sizePresets.entries)
                      _customChip(
                        label: preset.key,
                        onPressed: () {
                          setState(() {
                            _sizes.addAll(preset.value);
                          });
                        },
                      ),
                  ],
                ),

                const SizedBox(height: 10),

                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final s in _sizes.toList()..sort()) _sizeChip(s),
                    _customChip(label: 'Custom', onPressed: _addCustomSize),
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
                    _customChip(label: 'Custom', onPressed: _addColor),
                  ],
                ),

                const SizedBox(height: 12),

                Text(
                  'Selected: ${_colors.map((c) => c.name).join(', ')}',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: _isDark ? Colors.white70 : Colors.black54,
                  ),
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

class _CustomSizeDialog extends StatefulWidget {
  final Set<String> existingSizes;

  const _CustomSizeDialog({required this.existingSizes});

  @override
  State<_CustomSizeDialog> createState() => _CustomSizeDialogState();
}

class _CustomSizeDialogState extends State<_CustomSizeDialog> {
  final _sizeController = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _sizeController.dispose();
    super.dispose();
  }

  void _submit() {
    final size = _sizeController.text.trim();
    if (size.isEmpty) {
      setState(() => _error = 'Enter a size.');
      return;
    }
    if (widget.existingSizes.any(
      (existing) => existing.trim().toLowerCase() == size.toLowerCase(),
    )) {
      setState(() => _error = 'This size is already added.');
      return;
    }

    Navigator.pop(context, size);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AlertDialog(
      title: const Text('Add size'),
      content: TextField(
        controller: _sizeController,
        autofocus: true,
        style: TextStyle(color: isDark ? Colors.white : Colors.black),
        decoration: InputDecoration(
          hintText: trs('e.g. 46'),
          errorText: _error,
        ),
        onChanged: (_) {
          if (_error != null) setState(() => _error = null);
        },
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        TextButton(onPressed: _submit, child: const Text('Add')),
      ],
    );
  }
}

class _CustomColorDialog extends StatefulWidget {
  final Set<String> existingNames;

  const _CustomColorDialog({required this.existingNames});

  @override
  State<_CustomColorDialog> createState() => _CustomColorDialogState();
}

class _CustomColorDialogState extends State<_CustomColorDialog> {
  final _nameController = TextEditingController();
  var _hex = 0xFF888888;
  String? _error;

  static const _swatches = [
    0xFF2E8B57,
    0xFFE6C229,
    0xFF7B2CBF,
    0xFF00A6A6,
    0xFFB5651D,
    0xFF888888,
    0xFFFF8FA3,
    0xFF0B3D91,
  ];

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : Colors.black;
    final hintColor = isDark ? Colors.white54 : Colors.grey.shade500;

    return AlertDialog(
      title: const Text('Custom color'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _nameController,
            style: TextStyle(color: textColor),
            decoration: InputDecoration(
              hintText: trs('e.g. Lavender'),
              hintStyle: TextStyle(color: hintColor),
              errorText: _error,
            ),
            onChanged: (_) {
              if (_error != null) setState(() => _error = null);
            },
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final value in _swatches)
                GestureDetector(
                  onTap: () => setState(() => _hex = value),
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: Color(value),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: _hex == value
                            ? AppColors.foreground(
                                AppColors.primary,
                                Theme.of(context).brightness,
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
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: () {
            final name = _nameController.text.trim();
            if (name.isEmpty) {
              setState(() => _error = 'Enter a color name.');
              return;
            }
            if (widget.existingNames.contains(name.toLowerCase())) {
              setState(() => _error = 'A color with this name already exists.');
              return;
            }

            Navigator.pop(context, ProductColor(name, _hex));
          },
          child: const Text('Add'),
        ),
      ],
    );
  }
}
