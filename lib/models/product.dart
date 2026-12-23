import 'package:flutter/material.dart';

class ProductColor {
  final String name;
  final int value;
  const ProductColor(this.name, this.value);
  Color get color => Color(value);
}

class Review {
  final String id;
  final String productId;
  final String userName;
  final double rating;
  final String comment;
  final DateTime date;
  const Review({
    required this.id,
    required this.productId,
    required this.userName,
    required this.rating,
    required this.comment,
    required this.date,
  });
}

class Product {
  final String id;
  final String name;
  final String brand;
  final String description;
  final String categoryId;
  final String sku;
  final List<String> images;
  final double price;
  final double? originalPrice;
  final List<String> sizes;
  final List<ProductColor> colors;
  final int stock;
  final double rating;
  final int reviewCount;
  final bool featured;
  final bool isNew;
  final bool active;
  final int sold;
  final DateTime createdAt;

  const Product({
    required this.id,
    required this.name,
    required this.brand,
    required this.description,
    required this.categoryId,
    required this.sku,
    required this.images,
    required this.price,
    this.originalPrice,
    required this.sizes,
    required this.colors,
    required this.stock,
    this.rating = 0,
    this.reviewCount = 0,
    this.featured = false,
    this.isNew = false,
    this.active = true,
    this.sold = 0,
    required this.createdAt,
  });

  bool get onSale => originalPrice != null && originalPrice! > price;
  int get discountPercent =>
      onSale ? (((originalPrice! - price) / originalPrice!) * 100).round() : 0;
  bool get inStock => stock > 0;
  bool get lowStock => stock > 0 && stock <= 10;
  String get image => images.isNotEmpty ? images.first : '';

  Product copyWith({
    String? name,
    String? brand,
    String? description,
    String? categoryId,
    String? sku,
    List<String>? images,
    double? price,
    double? originalPrice,
    bool clearOriginalPrice = false,
    List<String>? sizes,
    List<ProductColor>? colors,
    int? stock,
    double? rating,
    int? reviewCount,
    bool? featured,
    bool? isNew,
    bool? active,
    int? sold,
  }) => Product(
    id: id,
    name: name ?? this.name,
    brand: brand ?? this.brand,
    description: description ?? this.description,
    categoryId: categoryId ?? this.categoryId,
    sku: sku ?? this.sku,
    images: images ?? this.images,
    price: price ?? this.price,
    originalPrice: clearOriginalPrice
        ? null
        : (originalPrice ?? this.originalPrice),
    sizes: sizes ?? this.sizes,
    colors: colors ?? this.colors,
    stock: stock ?? this.stock,
    rating: rating ?? this.rating,
    reviewCount: reviewCount ?? this.reviewCount,
    featured: featured ?? this.featured,
    isNew: isNew ?? this.isNew,
    active: active ?? this.active,
    sold: sold ?? this.sold,
    createdAt: createdAt,
  );
}

class Category {
  final String id;
  final String name;
  final String image;
  final IconData icon;
  final bool active;
  const Category({
    required this.id,
    required this.name,
    required this.image,
    this.icon = Icons.category_outlined,
    this.active = true,
  });
  Category copyWith({String? name, String? image, bool? active}) => Category(
    id: id,
    name: name ?? this.name,
    image: image ?? this.image,
    icon: icon,
    active: active ?? this.active,
  );
}

class Brand {
  final String id;
  final String name;
  final bool active;
  const Brand({required this.id, required this.name, this.active = true});
  Brand copyWith({String? name, bool? active}) =>
      Brand(id: id, name: name ?? this.name, active: active ?? this.active);
}
