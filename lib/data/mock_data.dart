import 'package:flutter/material.dart';

import '../models/order.dart';
import '../models/product.dart';
import '../models/user.dart';

/// Seed data for the frontend-only build. Replace the stores' seed calls with
/// repository/API calls later; nothing else in the UI depends on this file.
class MockData {
  static const _photoIds = <int, String>{
    0: '1542291026-7eec264c27ff',
    1: '1491553895911-0055eca6402d',
    2: '1595950653106-6c9ebd614d3a',
    3: '1600185365483-26d7a4cc7519',
    4: '1549298916-b41d501d3772',
    5: '1460353581641-37baddab0fa2',
    6: '1606107557195-0e29a4b5b4aa',
    7: '1608231387042-66d1773070a5',
    8: '1514989940723-e8e51635b782',
    9: '1539185441755-769473a23570',
    10: '1525966222134-fcfa99b8ae77',
    11: '1556906781-9a412961c28c',
    12: '1543163521-1bf539c55dd2',
    13: '1560769629-975ec94e6a86',
    14: '1551028719-00167b16eac5',
    15: '1556821840-3a63f95609a7',
    16: '1576566588028-4147f3842f27',
    17: '1583743814966-8936f5b7be1a',
    18: '1542272604-787c3835535d',
    19: '1521572163474-6864f9cf17ab',
    20: '1620799140408-edc6dcb6d633',
    21: '1553062407-98eeb64c6a62',
    22: '1591047139829-d91aecb6caea',
    23: '1503342217505-b0a15ec3261c',
    24: '1523381210434-271e8be1f52b',
    25: '1551107696-a4b0c5a0d9a2',
    26: '1465453869711-7e174808ace9',
    27: '1515955656352-a1fa3ffcd111',
    28: '1578587018452-892bacefd3f2',
    29: '1515347619252-60a4bf4fff4f',
    30: '1519415943484-9fa1873496d4',
    31: '1512374382149-233c42b6a83b',
    32: '1584917865442-de89df76afd3',
    33: '1548036328-c9fa89d128fa',
    34: '1572635196237-14b3f281503f',
  };

  static String photo(int i, {int w = 900}) =>
      'https://images.unsplash.com/photo-${_photoIds[i]}?auto=format&fit=crop&w=$w&q=80';

  static const _black = ProductColor('Black', 0xFF111111);
  static const _white = ProductColor('White', 0xFFF5F5F5);
  static const _orange = ProductColor('Orange', 0xFFFF5A1F);
  static const _grey = ProductColor('Grey', 0xFF9A9AA0);
  static const _navy = ProductColor('Navy', 0xFF1E2A44);
  static const _olive = ProductColor('Olive', 0xFF6B7050);
  static const _red = ProductColor('Red', 0xFFC8262B);
  static const _blue = ProductColor('Blue', 0xFF2F6BFF);
  static const _sand = ProductColor('Sand', 0xFFD9C7A3);
  static const _pink = ProductColor('Pink', 0xFFF2A7B8);
  static const _burgundy = ProductColor('Burgundy', 0xFF6B1F2B);

  static const shoeSizes = ['38', '39', '40', '41', '42', '43', '44', '45'];
  static const heelSizes = ['36', '37', '38', '39', '40', '41'];
  static const apparelSizes = ['XS', 'S', 'M', 'L', 'XL'];
  static const denimSizes = ['28', '30', '32', '34', '36'];
  static const oneSize = ['One Size'];

  static final categories = <Category>[
    Category(
      id: 'sneakers',
      name: 'Sneakers',
      image: photo(3, w: 500),
      icon: Icons.snowshoeing_outlined,
    ),
    Category(
      id: 'running',
      name: 'Running',
      image: photo(6, w: 500),
      icon: Icons.directions_run_rounded,
    ),
    Category(
      id: 'tshirts',
      name: 'T-Shirts',
      image: photo(19, w: 500),
      icon: Icons.checkroom_rounded,
    ),
    Category(
      id: 'hoodies',
      name: 'Hoodies & Knits',
      image: photo(15, w: 500),
      icon: Icons.dry_cleaning_outlined,
    ),
    Category(
      id: 'jackets',
      name: 'Jackets',
      image: photo(14, w: 500),
      icon: Icons.layers_outlined,
    ),
    Category(
      id: 'denim',
      name: 'Denim',
      image: photo(18, w: 500),
      icon: Icons.straighten_rounded,
    ),
    Category(
      id: 'bags',
      name: 'Bags',
      image: photo(32, w: 500),
      icon: Icons.shopping_bag_outlined,
    ),
    Category(
      id: 'accessories',
      name: 'Accessories',
      image: photo(34, w: 500),
      icon: Icons.watch_outlined,
    ),
    Category(
      id: 'heels',
      name: 'Heels',
      image: photo(29, w: 500),
      icon: Icons.stroller_outlined,
    ),
  ];

  static final brands = <Brand>[
    for (final b in [
      'Nike',
      'Adidas',
      'New Balance',
      'Converse',
      'Puma',
      'Vans',
      'Zara',
      'Uniqlo',
      'ASOS Design',
      'H&M',
      "Levi's",
      'AllSaints',
      'Herschel',
      'Coach',
      'Gucci',
      'Ray-Ban',
      'Steve Madden',
    ])
      Brand(id: b.toLowerCase().replaceAll(RegExp(r'[^a-z]'), ''), name: b),
  ];

  static const _descByCat = {
    'sneakers': 'A statement sneaker built for all-day city wear. Cushioned midsole, durable outsole and a clean silhouette that pairs with everything in your wardrobe.',
    'running': 'Responsive cushioning and a breathable knit upper keep every mile light. Engineered for daily training, tempo runs and weekend long runs.',
    'tshirts': 'Soft, heavyweight cotton with a relaxed premium drape. Pre-washed to hold its shape and colour wash after wash.',
    'hoodies': 'Brushed-back fleece for warmth without the bulk. Ribbed cuffs and hem, roomy hood, and a modern relaxed fit.',
    'jackets': 'A wardrobe-defining layer with structured shoulders, clean lines and a lining that moves with you. Built to be worn hard.',
    'denim': 'Iconic denim with authentic wash and a fit that has defined streetwear for decades. Durable, comfortable and made to age well.',
    'bags': 'Considered construction, premium hardware and a shape that carries your day without compromising on style.',
    'accessories': 'A timeless finishing piece with iconic styling. Lightweight, durable and instantly recognisable.',
    'heels': 'Elevated evening footwear with a cushioned insole and stable heel, designed to look sharp and feel comfortable for hours.',
  };

  static List<Product> _products() {
    int n = 0;
    Product p(
      String name,
      String brand,
      String cat,
      double price,
      double? orig,
      List<int> imgs,
      List<ProductColor> colors, {
      required int stock,
      required double rating,
      required int reviews,
      bool feat = false,
      bool isNew = false,
      int sold = 0,
      List<String>? sizes,
    }) {
      n++;
      final sizeList =
          sizes ??
          switch (cat) {
            'sneakers' || 'running' => shoeSizes,
            'heels' => heelSizes,
            'denim' => denimSizes,
            'bags' || 'accessories' => oneSize,
            _ => apparelSizes,
          };
      return Product(
        id: 'p${n.toString().padLeft(3, '0')}',
        name: name,
        brand: brand,
        description: '$name. ${_descByCat[cat]}',
        categoryId: cat,
        sku:
            '${brand.substring(0, 3).toUpperCase()}-${cat.substring(0, 3).toUpperCase()}-${1000 + n * 7}',
        images: imgs.map(photo).toList(),
        price: price,
        originalPrice: orig,
        sizes: sizeList,
        colors: colors,
        stock: stock,
        rating: rating,
        reviewCount: reviews,
        featured: feat,
        isNew: isNew,
        sold: sold,
        createdAt: DateTime.now().subtract(
          Duration(days: isNew ? n : 40 + n * 3),
        ),
      );
    }

    return [
      p(
        'Air Max 1 Sunset Orange',
        'Nike',
        'sneakers',
        149.99,
        179.99,
        [3, 5],
        [_orange, _white, _black],
        stock: 34,
        rating: 4.8,
        reviews: 312,
        feat: true,
        sold: 520,
      ),
      p(
        'Air Force 1 Shadow Pastel',
        'Nike',
        'sneakers',
        129.99,
        null,
        [2, 4],
        [_pink, _white],
        stock: 22,
        rating: 4.6,
        reviews: 189,
        isNew: true,
        sold: 310,
      ),
      p(
        'Air Force 1 Wheat Utility',
        'Nike',
        'sneakers',
        119.99,
        140.00,
        [4, 31],
        [_sand, _black],
        stock: 18,
        rating: 4.7,
        reviews: 244,
        sold: 405,
      ),
      p(
        'Air Max 90 Solar',
        'Nike',
        'sneakers',
        139.99,
        169.99,
        [8, 27],
        [_orange, _blue, _white],
        stock: 41,
        rating: 4.9,
        reviews: 530,
        feat: true,
        sold: 760,
      ),
      p(
        'Air Max 90 Electric Blue',
        'Nike',
        'sneakers',
        144.99,
        null,
        [27, 8],
        [_blue, _black],
        stock: 9,
        rating: 4.7,
        reviews: 97,
        isNew: true,
        sold: 120,
      ),
      p(
        'Air Max Flow Cloud',
        'Nike',
        'sneakers',
        109.99,
        null,
        [5, 0],
        [_white, _grey],
        stock: 27,
        rating: 4.5,
        reviews: 76,
        sold: 140,
      ),
      p(
        'Air Jordan 1 Low Shattered',
        'Nike',
        'sneakers',
        169.99,
        null,
        [11, 31],
        [_white, _red, _black],
        stock: 12,
        rating: 4.9,
        reviews: 868,
        feat: true,
        sold: 980,
      ),
      p(
        '247 Olive Runner',
        'New Balance',
        'sneakers',
        99.99,
        119.99,
        [9, 26],
        [_olive, _black],
        stock: 30,
        rating: 4.6,
        reviews: 143,
        sold: 260,
      ),
      p(
        '574 Pastel Sky',
        'New Balance',
        'sneakers',
        109.99,
        null,
        [26, 25],
        [_white, _blue],
        stock: 25,
        rating: 4.7,
        reviews: 402,
        feat: true,
        sold: 640,
      ),
      p(
        'X-90 Rose Quartz',
        'New Balance',
        'sneakers',
        119.99,
        139.99,
        [25, 26],
        [_pink, _grey],
        stock: 14,
        rating: 4.8,
        reviews: 156,
        isNew: true,
        sold: 180,
      ),
      p(
        'Court Classic White',
        'Puma',
        'sneakers',
        79.99,
        99.99,
        [7, 1],
        [_white, _black],
        stock: 55,
        rating: 4.4,
        reviews: 88,
        sold: 300,
      ),
      p(
        'Old Skool Burgundy',
        'Vans',
        'sneakers',
        74.99,
        null,
        [10, 13],
        [_burgundy, _black],
        stock: 48,
        rating: 4.7,
        reviews: 622,
        sold: 840,
      ),
      p(
        'Chuck 70 High Top',
        'Converse',
        'sneakers',
        89.99,
        null,
        [31, 10],
        [_white, _black, _red],
        stock: 60,
        rating: 4.8,
        reviews: 934,
        feat: true,
        sold: 1020,
      ),
      p(
        'Ozweego Multi',
        'Adidas',
        'sneakers',
        109.99,
        134.99,
        [13, 1],
        [_white, _orange],
        stock: 6,
        rating: 4.3,
        reviews: 61,
        sold: 90,
      ),
      p(
        'Forum Low White',
        'Adidas',
        'sneakers',
        99.99,
        null,
        [7, 31],
        [_white, _navy],
        stock: 38,
        rating: 4.5,
        reviews: 215,
        sold: 330,
      ),
      p(
        'Free RN Flyknit Red',
        'Nike',
        'running',
        129.99,
        159.99,
        [0, 6],
        [_red, _black],
        stock: 20,
        rating: 4.6,
        reviews: 174,
        feat: true,
        sold: 270,
      ),
      p(
        'SuperRep Go Volt',
        'Nike',
        'running',
        119.99,
        null,
        [6, 0],
        [_orange, _black],
        stock: 33,
        rating: 4.7,
        reviews: 129,
        isNew: true,
        sold: 160,
      ),
      p(
        'Zoom Shadow Black',
        'Nike',
        'running',
        134.99,
        null,
        [1, 5],
        [_black, _white],
        stock: 16,
        rating: 4.5,
        reviews: 58,
        sold: 95,
      ),
      p(
        'Ultraboost Light',
        'Adidas',
        'running',
        179.99,
        199.99,
        [13, 5],
        [_white, _blue, _black],
        stock: 24,
        rating: 4.9,
        reviews: 701,
        feat: true,
        sold: 880,
      ),
      p(
        'Velocity Nitro 3',
        'Puma',
        'running',
        119.99,
        139.99,
        [7, 6],
        [_white, _orange],
        stock: 29,
        rating: 4.4,
        reviews: 94,
        sold: 150,
      ),
      p(
        'Essential Cotton Tee',
        'Zara',
        'tshirts',
        24.99,
        null,
        [19, 24],
        [_white, _black, _grey],
        stock: 120,
        rating: 4.3,
        reviews: 267,
        sold: 910,
      ),
      p(
        'U Crew Neck Tee',
        'Uniqlo',
        'tshirts',
        19.99,
        24.99,
        [17, 19],
        [_black, _white, _navy],
        stock: 140,
        rating: 4.6,
        reviews: 802,
        sold: 1500,
      ),
      p(
        'Oversized Graphic Tee',
        'ASOS Design',
        'tshirts',
        29.99,
        null,
        [16, 23],
        [_sand, _black],
        stock: 64,
        rating: 4.4,
        reviews: 133,
        isNew: true,
        sold: 210,
      ),
      p(
        'Sportswear Club Tee',
        'Nike',
        'tshirts',
        34.99,
        null,
        [24, 19],
        [_olive, _white, _black],
        stock: 85,
        rating: 4.5,
        reviews: 310,
        sold: 480,
      ),
      p(
        'Tech Fleece Hoodie',
        'Nike',
        'hoodies',
        109.99,
        129.99,
        [15, 20],
        [_grey, _black],
        stock: 26,
        rating: 4.8,
        reviews: 455,
        feat: true,
        sold: 590,
      ),
      p(
        'Essentials Sweatshirt',
        'Adidas',
        'hoodies',
        64.99,
        null,
        [20, 15],
        [_white, _grey, _black],
        stock: 44,
        rating: 4.5,
        reviews: 188,
        sold: 320,
      ),
      p(
        'Chunky Knit Sweater',
        'Zara',
        'hoodies',
        49.99,
        69.99,
        [28, 20],
        [_orange, _sand],
        stock: 8,
        rating: 4.4,
        reviews: 72,
        isNew: true,
        sold: 110,
      ),
      p(
        'Relaxed Fit Hoodie',
        'H&M',
        'hoodies',
        39.99,
        null,
        [15, 28],
        [_grey, _black, _navy],
        stock: 72,
        rating: 4.2,
        reviews: 241,
        sold: 690,
      ),
      p(
        'Leather Biker Jacket',
        'AllSaints',
        'jackets',
        349.99,
        429.99,
        [14, 22],
        [_black],
        stock: 7,
        rating: 4.9,
        reviews: 64,
        feat: true,
        sold: 48,
      ),
      p(
        'Satin Bomber Rust',
        'Zara',
        'jackets',
        89.99,
        null,
        [22, 14],
        [_orange, _olive],
        stock: 19,
        rating: 4.4,
        reviews: 83,
        sold: 140,
      ),
      p(
        'Lightweight Bomber',
        'Uniqlo',
        'jackets',
        79.99,
        99.99,
        [22, 24],
        [_sand, _navy],
        stock: 31,
        rating: 4.5,
        reviews: 119,
        isNew: true,
        sold: 175,
      ),
      p(
        '501 Original Fit Jeans',
        "Levi's",
        'denim',
        98.00,
        null,
        [18],
        [_navy, _black],
        stock: 52,
        rating: 4.8,
        reviews: 1240,
        feat: true,
        sold: 1320,
      ),
      p(
        '511 Slim Washed Jeans',
        "Levi's",
        'denim',
        89.00,
        109.00,
        [18],
        [_blue, _black],
        stock: 40,
        rating: 4.7,
        reviews: 806,
        sold: 940,
      ),
      p(
        'Everyday Daypack',
        'Herschel',
        'bags',
        69.99,
        null,
        [21],
        [_navy, _black],
        stock: 35,
        rating: 4.6,
        reviews: 205,
        sold: 290,
      ),
      p(
        'Top Handle Satchel',
        'Coach',
        'bags',
        295.00,
        350.00,
        [32],
        [_red, _black],
        stock: 5,
        rating: 4.8,
        reviews: 52,
        feat: true,
        sold: 40,
      ),
      p(
        'GG Marmont Mini Bag',
        'Gucci',
        'bags',
        1890.00,
        null,
        [33],
        [_black],
        stock: 3,
        rating: 5.0,
        reviews: 28,
        isNew: true,
        sold: 12,
      ),
      p(
        'Wayfarer Classic Sunglasses',
        'Ray-Ban',
        'accessories',
        154.00,
        null,
        [34],
        [_black],
        stock: 46,
        rating: 4.9,
        reviews: 1100,
        feat: true,
        sold: 1010,
      ),
      p(
        'Floral Print Stiletto',
        'Zara',
        'heels',
        79.99,
        99.99,
        [12, 30],
        [_blue, _pink],
        stock: 11,
        rating: 4.3,
        reviews: 46,
        sold: 70,
      ),
      p(
        'Navy Court Heel',
        'ASOS Design',
        'heels',
        59.99,
        null,
        [29, 12],
        [_navy, _black],
        stock: 21,
        rating: 4.4,
        reviews: 59,
        sold: 95,
      ),
      p(
        'Block Heel Ankle Set',
        'Steve Madden',
        'heels',
        89.99,
        109.99,
        [30, 29],
        [_sand, _black],
        stock: 13,
        rating: 4.5,
        reviews: 77,
        isNew: true,
        sold: 82,
      ),
    ];
  }

  static List<Product> products() => _products();

  static List<Review> reviewsFor(Product p) {
    const names = [
      'Sokha M.',
      'Dara P.',
      'Alex T.',
      'Maya R.',
      'Chenda S.',
      'Jordan K.',
      'Sreyneang L.',
    ];
    const texts = [
      'Fits true to size and looks even better in person. Very comfortable from day one.',
      'Great quality for the price. The finish and materials feel premium.',
      'Got so many compliments already. Delivery was quick and packaging was perfect.',
      'Solid build and super versatile. Goes with almost everything I own.',
      'Slightly snug at first but broke in nicely. Would buy again.',
    ];
    final seed = p.id.codeUnits.fold(0, (a, b) => a + b);
    return List.generate(3, (i) {
      return Review(
        id: '${p.id}-r$i',
        productId: p.id,
        userName: names[(seed + i * 2) % names.length],
        rating: [5.0, 4.0, 5.0, 4.5, 4.0][(seed + i) % 5].clamp(3.5, 5.0),
        comment: texts[(seed + i) % texts.length],
        date: DateTime.now().subtract(Duration(days: 6 + i * 11 + seed % 9)),
      );
    });
  }

  static List<AppUser> users() {
    final now = DateTime.now();
    Address a(String id, String name, String phone, String line, String city) =>
        Address(
          id: id,
          label: 'Home',
          name: name,
          phone: phone,
          line: line,
          city: city,
          isDefault: true,
        );
    return [
      AppUser(
        id: 'u-admin',
        name: 'Store Admin',
        email: 'admin@demo.com',
        phone: '+855 12 000 111',
        password: 'Admin123',
        role: UserRole.admin,
        createdAt: now.subtract(const Duration(days: 400)),
      ),
      AppUser(
        id: 'u-demo',
        name: 'Sokha Demo',
        email: 'customer@demo.com',
        phone: '+855 12 345 678',
        password: 'Customer123',
        createdAt: now.subtract(const Duration(days: 120)),
        addresses: [
          a(
            'a1',
            'Sokha Demo',
            '+855 12 345 678',
            '#24, Street 51, Boeng Keng Kang 1',
            'Phnom Penh',
          ),
        ],
      ),
      AppUser(
        id: 'u-2',
        name: 'Dara Phan',
        email: 'dara@example.com',
        phone: '+855 17 222 333',
        password: 'Password1',
        createdAt: now.subtract(const Duration(days: 95)),
        addresses: [
          a(
            'a2',
            'Dara Phan',
            '+855 17 222 333',
            '#8, Street 310, Toul Kork',
            'Phnom Penh',
          ),
        ],
      ),
      AppUser(
        id: 'u-3',
        name: 'Maya Rith',
        email: 'maya@example.com',
        phone: '+855 96 111 444',
        password: 'Password1',
        createdAt: now.subtract(const Duration(days: 70)),
        addresses: [
          a(
            'a3',
            'Maya Rith',
            '+855 96 111 444',
            'Riverside, Sisowath Quay 112',
            'Phnom Penh',
          ),
        ],
      ),
      AppUser(
        id: 'u-4',
        name: 'Chenda Sok',
        email: 'chenda@example.com',
        phone: '+855 78 555 666',
        password: 'Password1',
        createdAt: now.subtract(const Duration(days: 44)),
        addresses: [
          a(
            'a4',
            'Chenda Sok',
            '+855 78 555 666',
            'Wat Bo Road 15',
            'Siem Reap',
          ),
        ],
      ),
      AppUser(
        id: 'u-5',
        name: 'Alex Turner',
        email: 'alex@example.com',
        phone: '+855 10 987 654',
        password: 'Password1',
        createdAt: now.subtract(const Duration(days: 21)),
        addresses: [
          a(
            'a5',
            'Alex Turner',
            '+855 10 987 654',
            'Street 63, Sangkat Beng Reang',
            'Battambang',
          ),
        ],
      ),
      AppUser(
        id: 'u-6',
        name: 'Sreyneang Lim',
        email: 'sreyneang@example.com',
        phone: '+855 69 333 777',
        password: 'Password1',
        blocked: true,
        createdAt: now.subtract(const Duration(days: 9)),
        addresses: [
          a(
            'a6',
            'Sreyneang Lim',
            '+855 69 333 777',
            'Street 271, Tuol Tompoung',
            'Phnom Penh',
          ),
        ],
      ),
    ];
  }

  static List<Coupon> coupons() {
    final now = DateTime.now();
    return [
      Coupon(
        code: 'WELCOME10',
        type: CouponType.percent,
        value: 10,
        expiry: now.add(const Duration(days: 180)),
        used: 42,
        description: '10% off your order',
      ),
      Coupon(
        code: 'SNEAKER20',
        type: CouponType.fixed,
        value: 20,
        minSubtotal: 150,
        expiry: now.add(const Duration(days: 60)),
        used: 17,
        description: '\$20 off orders over \$150',
      ),
      Coupon(
        code: 'FREESHIP',
        type: CouponType.freeShipping,
        value: 0,
        minSubtotal: 50,
        expiry: now.add(const Duration(days: 90)),
        used: 63,
        description: 'Free delivery over \$50',
      ),
      Coupon(
        code: 'VIP25',
        type: CouponType.percent,
        value: 25,
        minSubtotal: 200,
        expiry: now.add(const Duration(days: 30)),
        used: 5,
        description: '25% off orders over \$200',
      ),
      Coupon(
        code: 'OLD15',
        type: CouponType.percent,
        value: 15,
        expiry: now.subtract(const Duration(days: 12)),
        used: 88,
        description: 'Expired promotion',
      ),
      Coupon(
        code: 'STAFF50',
        type: CouponType.percent,
        value: 50,
        active: false,
        expiry: now.add(const Duration(days: 365)),
        used: 2,
        description: 'Staff only (disabled)',
      ),
    ];
  }

  static List<Order> orders(List<Product> products, List<AppUser> users) {
    final now = DateTime.now();
    final custs = users.where((u) => !u.isAdmin).toList();
    final specs =
        <
          (
            int user,
            List<(int p, int q)> items,
            OrderStatus s,
            int daysAgo,
            PaymentMethod m,
            DeliveryMethod d,
          )
        >[
          (
            0,
            [(0, 1), (35, 1)],
            OrderStatus.delivered,
            26,
            PaymentMethod.card,
            DeliveryMethod.standard,
          ),
          (
            0,
            [(12, 2)],
            OrderStatus.delivered,
            17,
            PaymentMethod.aba,
            DeliveryMethod.express,
          ),
          (
            0,
            [(24, 1), (31, 1)],
            OrderStatus.shipped,
            3,
            PaymentMethod.card,
            DeliveryMethod.standard,
          ),
          (
            0,
            [(20, 3)],
            OrderStatus.placed,
            0,
            PaymentMethod.cod,
            DeliveryMethod.standard,
          ),
          (
            1,
            [(6, 1)],
            OrderStatus.delivered,
            24,
            PaymentMethod.card,
            DeliveryMethod.express,
          ),
          (
            1,
            [(18, 1), (25, 1)],
            OrderStatus.delivered,
            21,
            PaymentMethod.acleda,
            DeliveryMethod.standard,
          ),
          (
            2,
            [(3, 1)],
            OrderStatus.outForDelivery,
            2,
            PaymentMethod.aba,
            DeliveryMethod.express,
          ),
          (
            2,
            [(33, 1), (32, 1)],
            OrderStatus.confirmed,
            1,
            PaymentMethod.card,
            DeliveryMethod.standard,
          ),
          (
            3,
            [(8, 1), (21, 2)],
            OrderStatus.delivered,
            12,
            PaymentMethod.cod,
            DeliveryMethod.standard,
          ),
          (
            3,
            [(28, 1)],
            OrderStatus.cancelled,
            9,
            PaymentMethod.card,
            DeliveryMethod.standard,
          ),
          (
            4,
            [(15, 1)],
            OrderStatus.packed,
            1,
            PaymentMethod.aba,
            DeliveryMethod.pickup,
          ),
          (
            4,
            [(30, 1), (10, 2)],
            OrderStatus.delivered,
            14,
            PaymentMethod.card,
            DeliveryMethod.standard,
          ),
          (
            5,
            [(16, 1)],
            OrderStatus.delivered,
            7,
            PaymentMethod.card,
            DeliveryMethod.standard,
          ),
          (
            1,
            [(29, 1)],
            OrderStatus.delivered,
            5,
            PaymentMethod.card,
            DeliveryMethod.express,
          ),
        ];
    final out = <Order>[];
    for (var i = 0; i < specs.length; i++) {
      final s = specs[i];
      final u = custs[s.$1 % custs.length];
      final items = [
        for (final it in s.$2)
          OrderItem(
            productId: products[it.$1].id,
            name: products[it.$1].name,
            image: products[it.$1].image,
            size: products[it.$1].sizes[products[it.$1].sizes.length ~/ 2],
            colorName: products[it.$1].colors.first.name,
            price: products[it.$1].price,
            qty: it.$2,
          ),
      ];
      final sub = items.fold<double>(0, (a, b) => a + b.total);
      final fee = sub >= 150 && s.$6 == DeliveryMethod.standard
          ? 0.0
          : s.$6.baseFee;
      final created = now.subtract(Duration(days: s.$4, hours: i * 2));
      final seq = [
        OrderStatus.placed,
        OrderStatus.confirmed,
        OrderStatus.packed,
        OrderStatus.shipped,
        OrderStatus.outForDelivery,
        OrderStatus.delivered,
      ];
      final timeline = <OrderStatus, DateTime>{};
      if (s.$3 == OrderStatus.cancelled) {
        timeline[OrderStatus.placed] = created;
        timeline[OrderStatus.cancelled] = created.add(const Duration(hours: 5));
      } else {
        for (var k = 0; k <= seq.indexOf(s.$3); k++) {
          timeline[seq[k]] = created.add(Duration(hours: k * 9));
        }
      }
      PaymentStatus pay;
      if (s.$3 == OrderStatus.cancelled) {
        pay = PaymentStatus.refunded;
      } else if (s.$5 == PaymentMethod.cod) {
        pay = s.$3 == OrderStatus.delivered
            ? PaymentStatus.paid
            : PaymentStatus.pending;
      } else {
        pay = PaymentStatus.paid;
      }
      out.add(
        Order(
          id: 'ORD-${10230 + i}',
          userId: u.id,
          customerName: u.name,
          items: items,
          subtotal: sub,
          discount: 0,
          deliveryFee: fee,
          total: sub + fee,
          status: s.$3,
          paymentStatus: pay,
          paymentMethod: s.$5,
          deliveryMethod: s.$6,
          address: u.addresses.first,
          createdAt: created,
          timeline: timeline,
          paymentRef: pay == PaymentStatus.paid || pay == PaymentStatus.refunded
              ? 'SEED-${10230 + i}'
              : null,
          paidAt: pay == PaymentStatus.paid || pay == PaymentStatus.refunded
              ? created.add(const Duration(minutes: 2))
              : null,
          invoiceNo: pay == PaymentStatus.paid || pay == PaymentStatus.refunded
              ? 'INV-${created.year}-${(10230 + i).toString().padLeft(6, '0')}'
              : null,
        ),
      );
    }
    out.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return out;
  }

  static List<AppNotification> notifications(String userId) {
    final now = DateTime.now();
    return [
      AppNotification(
        id: 'n1',
        userId: userId,
        title: 'Welcome to E-Commerce Fashion & Sneaker',
        body: 'Use code WELCOME10 for 10% off your first order.',
        time: now.subtract(const Duration(hours: 3)),
        icon: Icons.local_offer_outlined,
      ),
      AppNotification(
        id: 'n2',
        userId: userId,
        title: 'New arrivals just dropped',
        body: 'Air Max 90 Electric Blue and X-90 Rose Quartz are in stock.',
        time: now.subtract(const Duration(days: 1)),
        icon: Icons.fiber_new_rounded,
      ),
      AppNotification(
        id: 'n3',
        userId: userId,
        title: 'Free shipping weekend',
        body: 'Use FREESHIP on orders over \$50 this weekend.',
        time: now.subtract(const Duration(days: 4)),
        read: true,
        icon: Icons.local_shipping_outlined,
      ),
    ];
  }
}
