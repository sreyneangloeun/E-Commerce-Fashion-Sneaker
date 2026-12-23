import 'package:flutter/foundation.dart' hide Category;

import '../data/mock_data.dart';
import '../models/order.dart';
import '../models/product.dart';

enum SortOption { featured, newest, priceLow, priceHigh, rating, popular }

extension SortOptionX on SortOption {
  String get label => switch (this) {
    SortOption.featured => 'Featured',
    SortOption.newest => 'Newest',
    SortOption.priceLow => 'Price: Low to High',
    SortOption.priceHigh => 'Price: High to Low',
    SortOption.rating => 'Top rated',
    SortOption.popular => 'Best selling',
  };
}

class ProductFilter {
  final String query;
  final String? categoryId;
  final Set<String> brands;
  final Set<String> sizes;
  final double? minPrice;
  final double? maxPrice;
  final bool onSaleOnly;
  final bool inStockOnly;
  final double minRating;
  final SortOption sort;
  const ProductFilter({
    this.query = '',
    this.categoryId,
    this.brands = const {},
    this.sizes = const {},
    this.minPrice,
    this.maxPrice,
    this.onSaleOnly = false,
    this.inStockOnly = false,
    this.minRating = 0,
    this.sort = SortOption.featured,
  });

  int get activeCount =>
      (brands.isNotEmpty ? 1 : 0) +
      (sizes.isNotEmpty ? 1 : 0) +
      (minPrice != null || maxPrice != null ? 1 : 0) +
      (onSaleOnly ? 1 : 0) +
      (inStockOnly ? 1 : 0) +
      (minRating > 0 ? 1 : 0);

  ProductFilter copyWith({
    String? query,
    String? categoryId,
    Set<String>? brands,
    Set<String>? sizes,
    double? minPrice,
    double? maxPrice,
    bool clearPrice = false,
    bool? onSaleOnly,
    bool? inStockOnly,
    double? minRating,
    SortOption? sort,
  }) => ProductFilter(
    query: query ?? this.query,
    categoryId: categoryId ?? this.categoryId,
    brands: brands ?? this.brands,
    sizes: sizes ?? this.sizes,
    minPrice: clearPrice ? null : (minPrice ?? this.minPrice),
    maxPrice: clearPrice ? null : (maxPrice ?? this.maxPrice),
    onSaleOnly: onSaleOnly ?? this.onSaleOnly,
    inStockOnly: inStockOnly ?? this.inStockOnly,
    minRating: minRating ?? this.minRating,
    sort: sort ?? this.sort,
  );
}

class CatalogStore extends ChangeNotifier {
  final List<Product> _products = MockData.products();
  final List<Category> _categories = [...MockData.categories];
  final List<Brand> _brands = [...MockData.brands];
  final List<Coupon> _coupons = MockData.coupons();
  final Map<String, List<Review>> _reviews = {};
  int _seq = 1000;

  CatalogStore() {
    for (final p in _products) {
      _reviews[p.id] = MockData.reviewsFor(p);
    }
  }

  // ---- read
  List<Product> get allProducts => List.unmodifiable(_products);
  List<Product> get products => _products.where((p) => p.active).toList();
  List<Category> get allCategories => List.unmodifiable(_categories);
  List<Category> get categories => _categories.where((c) => c.active).toList();
  List<Brand> get allBrands => List.unmodifiable(_brands);
  List<Brand> get brands => _brands.where((b) => b.active).toList();
  List<Coupon> get coupons => List.unmodifiable(_coupons);

  Product? byId(String id) {
    for (final p in _products) {
      if (p.id == id) return p;
    }
    return null;
  }

  Category? categoryById(String id) {
    for (final c in _categories) {
      if (c.id == id) return c;
    }
    return null;
  }

  String categoryName(String id) => categoryById(id)?.name ?? 'Uncategorised';
  List<Product> get featured => products.where((p) => p.featured).toList();
  List<Product> get newArrivals => products.where((p) => p.isNew).toList();
  List<Product> get onSale => products.where((p) => p.onSale).toList();
  List<Product> get bestSellers => ([
    ...products,
  ]..sort((a, b) => b.sold.compareTo(a.sold))).take(10).toList();
  List<Product> get lowStock =>
      _products.where((p) => p.stock <= 10).toList()
        ..sort((a, b) => a.stock.compareTo(b.stock));
  List<Review> reviewsOf(String productId) => _reviews[productId] ?? const [];

  List<Product> related(Product p) => products
      .where(
        (x) =>
            x.id != p.id &&
            (x.categoryId == p.categoryId || x.brand == p.brand),
      )
      .take(8)
      .toList();

  List<String> suggestions(String q) {
    final s = q.trim().toLowerCase();
    if (s.isEmpty) return const [];
    final out = <String>{};
    for (final p in products) {
      if (p.name.toLowerCase().contains(s)) out.add(p.name);
      if (p.brand.toLowerCase().contains(s)) out.add(p.brand);
    }
    for (final c in categories) {
      if (c.name.toLowerCase().contains(s)) out.add(c.name);
    }
    return out.take(6).toList();
  }

  List<Product> search(ProductFilter f) {
    final q = f.query.trim().toLowerCase();
    var list = products.where((p) {
      if (f.categoryId != null && p.categoryId != f.categoryId) return false;
      if (q.isNotEmpty) {
        final hay =
            '${p.name} ${p.brand} ${categoryName(p.categoryId)} ${p.sku}'
                .toLowerCase();
        if (!q.split(RegExp(r'\s+')).every(hay.contains)) return false;
      }
      if (f.brands.isNotEmpty && !f.brands.contains(p.brand)) return false;
      if (f.sizes.isNotEmpty && !p.sizes.any(f.sizes.contains)) return false;
      if (f.minPrice != null && p.price < f.minPrice!) return false;
      if (f.maxPrice != null && p.price > f.maxPrice!) return false;
      if (f.onSaleOnly && !p.onSale) return false;
      if (f.inStockOnly && !p.inStock) return false;
      if (p.rating < f.minRating) return false;
      return true;
    }).toList();
    switch (f.sort) {
      case SortOption.featured:
        list.sort((a, b) => (b.featured ? 1 : 0).compareTo(a.featured ? 1 : 0));
      case SortOption.newest:
        list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      case SortOption.priceLow:
        list.sort((a, b) => a.price.compareTo(b.price));
      case SortOption.priceHigh:
        list.sort((a, b) => b.price.compareTo(a.price));
      case SortOption.rating:
        list.sort((a, b) => b.rating.compareTo(a.rating));
      case SortOption.popular:
        list.sort((a, b) => b.sold.compareTo(a.sold));
    }
    return list;
  }

  // ---- product CRUD (admin)
  String nextProductId() => 'p${++_seq}';

  void saveProduct(Product p) {
    final i = _products.indexWhere((x) => x.id == p.id);
    if (i >= 0) {
      _products[i] = p;
    } else {
      _products.insert(0, p);
      _reviews[p.id] = [];
    }
    notifyListeners();
  }

  void deleteProduct(String id) {
    _products.removeWhere((p) => p.id == id);
    _reviews.remove(id);
    notifyListeners();
  }

  void toggleActive(String id) {
    final p = byId(id);
    if (p != null) saveProduct(p.copyWith(active: !p.active));
  }

  void setStock(String id, int stock) {
    final p = byId(id);
    if (p != null) saveProduct(p.copyWith(stock: stock < 0 ? 0 : stock));
  }

  void adjustStock(String id, int delta, {bool sold = false}) {
    final p = byId(id);
    if (p == null) return;
    final next = (p.stock + delta).clamp(0, 1 << 30);
    saveProduct(p.copyWith(stock: next, sold: sold ? p.sold - delta : null));
  }

  // ---- categories & brands
  void saveCategory(Category c) {
    final i = _categories.indexWhere((x) => x.id == c.id);
    i >= 0 ? _categories[i] = c : _categories.add(c);
    notifyListeners();
  }

  /// Returns false when products still use the category.
  bool deleteCategory(String id) {
    if (_products.any((p) => p.categoryId == id)) return false;
    _categories.removeWhere((c) => c.id == id);
    notifyListeners();
    return true;
  }

  void saveBrand(Brand b) {
    final i = _brands.indexWhere((x) => x.id == b.id);
    i >= 0 ? _brands[i] = b : _brands.add(b);
    notifyListeners();
  }

  bool deleteBrand(String id) {
    final b = _brands.firstWhere((x) => x.id == id);
    if (_products.any((p) => p.brand == b.name)) return false;
    _brands.removeWhere((x) => x.id == id);
    notifyListeners();
    return true;
  }

  // ---- reviews
  void addReview(Review r) {
    final list = _reviews.putIfAbsent(r.productId, () => []);
    list.insert(0, r);
    final p = byId(r.productId);
    if (p != null) {
      final count = p.reviewCount + 1;
      final avg = ((p.rating * p.reviewCount) + r.rating) / count;
      saveProduct(
        p.copyWith(
          rating: double.parse(avg.toStringAsFixed(1)),
          reviewCount: count,
        ),
      );
    } else {
      notifyListeners();
    }
  }

  // ---- coupons
  Coupon? couponByCode(String code) {
    final c = code.trim().toUpperCase();
    for (final x in _coupons) {
      if (x.code == c) return x;
    }
    return null;
  }

  void saveCoupon(Coupon c) {
    final i = _coupons.indexWhere((x) => x.code == c.code);
    i >= 0 ? _coupons[i] = c : _coupons.insert(0, c);
    notifyListeners();
  }

  void deleteCoupon(String code) {
    _coupons.removeWhere((c) => c.code == code);
    notifyListeners();
  }

  void useCoupon(String code) {
    final c = couponByCode(code);
    if (c != null) saveCoupon(c.copyWith(used: c.used + 1));
  }

  /// Validates a coupon against a subtotal. Null result = valid.
  String? validateCoupon(Coupon? c, double subtotal) {
    if (c == null) return 'Invalid coupon code.';
    if (!c.active) return 'This coupon is no longer active.';
    if (c.expired) return 'This coupon has expired.';
    if (subtotal < c.minSubtotal) {
      return 'Spend at least \$${c.minSubtotal.toStringAsFixed(0)} to use this coupon.';
    }
    return null;
  }

  double discountFor(Coupon? c, double subtotal) {
    if (c == null) return 0;
    return switch (c.type) {
      CouponType.percent => subtotal * c.value / 100,
      CouponType.fixed => c.value > subtotal ? subtotal : c.value,
      CouponType.freeShipping => 0,
    };
  }
}
