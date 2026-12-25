import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/pn_models.dart';
import 'api_http.dart';

class PnStore extends ChangeNotifier {
  static const MethodChannel _sessionChannel = MethodChannel('com.pnfashion.pnapp/session');
  static const MethodChannel _notifChannel = MethodChannel('com.pnfashion.pnapp/notifications');

  int userId = 1;
  String userName = 'Von Panha';
  String userEmail = 'vonpanha@gmail.com';
  String userRole = 'USER'; // 'USER' or 'ADMIN'
  bool isLoggedIn = false;
  bool backendConnected = false;
  bool _readyToPersist = false;
  bool _hasLocalStoreData = false;

  bool get isAdmin => userRole == 'ADMIN';

  String selectedPaymentMethod = 'ABA Pay';

  late List<CategoryModel> categories;
  late List<ProductModel> products;
  late List<PromotionModel> promotions;
  late List<SlideBannerModel> introSlides;
  late List<SlideBannerModel> homeBanners;
  PromotionModel? appliedPromo;
  final Set<int> wishlistIds = {1, 2};
  late List<CartEntry> cartItems;
  late List<AddressModel> addresses;
  late List<OrderEntry> orders;
  late List<NotificationItem> notifications;

  // Local credential store for Customer & Admin (supports Name/Password change & Email verification reset)
  final Map<String, _UserAccount> _accounts = {
    'vonpanha@gmail.com': _UserAccount(
      id: 1,
      fullName: 'Von Panha',
      email: 'vonpanha@gmail.com',
      password: 'password123',
      role: 'USER',
    ),
    'admin@pnfashion.com': _UserAccount(
      id: 2,
      fullName: 'PN Fashion Admin',
      email: 'admin@pnfashion.com',
      password: 'admin123',
      role: 'ADMIN',
    ),
  };
  final Map<String, String> _pendingResetCodes = {};

  int _nextCategoryId = 20;
  int _nextProductId = 100;
  int _nextPromotionId = 20;
  int _nextSlideId = 20;
  int _nextCartId = 100;
  int _nextAddressId = 10;
  int _nextOrderId = 50;

  static const List<String> availableImageGallery = [
    'assets/images/intro_slide_1.jpg',
    'assets/images/intro_slide_2.jpg',
    'assets/images/intro_slide_3.jpg',
    'assets/images/banner_street_2026.jpg',
    'assets/images/banner_flash_sale.jpg',
    'assets/images/banner_new_season.jpg',
    'assets/images/prod_la.png',
    'assets/images/prod_brooklyn.png',
    'assets/images/prod_ny.png',
    'assets/images/prod_jordan.png',
    'assets/images/prod_essentials.png',
    'assets/images/prod_nike.png',
    'assets/images/prod_adidas.png',
    'assets/images/prod_shorts.jpg',
    'assets/images/prod_sweater.jpg',
    'assets/images/prod_sunglasses.jpg',
    'assets/images/prod_watch.jpg',
    'assets/images/prod_denim_jacket.jpg',
    'assets/images/prod_floral_dress.jpg',
    'assets/images/prod_sneakers.jpg',
    'assets/images/prod_crossbody_bag.jpg',
    'assets/images/prod_cargo_pants.jpg',
    'assets/images/prod_black_hoodie.jpg',
    'assets/images/prod_shirt.jpg',
    'assets/images/prod_skirt.jpg',
    'assets/images/prod_activewear.jpg',
    'assets/images/prod_jewelry.jpg',
    'assets/images/prod_belt.jpg',
    'assets/images/prod_socks.jpg',
    'assets/images/cat_tshirt.png',
    'assets/images/cat_hoodie.png',
    'assets/images/cat_dress.png',
    'assets/images/cat_pants.png',
    'assets/images/cat_jacket.png',
    'assets/images/cat_cap.png',
    'assets/images/cat_bag.png',
    'assets/images/cat_shoes.png',
    'assets/images/hero_banner.png',
  ];

  PnStore() {
    _seedInitialData();
    _initPersistenceAndSync();
  }

  Future<void> _initPersistenceAndSync() async {
    await _restoreSession();
    await _restoreStoreData();
    _readyToPersist = true;
    notifyListeners();
    await syncWithBackend();
  }

  @override
  void notifyListeners() {
    super.notifyListeners();
    if (_readyToPersist) {
      _persistStoreData();
    }
  }

  Future<void> _restoreSession() async {
    try {
      // 1. Restore saved accounts (including changed passwords & newly created users)
      final accountsJson = await _sessionChannel.invokeMethod<String>('loadAccounts');
      if (accountsJson != null && accountsJson.isNotEmpty) {
        final decoded = jsonDecode(accountsJson);
        if (decoded is Map<String, dynamic>) {
          for (final entry in decoded.entries) {
            final v = entry.value;
            if (v is Map<String, dynamic>) {
              final email = (v['email'] as String? ?? entry.key).toLowerCase();
              _accounts[email] = _UserAccount(
                id: (v['id'] as num?)?.toInt() ?? 1,
                fullName: (v['fullName'] as String?) ?? 'User',
                email: email,
                password: (v['password'] as String?) ?? '123456',
                role: (v['role'] as String?) ?? 'USER',
              );
            }
          }
        }
      }

      // 2. Restore active login session
      final data = await _sessionChannel.invokeMethod<dynamic>('loadSession');
      if (data is Map && data['isLoggedIn'] == true) {
        userId = (data['userId'] as num?)?.toInt() ?? 1;
        userEmail = (data['userEmail'] as String?) ?? 'vonpanha@gmail.com';
        final acc = _accounts[userEmail.toLowerCase()];
        userName = acc?.fullName ?? (data['userName'] as String?) ?? 'User';
        userRole = acc?.role ?? (data['userRole'] as String?) ?? 'USER';
        isLoggedIn = true;
        notifyListeners();
      }
    } catch (_) {
      // Safe fallback on non-Android platforms or widget tests
    }
  }

  void _persistAccounts() {
    final map = <String, dynamic>{};
    for (final entry in _accounts.entries) {
      map[entry.key] = {
        'id': entry.value.id,
        'fullName': entry.value.fullName,
        'email': entry.value.email,
        'password': entry.value.password,
        'role': entry.value.role,
      };
    }
    _sessionChannel.invokeMethod('saveAccounts', {
      'accountsJson': jsonEncode(map),
    }).catchError((_) => null);
  }

  void _persistSession() {
    _sessionChannel.invokeMethod('saveSession', {
      'userId': userId,
      'userName': userName,
      'userEmail': userEmail,
      'userRole': userRole,
    }).catchError((_) => null);
  }

  void _clearPersistedSession() {
    _sessionChannel.invokeMethod('clearSession').catchError((_) => null);
  }

  Future<void> _restoreStoreData() async {
    try {
      final raw = await _sessionChannel.invokeMethod<String>('loadStoreData', {'key': 'pn_store_v1'});
      if (raw == null || raw.isEmpty) return;
      final map = jsonDecode(raw);
      if (map is! Map<String, dynamic>) return;

      if (map['categories'] is List) {
        final list = (map['categories'] as List).whereType<Map<String, dynamic>>().map((c) {
          return CategoryModel(
            id: (c['id'] as num).toInt(),
            name: c['name'] as String? ?? 'Category',
            shortHomeName: c['shortHomeName'] as String? ?? 'Item',
            iconAsset: c['iconAsset'] as String? ?? 'assets/images/cat_tshirt.png',
            itemCount: (c['itemCount'] as num?)?.toInt() ?? 0,
            group: c['group'] as String? ?? 'Men',
          );
        }).toList();
        if (list.isNotEmpty) {
          final seededCats = List<CategoryModel>.from(categories);
          final existingIds = list.map((e) => e.id).toSet();
          for (final sc in seededCats) {
            if (!existingIds.contains(sc.id)) list.add(sc);
          }
          categories = list;
        }
      }

      if (map['products'] is List) {
        final list = (map['products'] as List).whereType<Map<String, dynamic>>().map(_productFromMap).toList();
        if (list.isNotEmpty) {
          final seededProds = List<ProductModel>.from(products);
          final existingIds = list.map((e) => e.id).toSet();
          for (final sp in seededProds) {
            if (!existingIds.contains(sp.id)) list.add(sp);
          }
          products = list;
        }
      }

      if (map['promotions'] is List) {
        promotions = (map['promotions'] as List).whereType<Map<String, dynamic>>().map((p) {
          return PromotionModel(
            id: (p['id'] as num).toInt(),
            title: p['title'] as String? ?? '',
            subtitle: p['subtitle'] as String? ?? '',
            code: p['code'] as String? ?? 'PN10',
            discountPercent: (p['discountPercent'] as num?)?.toInt() ?? 10,
            imageAsset: p['imageAsset'] as String? ?? 'assets/images/hero_banner.png',
            isActive: p['isActive'] as bool? ?? true,
          );
        }).toList();
      }

      if (map['introSlides'] is List) {
        final list = (map['introSlides'] as List).whereType<Map<String, dynamic>>().map(_slideFromMap).toList();
        if (list.isNotEmpty) introSlides = list;
      }

      if (map['homeBanners'] is List) {
        final list = (map['homeBanners'] as List).whereType<Map<String, dynamic>>().map(_slideFromMap).toList();
        if (list.isNotEmpty) homeBanners = list;
      }

      if (map['wishlistIds'] is List) {
        wishlistIds
          ..clear()
          ..addAll((map['wishlistIds'] as List).whereType<num>().map((n) => n.toInt()));
      }

      if (map['addresses'] is List) {
        final list = (map['addresses'] as List).whereType<Map<String, dynamic>>().map((a) {
          return AddressModel(
            id: (a['id'] as num).toInt(),
            fullName: a['fullName'] as String? ?? userName,
            phone: a['phone'] as String? ?? '+855 12 345 678',
            address: a['address'] as String? ?? '',
            isDefault: a['isDefault'] as bool? ?? false,
          );
        }).toList();
        if (list.isNotEmpty) addresses = list;
      }

      if (map['orders'] is List) {
        orders = (map['orders'] as List).whereType<Map<String, dynamic>>().map((o) {
          final rawItems = (o['items'] is List) ? (o['items'] as List).whereType<Map<String, dynamic>>() : const <Map<String, dynamic>>[];
          final lineItems = rawItems.map((it) {
            final prodMap = it['product'];
            final prod = prodMap is Map<String, dynamic>
                ? _productFromMap(prodMap)
                : products.first;
            return OrderLineItem(
              product: prod,
              selectedSize: it['selectedSize'] as String? ?? 'L',
              selectedColor: it['selectedColor'] as String? ?? 'Black',
              quantity: (it['quantity'] as num?)?.toInt() ?? 1,
              unitPrice: (it['unitPrice'] as num?)?.toDouble() ?? prod.price,
            );
          }).toList();
          return OrderEntry(
            id: (o['id'] as num).toInt(),
            orderCode: o['orderCode'] as String? ?? '#PN20260000',
            dateText: o['dateText'] as String? ?? '',
            status: o['status'] as String? ?? 'Pending',
            subtotal: (o['subtotal'] as num?)?.toDouble() ?? 0.0,
            shippingFee: (o['shippingFee'] as num?)?.toDouble() ?? 0.0,
            totalAmount: (o['totalAmount'] as num?)?.toDouble() ?? 0.0,
            paymentMethod: o['paymentMethod'] as String? ?? 'ABA Pay',
            shippingAddress: o['shippingAddress'] as String? ?? '',
            items: lineItems,
            extraCountDisplay: (o['extraCountDisplay'] as num?)?.toInt() ?? 0,
          );
        }).toList();
      }

      _nextCategoryId = (map['nextCategoryId'] as num?)?.toInt() ?? _nextCategoryId;
      _nextProductId = (map['nextProductId'] as num?)?.toInt() ?? _nextProductId;
      _nextPromotionId = (map['nextPromotionId'] as num?)?.toInt() ?? _nextPromotionId;
      _nextSlideId = (map['nextSlideId'] as num?)?.toInt() ?? _nextSlideId;
      _nextOrderId = (map['nextOrderId'] as num?)?.toInt() ?? _nextOrderId;
      _hasLocalStoreData = true;
    } catch (_) {
      // Safe fallback to seeded defaults
    }
  }

  void _persistStoreData() {
    try {
      final payload = {
        'categories': categories
            .map((c) => {
                  'id': c.id,
                  'name': c.name,
                  'shortHomeName': c.shortHomeName,
                  'iconAsset': c.iconAsset,
                  'itemCount': c.itemCount,
                  'group': c.group,
                })
            .toList(),
        'products': products.map(_productToMap).toList(),
        'promotions': promotions
            .map((p) => {
                  'id': p.id,
                  'title': p.title,
                  'subtitle': p.subtitle,
                  'code': p.code,
                  'discountPercent': p.discountPercent,
                  'imageAsset': p.imageAsset,
                  'isActive': p.isActive,
                })
            .toList(),
        'introSlides': introSlides.map(_slideToMap).toList(),
        'homeBanners': homeBanners.map(_slideToMap).toList(),
        'wishlistIds': wishlistIds.toList(),
        'addresses': addresses
            .map((a) => {
                  'id': a.id,
                  'fullName': a.fullName,
                  'phone': a.phone,
                  'address': a.address,
                  'isDefault': a.isDefault,
                })
            .toList(),
        'orders': orders
            .map((o) => {
                  'id': o.id,
                  'orderCode': o.orderCode,
                  'dateText': o.dateText,
                  'status': o.status,
                  'subtotal': o.subtotal,
                  'shippingFee': o.shippingFee,
                  'totalAmount': o.totalAmount,
                  'paymentMethod': o.paymentMethod,
                  'shippingAddress': o.shippingAddress,
                  'extraCountDisplay': o.extraCountDisplay,
                  'items': o.items
                      .map((it) => {
                            'product': _productToMap(it.product),
                            'selectedSize': it.selectedSize,
                            'selectedColor': it.selectedColor,
                            'quantity': it.quantity,
                            'unitPrice': it.unitPrice,
                          })
                      .toList(),
                })
            .toList(),
        'nextCategoryId': _nextCategoryId,
        'nextProductId': _nextProductId,
        'nextPromotionId': _nextPromotionId,
        'nextSlideId': _nextSlideId,
        'nextOrderId': _nextOrderId,
      };
      _sessionChannel.invokeMethod('saveStoreData', {
        'key': 'pn_store_v1',
        'json': jsonEncode(payload),
      }).catchError((_) => null);
    } catch (_) {}
  }

  Map<String, dynamic> _productToMap(ProductModel p) => {
        'id': p.id,
        'categoryId': p.categoryId,
        'categoryName': p.categoryName,
        'name': p.name,
        'description': p.description,
        'price': p.price,
        'originalPrice': p.originalPrice,
        'discountPercent': p.discountPercent,
        'rating': p.rating,
        'reviewCount': p.reviewCount,
        'imageAsset': p.imageAsset,
        'sizes': p.sizes,
        'colors': p.colors.map((c) => {'name': c.name, 'argb': c.color.toARGB32()}).toList(),
        'isPopular': p.isPopular,
        'gender': p.gender,
      };

  ProductModel _productFromMap(Map<String, dynamic> m) {
    final rawColors = m['colors'];
    final parsedColors = (rawColors is List)
        ? rawColors.whereType<Map<String, dynamic>>().map((c) {
            return ColorSwatchOption(
              name: c['name'] as String? ?? 'Black',
              color: Color((c['argb'] as num?)?.toInt() ?? 0xFF18181B),
            );
          }).toList()
        : const [ColorSwatchOption(name: 'Black', color: Color(0xFF18181B))];
    return ProductModel(
      id: (m['id'] as num).toInt(),
      categoryId: (m['categoryId'] as num?)?.toInt() ?? 1,
      categoryName: m['categoryName'] as String? ?? 'T-Shirts',
      name: m['name'] as String? ?? 'Product',
      description: m['description'] as String? ?? '',
      price: (m['price'] as num?)?.toDouble() ?? 10.0,
      originalPrice: (m['originalPrice'] as num?)?.toDouble() ?? 12.0,
      discountPercent: (m['discountPercent'] as num?)?.toInt() ?? 0,
      rating: (m['rating'] as num?)?.toDouble() ?? 4.8,
      reviewCount: (m['reviewCount'] as num?)?.toInt() ?? 10,
      imageAsset: m['imageAsset'] as String? ?? 'assets/images/prod_la.png',
      sizes: (m['sizes'] is List) ? (m['sizes'] as List).map((e) => e.toString()).toList() : const ['S', 'M', 'L', 'XL'],
      colors: parsedColors.isEmpty ? const [ColorSwatchOption(name: 'Black', color: Color(0xFF18181B))] : parsedColors,
      isPopular: m['isPopular'] as bool? ?? false,
      gender: m['gender'] as String? ?? 'Unisex',
    );
  }

  Map<String, dynamic> _slideToMap(SlideBannerModel s) => {
        'id': s.id,
        'tag': s.tag,
        'title': s.title,
        'subtitle': s.subtitle,
        'imageAsset': s.imageAsset,
        'isFullImage': s.isFullImage,
      };

  SlideBannerModel _slideFromMap(Map<String, dynamic> m) => SlideBannerModel(
        id: (m['id'] as num).toInt(),
        tag: m['tag'] as String? ?? '',
        title: m['title'] as String? ?? '',
        subtitle: m['subtitle'] as String? ?? '',
        imageAsset: m['imageAsset'] as String? ?? 'assets/images/hero_banner.png',
        isFullImage: m['isFullImage'] as bool? ?? false,
      );

  void _seedInitialData() {
    categories = [
      const CategoryModel(id: 1, name: 'T-Shirts', shortHomeName: 'T-Shirt', iconAsset: 'assets/images/cat_tshirt.png', itemCount: 120, group: 'Men'),
      const CategoryModel(id: 2, name: 'Hoodies', shortHomeName: 'Hoodie', iconAsset: 'assets/images/cat_hoodie.png', itemCount: 98, group: 'Men'),
      const CategoryModel(id: 3, name: 'Dresses', shortHomeName: 'Dress', iconAsset: 'assets/images/cat_dress.png', itemCount: 72, group: 'Women'),
      const CategoryModel(id: 4, name: 'Pants', shortHomeName: 'Pants', iconAsset: 'assets/images/cat_pants.png', itemCount: 85, group: 'Men'),
      const CategoryModel(id: 5, name: 'Jackets', shortHomeName: 'Jacket', iconAsset: 'assets/images/cat_jacket.png', itemCount: 60, group: 'Men'),
      const CategoryModel(id: 6, name: 'Caps', shortHomeName: 'Cap', iconAsset: 'assets/images/cat_cap.png', itemCount: 40, group: 'Accessories'),
      const CategoryModel(id: 7, name: 'Bags', shortHomeName: 'Bag', iconAsset: 'assets/images/cat_bag.png', itemCount: 38, group: 'Accessories'),
      const CategoryModel(id: 8, name: 'Shoes', shortHomeName: 'Shoes', iconAsset: 'assets/images/cat_shoes.png', itemCount: 75, group: 'Accessories'),
      const CategoryModel(id: 9, name: 'Shorts', shortHomeName: 'Shorts', iconAsset: 'assets/images/prod_shorts.jpg', itemCount: 54, group: 'Men'),
      const CategoryModel(id: 10, name: 'Sweaters', shortHomeName: 'Sweater', iconAsset: 'assets/images/prod_sweater.jpg', itemCount: 46, group: 'Women'),
      const CategoryModel(id: 11, name: 'Glasses', shortHomeName: 'Glasses', iconAsset: 'assets/images/prod_sunglasses.jpg', itemCount: 32, group: 'Accessories'),
      const CategoryModel(id: 12, name: 'Watches', shortHomeName: 'Watch', iconAsset: 'assets/images/prod_watch.jpg', itemCount: 28, group: 'Accessories'),
      const CategoryModel(id: 13, name: 'Shirts', shortHomeName: 'Shirt', iconAsset: 'assets/images/prod_shirt.jpg', itemCount: 64, group: 'Men'),
      const CategoryModel(id: 14, name: 'Skirts', shortHomeName: 'Skirt', iconAsset: 'assets/images/prod_skirt.jpg', itemCount: 52, group: 'Women'),
      const CategoryModel(id: 15, name: 'Activewear', shortHomeName: 'Active', iconAsset: 'assets/images/prod_activewear.jpg', itemCount: 48, group: 'Men'),
      const CategoryModel(id: 16, name: 'Jewelry', shortHomeName: 'Jewelry', iconAsset: 'assets/images/prod_jewelry.jpg', itemCount: 36, group: 'Accessories'),
      const CategoryModel(id: 17, name: 'Belts', shortHomeName: 'Belt', iconAsset: 'assets/images/prod_belt.jpg', itemCount: 30, group: 'Accessories'),
      const CategoryModel(id: 18, name: 'Socks', shortHomeName: 'Socks', iconAsset: 'assets/images/prod_socks.jpg', itemCount: 44, group: 'Accessories'),
    ];

    promotions = [
      const PromotionModel(
        id: 1,
        title: 'Grand Opening 20% OFF',
        subtitle: 'Use code PN20 at checkout for 20% off your order',
        code: 'PN20',
        discountPercent: 20,
        imageAsset: 'assets/images/hero_banner.png',
        isActive: true,
      ),
      const PromotionModel(
        id: 2,
        title: 'Weekend Flash Sale 15%',
        subtitle: 'Save 15% on Hoodies & Streetwear with WEEKEND15',
        code: 'WEEKEND15',
        discountPercent: 15,
        imageAsset: 'assets/images/prod_brooklyn.png',
        isActive: true,
      ),
      const PromotionModel(
        id: 3,
        title: 'VIP Member 10% Discount',
        subtitle: 'Extra 10% off all new arrivals with code VIP10',
        code: 'VIP10',
        discountPercent: 10,
        imageAsset: 'assets/images/prod_la.png',
        isActive: true,
      ),
    ];

    introSlides = [
      const SlideBannerModel(
        id: 1,
        tag: 'PN-FASHION • 2026',
        title: 'Wear Your Style\nEvery Single Day',
        subtitle: 'Trendy streetwear, oversized tees & fresh outfits made for you.',
        imageAsset: 'assets/images/intro_slide_1.jpg',
      ),
      const SlideBannerModel(
        id: 2,
        tag: 'HOT DEALS • UP TO 25% OFF',
        title: 'Curated Fits &\nEveryday Essentials',
        subtitle: 'Mix hoodies, sneakers, watches & shades with free shipping from \$30.',
        imageAsset: 'assets/images/intro_slide_2.jpg',
      ),
      const SlideBannerModel(
        id: 3,
        tag: 'FAST & EASY SHOPPING',
        title: 'Pay Smoothly,\nDelivered to You',
        subtitle: 'Checkout easily with ABA, Wing or COD and track every order live.',
        imageAsset: 'assets/images/intro_slide_3.jpg',
      ),
    ];

    homeBanners = [
      const SlideBannerModel(
        id: 101,
        tag: 'NEW ARRIVAL 2026',
        title: 'URBAN\nSTREET STYLE',
        subtitle: 'Oversized Tees, Denim & Fresh Fits',
        imageAsset: 'assets/images/banner_street_2026.jpg',
        isFullImage: true,
      ),
      const SlideBannerModel(
        id: 102,
        tag: 'WEEKEND FLASH SALE',
        title: 'UP TO 25%\nOFF HOODIES',
        subtitle: 'Use code PN20 • Free shipping from \$30',
        imageAsset: 'assets/images/banner_flash_sale.jpg',
        isFullImage: true,
      ),
      const SlideBannerModel(
        id: 103,
        tag: 'TRENDY • MODERN',
        title: 'NEW SEASON\nCOLLECTION',
        subtitle: 'Chic Dresses, Bags & Accessories',
        imageAsset: 'assets/images/banner_new_season.jpg',
        isFullImage: true,
      ),
    ];

    products = [
      ProductModel(
        id: 1,
        categoryId: 1,
        categoryName: 'T-Shirts',
        name: 'T-Shirt Los Angeles',
        description: 'Premium breathable cotton Los Angeles California streetwear tee with a relaxed silhouette and soft ribbed crew neck.',
        price: 8.00,
        originalPrice: 10.00,
        discountPercent: 20,
        rating: 4.8,
        reviewCount: 120,
        imageAsset: 'assets/images/prod_la.png',
        sizes: ['S', 'M', 'L', 'XL', 'XXL'],
        colors: [
          ColorSwatchOption(name: 'Black', color: Color(0xFF18181B)),
          ColorSwatchOption(name: 'White', color: Color(0xFFF9FAFB)),
          ColorSwatchOption(name: 'Gray', color: Color(0xFF6B7280)),
        ],
        isPopular: true,
        gender: 'Unisex',
      ),
      ProductModel(
        id: 2,
        categoryId: 2,
        categoryName: 'Hoodies',
        name: 'Hoodie Brooklyn',
        description: 'Cozy fleece-lined Brooklyn New York hoodie crafted with heavyweight cotton blend, front pouch pocket, and warm hood.',
        price: 16.00,
        originalPrice: 19.00,
        discountPercent: 15,
        rating: 4.7,
        reviewCount: 95,
        imageAsset: 'assets/images/prod_brooklyn.png',
        sizes: ['S', 'M', 'L', 'XL', 'XXL'],
        colors: [
          ColorSwatchOption(name: 'Gray', color: Color(0xFFB8BCC2)),
          ColorSwatchOption(name: 'Black', color: Color(0xFF18181B)),
          ColorSwatchOption(name: 'Navy', color: Color(0xFF1E293B)),
        ],
        isPopular: true,
        gender: 'Unisex',
      ),
      ProductModel(
        id: 3,
        categoryId: 1,
        categoryName: 'T-Shirts',
        name: 'T-Shirt NY',
        description: 'Crisp white oversized tee featuring bold NY emblem on breathable heavyweight combed cotton.',
        price: 9.00,
        originalPrice: 12.00,
        discountPercent: 25,
        rating: 4.7,
        reviewCount: 87,
        imageAsset: 'assets/images/prod_ny.png',
        sizes: ['S', 'M', 'L', 'XL', 'XXL'],
        colors: [
          ColorSwatchOption(name: 'White', color: Color(0xFFF9FAFB)),
          ColorSwatchOption(name: 'Black', color: Color(0xFF18181B)),
        ],
        isPopular: false,
        gender: 'Men',
      ),
      ProductModel(
        id: 4,
        categoryId: 1,
        categoryName: 'T-Shirts',
        name: 'T-Shirt Jordan',
        description: 'Sport-inspired cotton graphic T-shirt tailored for everyday movement and urban style.',
        price: 10.00,
        originalPrice: 13.00,
        discountPercent: 23,
        rating: 4.6,
        reviewCount: 73,
        imageAsset: 'assets/images/prod_jordan.png',
        sizes: ['S', 'M', 'L', 'XL', 'XXL'],
        colors: [
          ColorSwatchOption(name: 'Black', color: Color(0xFF18181B)),
          ColorSwatchOption(name: 'White', color: Color(0xFFF9FAFB)),
        ],
        isPopular: false,
        gender: 'Men',
      ),
      ProductModel(
        id: 5,
        categoryId: 1,
        categoryName: 'T-Shirts',
        name: 'T-Shirt Essentials',
        description: 'Minimalist warm beige oversized tee in smooth heavyweight cotton jersey.',
        price: 11.00,
        originalPrice: 14.00,
        discountPercent: 21,
        rating: 4.7,
        reviewCount: 66,
        imageAsset: 'assets/images/prod_essentials.png',
        sizes: ['S', 'M', 'L', 'XL', 'XXL'],
        colors: [
          ColorSwatchOption(name: 'Sand', color: Color(0xFFD6BFA9)),
          ColorSwatchOption(name: 'Black', color: Color(0xFF18181B)),
          ColorSwatchOption(name: 'White', color: Color(0xFFF9FAFB)),
        ],
        isPopular: true,
        gender: 'Women',
      ),
      ProductModel(
        id: 6,
        categoryId: 1,
        categoryName: 'T-Shirts',
        name: 'T-Shirt Nike',
        description: 'Classic athletic crew-neck tee in soft moisture-wicking cotton blend.',
        price: 10.50,
        originalPrice: 13.00,
        discountPercent: 19,
        rating: 4.8,
        reviewCount: 112,
        imageAsset: 'assets/images/prod_nike.png',
        sizes: ['S', 'M', 'L', 'XL', 'XXL'],
        colors: [
          ColorSwatchOption(name: 'White', color: Color(0xFFF9FAFB)),
          ColorSwatchOption(name: 'Black', color: Color(0xFF18181B)),
        ],
        isPopular: false,
        gender: 'Unisex',
      ),
      ProductModel(
        id: 7,
        categoryId: 1,
        categoryName: 'T-Shirts',
        name: 'T-Shirt Adidas',
        description: 'Iconic trefoil black streetwear tee with durable screen print and relaxed fit.',
        price: 10.00,
        originalPrice: 12.50,
        discountPercent: 20,
        rating: 4.8,
        reviewCount: 98,
        imageAsset: 'assets/images/prod_adidas.png',
        sizes: ['S', 'M', 'L', 'XL', 'XXL'],
        colors: [
          ColorSwatchOption(name: 'Black', color: Color(0xFF18181B)),
          ColorSwatchOption(name: 'White', color: Color(0xFFF9FAFB)),
        ],
        isPopular: false,
        gender: 'Unisex',
      ),
      ProductModel(
        id: 8,
        categoryId: 3,
        categoryName: 'Dresses',
        name: 'Summer Rose Dress',
        description: 'Flattering fit-and-flare sleeveless rose pink dress designed for effortless daytime and evening wear.',
        price: 18.00,
        originalPrice: 22.00,
        discountPercent: 18,
        rating: 4.9,
        reviewCount: 72,
        imageAsset: 'assets/images/cat_dress.png',
        sizes: ['S', 'M', 'L', 'XL'],
        colors: [
          ColorSwatchOption(name: 'Pink', color: Color(0xFFEC1C61)),
          ColorSwatchOption(name: 'White', color: Color(0xFFF9FAFB)),
        ],
        isPopular: true,
        gender: 'Women',
      ),
      ProductModel(
        id: 9,
        categoryId: 4,
        categoryName: 'Pants',
        name: 'Classic Indigo Jeans',
        description: 'Straight-leg dark wash denim pants with subtle stretch and classic 5-pocket construction.',
        price: 15.00,
        originalPrice: 19.00,
        discountPercent: 21,
        rating: 4.8,
        reviewCount: 85,
        imageAsset: 'assets/images/cat_pants.png',
        sizes: ['S', 'M', 'L', 'XL', 'XXL'],
        colors: [
          ColorSwatchOption(name: 'Indigo', color: Color(0xFF1E3A5F)),
          ColorSwatchOption(name: 'Black', color: Color(0xFF18181B)),
        ],
        isPopular: true,
        gender: 'Men',
      ),
      ProductModel(
        id: 10,
        categoryId: 5,
        categoryName: 'Jackets',
        name: 'Varsity Bomber Jacket',
        description: 'Sleek zip-front black bomber jacket with embroidered chest emblem and ribbed collar.',
        price: 22.00,
        originalPrice: 28.00,
        discountPercent: 21,
        rating: 4.7,
        reviewCount: 60,
        imageAsset: 'assets/images/cat_jacket.png',
        sizes: ['M', 'L', 'XL', 'XXL'],
        colors: [
          ColorSwatchOption(name: 'Black', color: Color(0xFF18181B)),
          ColorSwatchOption(name: 'Olive', color: Color(0xFF2D3A30)),
        ],
        isPopular: true,
        gender: 'Unisex',
      ),
      ProductModel(
        id: 11,
        categoryId: 6,
        categoryName: 'Caps',
        name: 'Classic Baseball Cap',
        description: 'Structured 6-panel navy cap with contrast brim trim and adjustable strap.',
        price: 6.50,
        originalPrice: 8.00,
        discountPercent: 19,
        rating: 4.9,
        reviewCount: 40,
        imageAsset: 'assets/images/cat_cap.png',
        sizes: ['S', 'M', 'L'],
        colors: [
          ColorSwatchOption(name: 'Navy', color: Color(0xFF1E293B)),
          ColorSwatchOption(name: 'Black', color: Color(0xFF18181B)),
        ],
        isPopular: false,
        gender: 'Unisex',
      ),
      ProductModel(
        id: 12,
        categoryId: 7,
        categoryName: 'Bags',
        name: 'Mini Leather Handbag',
        description: 'Structured black vegan-leather shoulder handbag with top handle and magnetic closure.',
        price: 19.50,
        originalPrice: 24.00,
        discountPercent: 19,
        rating: 4.8,
        reviewCount: 38,
        imageAsset: 'assets/images/cat_bag.png',
        sizes: ['S', 'M', 'L'],
        colors: [
          ColorSwatchOption(name: 'Black', color: Color(0xFF18181B)),
          ColorSwatchOption(name: 'Cream', color: Color(0xFFF5F0E6)),
        ],
        isPopular: false,
        gender: 'Women',
      ),
      ProductModel(
        id: 13,
        categoryId: 8,
        categoryName: 'Shoes',
        name: 'Cloud White Sneakers',
        description: 'Minimalist platform white street sneakers with cushioned footbed for all-day comfort.',
        price: 24.00,
        originalPrice: 30.00,
        discountPercent: 20,
        rating: 4.9,
        reviewCount: 75,
        imageAsset: 'assets/images/cat_shoes.png',
        sizes: ['S', 'M', 'L', 'XL'],
        colors: [
          ColorSwatchOption(name: 'White', color: Color(0xFFFFFFFF)),
          ColorSwatchOption(name: 'Black', color: Color(0xFF18181B)),
        ],
        isPopular: true,
        gender: 'Unisex',
      ),
      ProductModel(
        id: 14,
        categoryId: 2,
        categoryName: 'Hoodies',
        name: 'Navy Zip Street Hoodie',
        description: 'Varsity lettered navy blue hoodie in brushed cotton fleece.',
        price: 17.50,
        originalPrice: 21.00,
        discountPercent: 17,
        rating: 4.8,
        reviewCount: 64,
        imageAsset: 'assets/images/cat_hoodie.png',
        sizes: ['S', 'M', 'L', 'XL', 'XXL'],
        colors: [
          ColorSwatchOption(name: 'Navy', color: Color(0xFF1E293B)),
          ColorSwatchOption(name: 'Gray', color: Color(0xFFB8BCC2)),
        ],
        isPopular: false,
        gender: 'Men',
      ),
      ProductModel(
        id: 15,
        categoryId: 9,
        categoryName: 'Shorts',
        name: 'Urban Cargo Shorts',
        description: 'Relaxed khaki streetwear cargo shorts with deep side pockets and breathable cotton twill.',
        price: 12.50,
        originalPrice: 16.00,
        discountPercent: 22,
        rating: 4.8,
        reviewCount: 54,
        imageAsset: 'assets/images/prod_shorts.jpg',
        sizes: ['S', 'M', 'L', 'XL'],
        colors: [
          ColorSwatchOption(name: 'Khaki', color: Color(0xFFC2B280)),
          ColorSwatchOption(name: 'Black', color: Color(0xFF18181B)),
        ],
        isPopular: true,
        gender: 'Men',
      ),
      ProductModel(
        id: 16,
        categoryId: 10,
        categoryName: 'Sweaters',
        name: 'Cream Knit Pullover',
        description: 'Cozy ribbed-knit crewneck sweater in warm cream cotton blend for effortless layering.',
        price: 18.00,
        originalPrice: 23.00,
        discountPercent: 22,
        rating: 4.9,
        reviewCount: 82,
        imageAsset: 'assets/images/prod_sweater.jpg',
        sizes: ['S', 'M', 'L', 'XL'],
        colors: [
          ColorSwatchOption(name: 'Cream', color: Color(0xFFF5F0E6)),
          ColorSwatchOption(name: 'Pink', color: Color(0xFFF46293)),
        ],
        isPopular: true,
        gender: 'Women',
      ),
      ProductModel(
        id: 17,
        categoryId: 11,
        categoryName: 'Glasses',
        name: 'Retro Matte Sunglasses',
        description: 'UV400 matte black fashion sunglasses with sleek vintage square frame.',
        price: 9.50,
        originalPrice: 13.00,
        discountPercent: 27,
        rating: 4.7,
        reviewCount: 41,
        imageAsset: 'assets/images/prod_sunglasses.jpg',
        sizes: ['One Size'],
        colors: [
          ColorSwatchOption(name: 'Black', color: Color(0xFF18181B)),
          ColorSwatchOption(name: 'Tortoise', color: Color(0xFF78350F)),
        ],
        isPopular: true,
        gender: 'Unisex',
      ),
      ProductModel(
        id: 18,
        categoryId: 12,
        categoryName: 'Watches',
        name: 'Minimalist Rose Watch',
        description: 'Elegant rose-gold case fashion wristwatch with cream dial and soft black leather strap.',
        price: 26.00,
        originalPrice: 34.00,
        discountPercent: 24,
        rating: 4.9,
        reviewCount: 59,
        imageAsset: 'assets/images/prod_watch.jpg',
        sizes: ['One Size'],
        colors: [
          ColorSwatchOption(name: 'Rose Gold', color: Color(0xFFE11D48)),
          ColorSwatchOption(name: 'Black', color: Color(0xFF18181B)),
        ],
        isPopular: true,
        gender: 'Unisex',
      ),
      ProductModel(
        id: 19,
        categoryId: 5,
        categoryName: 'Jackets',
        name: 'Vintage Denim Jacket',
        description: 'Classic light-wash blue denim streetwear jacket with chest flap pockets and silver buttons.',
        price: 24.50,
        originalPrice: 30.00,
        discountPercent: 18,
        rating: 4.9,
        reviewCount: 91,
        imageAsset: 'assets/images/prod_denim_jacket.jpg',
        sizes: ['S', 'M', 'L', 'XL'],
        colors: [
          ColorSwatchOption(name: 'Light Blue', color: Color(0xFF60A5FA)),
          ColorSwatchOption(name: 'Indigo', color: Color(0xFF1E3A5F)),
        ],
        isPopular: true,
        gender: 'Unisex',
      ),
      ProductModel(
        id: 20,
        categoryId: 3,
        categoryName: 'Dresses',
        name: 'Blush Floral Midi Dress',
        description: 'Chic pastel blush-pink summer midi dress with delicate tonal floral pattern.',
        price: 21.00,
        originalPrice: 27.00,
        discountPercent: 22,
        rating: 4.9,
        reviewCount: 68,
        imageAsset: 'assets/images/prod_floral_dress.jpg',
        sizes: ['S', 'M', 'L', 'XL'],
        colors: [
          ColorSwatchOption(name: 'Blush Pink', color: Color(0xFFF9A8D4)),
          ColorSwatchOption(name: 'White', color: Color(0xFFF9FAFB)),
        ],
        isPopular: true,
        gender: 'Women',
      ),
      ProductModel(
        id: 21,
        categoryId: 8,
        categoryName: 'Shoes',
        name: 'Blush Low-Top Sneakers',
        description: 'Trendy white leather and soft pastel-pink suede streetwear sneakers with cushioned sole.',
        price: 27.50,
        originalPrice: 35.00,
        discountPercent: 21,
        rating: 4.9,
        reviewCount: 104,
        imageAsset: 'assets/images/prod_sneakers.jpg',
        sizes: ['37', '38', '39', '40', '41', '42'],
        colors: [
          ColorSwatchOption(name: 'White/Pink', color: Color(0xFFFBCFE8)),
          ColorSwatchOption(name: 'White', color: Color(0xFFFFFFFF)),
        ],
        isPopular: true,
        gender: 'Unisex',
      ),
      ProductModel(
        id: 22,
        categoryId: 7,
        categoryName: 'Bags',
        name: 'Noir Crossbody Bag',
        description: 'Sleek minimalist matte black leather crossbody shoulder bag with silver clasp.',
        price: 19.00,
        originalPrice: 25.00,
        discountPercent: 24,
        rating: 4.8,
        reviewCount: 47,
        imageAsset: 'assets/images/prod_crossbody_bag.jpg',
        sizes: ['One Size'],
        colors: [
          ColorSwatchOption(name: 'Black', color: Color(0xFF18181B)),
          ColorSwatchOption(name: 'Cream', color: Color(0xFFF5F0E6)),
        ],
        isPopular: true,
        gender: 'Women',
      ),
      ProductModel(
        id: 23,
        categoryId: 2,
        categoryName: 'Hoodies',
        name: 'Shadow Oversized Hoodie',
        description: 'Heavyweight matte-black streetwear pullover hoodie with dropped shoulders and cozy fleece lining.',
        price: 18.50,
        originalPrice: 23.00,
        discountPercent: 20,
        rating: 4.9,
        reviewCount: 112,
        imageAsset: 'assets/images/prod_black_hoodie.jpg',
        sizes: ['S', 'M', 'L', 'XL', 'XXL'],
        colors: [
          ColorSwatchOption(name: 'Black', color: Color(0xFF18181B)),
          ColorSwatchOption(name: 'Charcoal', color: Color(0xFF374151)),
        ],
        isPopular: true,
        gender: 'Unisex',
      ),
      ProductModel(
        id: 24,
        categoryId: 2,
        categoryName: 'Hoodies',
        name: 'Street Fleece Pullover',
        description: 'Everyday brushed cotton pullover hoodie designed for relaxed urban comfort.',
        price: 15.50,
        originalPrice: 19.00,
        discountPercent: 18,
        rating: 4.7,
        reviewCount: 64,
        imageAsset: 'assets/images/prod_brooklyn.png',
        sizes: ['S', 'M', 'L', 'XL'],
        colors: [
          ColorSwatchOption(name: 'Heather Gray', color: Color(0xFF9CA3AF)),
          ColorSwatchOption(name: 'Black', color: Color(0xFF18181B)),
        ],
        isPopular: false,
        gender: 'Unisex',
      ),
      ProductModel(
        id: 25,
        categoryId: 4,
        categoryName: 'Pants',
        name: 'Olive Street Cargo Pants',
        description: 'Relaxed-fit olive green utility cargo pants with multi-pocket styling and adjustable cuffs.',
        price: 17.00,
        originalPrice: 22.00,
        discountPercent: 23,
        rating: 4.9,
        reviewCount: 93,
        imageAsset: 'assets/images/prod_cargo_pants.jpg',
        sizes: ['S', 'M', 'L', 'XL', 'XXL'],
        colors: [
          ColorSwatchOption(name: 'Olive', color: Color(0xFF4B553B)),
          ColorSwatchOption(name: 'Black', color: Color(0xFF18181B)),
        ],
        isPopular: true,
        gender: 'Unisex',
      ),
      ProductModel(
        id: 26,
        categoryId: 4,
        categoryName: 'Pants',
        name: 'Relaxed Wide-Leg Denim',
        description: 'Vintage-inspired wide-leg indigo jeans with durable cotton twill and relaxed drape.',
        price: 16.50,
        originalPrice: 21.00,
        discountPercent: 21,
        rating: 4.8,
        reviewCount: 58,
        imageAsset: 'assets/images/cat_pants.png',
        sizes: ['S', 'M', 'L', 'XL'],
        colors: [
          ColorSwatchOption(name: 'Indigo', color: Color(0xFF1E3A5F)),
          ColorSwatchOption(name: 'Black', color: Color(0xFF18181B)),
        ],
        isPopular: false,
        gender: 'Unisex',
      ),
      ProductModel(
        id: 27,
        categoryId: 3,
        categoryName: 'Dresses',
        name: 'Rose Satin Evening Dress',
        description: 'Elegant rose-pink silhouette dress with smooth sheen finish for evening outings.',
        price: 23.00,
        originalPrice: 29.00,
        discountPercent: 21,
        rating: 4.9,
        reviewCount: 74,
        imageAsset: 'assets/images/cat_dress.png',
        sizes: ['S', 'M', 'L', 'XL'],
        colors: [
          ColorSwatchOption(name: 'Rose Pink', color: Color(0xFFEC4899)),
          ColorSwatchOption(name: 'White', color: Color(0xFFF9FAFB)),
        ],
        isPopular: false,
        gender: 'Women',
      ),
      ProductModel(
        id: 28,
        categoryId: 3,
        categoryName: 'Dresses',
        name: 'Pastel Garden Sundress',
        description: 'Lightweight breathable pastel sundress with flattering waist tie and airy hem.',
        price: 19.50,
        originalPrice: 25.00,
        discountPercent: 22,
        rating: 4.8,
        reviewCount: 62,
        imageAsset: 'assets/images/prod_floral_dress.jpg',
        sizes: ['S', 'M', 'L'],
        colors: [
          ColorSwatchOption(name: 'Blush', color: Color(0xFFF9A8D4)),
          ColorSwatchOption(name: 'Cream', color: Color(0xFFF5F0E6)),
        ],
        isPopular: false,
        gender: 'Women',
      ),
      ProductModel(
        id: 29,
        categoryId: 5,
        categoryName: 'Jackets',
        name: 'Streetwear Utility Jacket',
        description: 'Weather-resistant matte black zip jacket with sleek urban pockets and stand collar.',
        price: 25.00,
        originalPrice: 32.00,
        discountPercent: 22,
        rating: 4.8,
        reviewCount: 51,
        imageAsset: 'assets/images/cat_jacket.png',
        sizes: ['M', 'L', 'XL', 'XXL'],
        colors: [
          ColorSwatchOption(name: 'Black', color: Color(0xFF18181B)),
          ColorSwatchOption(name: 'Olive', color: Color(0xFF4B553B)),
        ],
        isPopular: false,
        gender: 'Men',
      ),
      ProductModel(
        id: 30,
        categoryId: 5,
        categoryName: 'Jackets',
        name: 'Washed Retro Trucker Jacket',
        description: 'Classic stone-washed denim trucker jacket crafted from heavyweight 100% cotton denim.',
        price: 26.00,
        originalPrice: 33.00,
        discountPercent: 21,
        rating: 4.9,
        reviewCount: 79,
        imageAsset: 'assets/images/prod_denim_jacket.jpg',
        sizes: ['S', 'M', 'L', 'XL'],
        colors: [
          ColorSwatchOption(name: 'Sky Denim', color: Color(0xFF60A5FA)),
          ColorSwatchOption(name: 'Indigo', color: Color(0xFF1E3A5F)),
        ],
        isPopular: false,
        gender: 'Unisex',
      ),
      ProductModel(
        id: 31,
        categoryId: 6,
        categoryName: 'Caps',
        name: 'Urban Embroidered Cap',
        description: 'Structured cotton twill cap with clean stitched logo and brass buckle strap.',
        price: 7.50,
        originalPrice: 9.50,
        discountPercent: 21,
        rating: 4.8,
        reviewCount: 44,
        imageAsset: 'assets/images/cat_cap.png',
        sizes: ['One Size'],
        colors: [
          ColorSwatchOption(name: 'Navy', color: Color(0xFF1E293B)),
          ColorSwatchOption(name: 'Black', color: Color(0xFF18181B)),
        ],
        isPopular: false,
        gender: 'Unisex',
      ),
      ProductModel(
        id: 32,
        categoryId: 6,
        categoryName: 'Caps',
        name: 'Streetwear Dad Hat',
        description: 'Soft washed low-profile cotton cap ideal for sunny casual days.',
        price: 6.00,
        originalPrice: 8.00,
        discountPercent: 25,
        rating: 4.7,
        reviewCount: 36,
        imageAsset: 'assets/images/cat_cap.png',
        sizes: ['One Size'],
        colors: [
          ColorSwatchOption(name: 'Black', color: Color(0xFF18181B)),
          ColorSwatchOption(name: 'Beige', color: Color(0xFFD6BFA9)),
        ],
        isPopular: false,
        gender: 'Unisex',
      ),
      ProductModel(
        id: 33,
        categoryId: 7,
        categoryName: 'Bags',
        name: 'Everyday Shoulder Tote',
        description: 'Spacious minimalist handbag with inner zip organizer for daily essentials.',
        price: 18.00,
        originalPrice: 23.00,
        discountPercent: 22,
        rating: 4.8,
        reviewCount: 52,
        imageAsset: 'assets/images/cat_bag.png',
        sizes: ['One Size'],
        colors: [
          ColorSwatchOption(name: 'Black', color: Color(0xFF18181B)),
          ColorSwatchOption(name: 'Cream', color: Color(0xFFF5F0E6)),
        ],
        isPopular: false,
        gender: 'Women',
      ),
      ProductModel(
        id: 34,
        categoryId: 7,
        categoryName: 'Bags',
        name: 'City Mini Sling Bag',
        description: 'Compact vegan-leather sling bag with detachable strap and sleek matte hardware.',
        price: 16.50,
        originalPrice: 21.00,
        discountPercent: 21,
        rating: 4.7,
        reviewCount: 39,
        imageAsset: 'assets/images/prod_crossbody_bag.jpg',
        sizes: ['One Size'],
        colors: [
          ColorSwatchOption(name: 'Black', color: Color(0xFF18181B)),
          ColorSwatchOption(name: 'Pink', color: Color(0xFFF46293)),
        ],
        isPopular: false,
        gender: 'Unisex',
      ),
      ProductModel(
        id: 35,
        categoryId: 8,
        categoryName: 'Shoes',
        name: 'Street Runner Low Sneakers',
        description: 'Lightweight cushioned street sneakers built for all-day walking comfort.',
        price: 25.50,
        originalPrice: 32.00,
        discountPercent: 20,
        rating: 4.8,
        reviewCount: 83,
        imageAsset: 'assets/images/cat_shoes.png',
        sizes: ['38', '39', '40', '41', '42', '43'],
        colors: [
          ColorSwatchOption(name: 'White', color: Color(0xFFFFFFFF)),
          ColorSwatchOption(name: 'Black', color: Color(0xFF18181B)),
        ],
        isPopular: false,
        gender: 'Unisex',
      ),
      ProductModel(
        id: 36,
        categoryId: 8,
        categoryName: 'Shoes',
        name: 'Pastel Court Trainers',
        description: 'Soft suede-accented court trainers with supportive memory-foam insole.',
        price: 28.00,
        originalPrice: 35.00,
        discountPercent: 20,
        rating: 4.9,
        reviewCount: 67,
        imageAsset: 'assets/images/prod_sneakers.jpg',
        sizes: ['37', '38', '39', '40', '41'],
        colors: [
          ColorSwatchOption(name: 'White/Pink', color: Color(0xFFFBCFE8)),
          ColorSwatchOption(name: 'White', color: Color(0xFFFFFFFF)),
        ],
        isPopular: false,
        gender: 'Women',
      ),
      ProductModel(
        id: 37,
        categoryId: 9,
        categoryName: 'Shorts',
        name: 'Sand Relaxed Utility Shorts',
        description: 'Breathable cotton twill streetwear shorts with roomy cargo pockets and elastic waist.',
        price: 11.50,
        originalPrice: 15.00,
        discountPercent: 23,
        rating: 4.8,
        reviewCount: 45,
        imageAsset: 'assets/images/prod_shorts.jpg',
        sizes: ['S', 'M', 'L', 'XL'],
        colors: [
          ColorSwatchOption(name: 'Sand', color: Color(0xFFD6BFA9)),
          ColorSwatchOption(name: 'Olive', color: Color(0xFF4B553B)),
        ],
        isPopular: false,
        gender: 'Men',
      ),
      ProductModel(
        id: 38,
        categoryId: 10,
        categoryName: 'Sweaters',
        name: 'Soft Cable Knit Sweater',
        description: 'Warm textured knit crewneck sweater in ultra-soft brushed yarn.',
        price: 19.00,
        originalPrice: 24.00,
        discountPercent: 21,
        rating: 4.9,
        reviewCount: 61,
        imageAsset: 'assets/images/prod_sweater.jpg',
        sizes: ['S', 'M', 'L', 'XL'],
        colors: [
          ColorSwatchOption(name: 'Cream', color: Color(0xFFF5F0E6)),
          ColorSwatchOption(name: 'Blush', color: Color(0xFFF9A8D4)),
        ],
        isPopular: false,
        gender: 'Women',
      ),
      ProductModel(
        id: 39,
        categoryId: 11,
        categoryName: 'Glasses',
        name: 'Classic Noir Aviator Shades',
        description: 'Polarized UV400 dark-tint sunglasses with lightweight durable frame.',
        price: 10.50,
        originalPrice: 14.00,
        discountPercent: 25,
        rating: 4.8,
        reviewCount: 49,
        imageAsset: 'assets/images/prod_sunglasses.jpg',
        sizes: ['One Size'],
        colors: [
          ColorSwatchOption(name: 'Matte Black', color: Color(0xFF18181B)),
          ColorSwatchOption(name: 'Gold', color: Color(0xFFD97706)),
        ],
        isPopular: false,
        gender: 'Unisex',
      ),
      ProductModel(
        id: 40,
        categoryId: 12,
        categoryName: 'Watches',
        name: 'Executive Leather Strap Watch',
        description: 'Slim minimalist quartz wristwatch with scratch-resistant glass and genuine leather band.',
        price: 29.00,
        originalPrice: 38.00,
        discountPercent: 24,
        rating: 4.9,
        reviewCount: 72,
        imageAsset: 'assets/images/prod_watch.jpg',
        sizes: ['One Size'],
        colors: [
          ColorSwatchOption(name: 'Rose Gold', color: Color(0xFFE11D48)),
          ColorSwatchOption(name: 'Silver', color: Color(0xFF9CA3AF)),
        ],
        isPopular: true,
        gender: 'Unisex',
      ),
      // === NEW CATEGORY 13: SHIRTS (4 items) ===
      ProductModel(
        id: 41,
        categoryId: 13,
        categoryName: 'Shirts',
        name: 'Sky Blue Oxford Shirt',
        description: 'Crisp breathable cotton button-down Oxford shirt tailored for smart-casual wear.',
        price: 16.00,
        originalPrice: 21.00,
        discountPercent: 24,
        rating: 4.9,
        reviewCount: 84,
        imageAsset: 'assets/images/prod_shirt.jpg',
        sizes: ['S', 'M', 'L', 'XL', 'XXL'],
        colors: [
          ColorSwatchOption(name: 'Sky Blue', color: Color(0xFF93C5FD)),
          ColorSwatchOption(name: 'White', color: Color(0xFFF9FAFB)),
        ],
        isPopular: true,
        gender: 'Men',
      ),
      ProductModel(
        id: 42,
        categoryId: 13,
        categoryName: 'Shirts',
        name: 'Relaxed Linen Camp Shirt',
        description: 'Airy linen-blend short-sleeve collar shirt perfect for warm weekend getaways.',
        price: 14.50,
        originalPrice: 18.50,
        discountPercent: 22,
        rating: 4.8,
        reviewCount: 51,
        imageAsset: 'assets/images/prod_shirt.jpg',
        sizes: ['S', 'M', 'L', 'XL'],
        colors: [
          ColorSwatchOption(name: 'Ice Blue', color: Color(0xFFBFDBFE)),
          ColorSwatchOption(name: 'Cream', color: Color(0xFFF5F0E6)),
        ],
        isPopular: false,
        gender: 'Men',
      ),
      ProductModel(
        id: 43,
        categoryId: 13,
        categoryName: 'Shirts',
        name: 'Classic Poplin Work Shirt',
        description: 'Smooth wrinkle-resistant poplin shirt with clean chest pocket and pearl buttons.',
        price: 17.50,
        originalPrice: 22.00,
        discountPercent: 20,
        rating: 4.8,
        reviewCount: 46,
        imageAsset: 'assets/images/prod_shirt.jpg',
        sizes: ['M', 'L', 'XL', 'XXL'],
        colors: [
          ColorSwatchOption(name: 'Light Blue', color: Color(0xFF60A5FA)),
          ColorSwatchOption(name: 'Navy', color: Color(0xFF1E293B)),
        ],
        isPopular: false,
        gender: 'Unisex',
      ),
      ProductModel(
        id: 44,
        categoryId: 13,
        categoryName: 'Shirts',
        name: 'Oversized Street Flannel',
        description: 'Soft brushed cotton overshirt designed for layered streetwear looks.',
        price: 18.00,
        originalPrice: 23.00,
        discountPercent: 22,
        rating: 4.7,
        reviewCount: 39,
        imageAsset: 'assets/images/prod_shirt.jpg',
        sizes: ['S', 'M', 'L', 'XL'],
        colors: [
          ColorSwatchOption(name: 'Blue', color: Color(0xFF3B82F6)),
          ColorSwatchOption(name: 'Black', color: Color(0xFF18181B)),
        ],
        isPopular: false,
        gender: 'Unisex',
      ),
      // === NEW CATEGORY 14: SKIRTS (4 items) ===
      ProductModel(
        id: 45,
        categoryId: 14,
        categoryName: 'Skirts',
        name: 'Blush Pleated Tennis Skirt',
        description: 'Chic high-waist pastel-pink knife-pleated mini skirt with hidden side zip.',
        price: 14.00,
        originalPrice: 18.00,
        discountPercent: 22,
        rating: 4.9,
        reviewCount: 97,
        imageAsset: 'assets/images/prod_skirt.jpg',
        sizes: ['XS', 'S', 'M', 'L'],
        colors: [
          ColorSwatchOption(name: 'Pastel Pink', color: Color(0xFFF9A8D4)),
          ColorSwatchOption(name: 'White', color: Color(0xFFF9FAFB)),
        ],
        isPopular: true,
        gender: 'Women',
      ),
      ProductModel(
        id: 46,
        categoryId: 14,
        categoryName: 'Skirts',
        name: 'Preppy High-Waist Mini Skirt',
        description: 'Structured A-line pleated skirt that pairs effortlessly with tees and sweaters.',
        price: 13.50,
        originalPrice: 17.00,
        discountPercent: 21,
        rating: 4.8,
        reviewCount: 63,
        imageAsset: 'assets/images/prod_skirt.jpg',
        sizes: ['XS', 'S', 'M', 'L'],
        colors: [
          ColorSwatchOption(name: 'Rose', color: Color(0xFFF472B6)),
          ColorSwatchOption(name: 'Black', color: Color(0xFF18181B)),
        ],
        isPopular: false,
        gender: 'Women',
      ),
      ProductModel(
        id: 47,
        categoryId: 14,
        categoryName: 'Skirts',
        name: 'Soft Satin Midi Skirt',
        description: 'Flowy bias-cut midi skirt with smooth satin drape for brunch or evening wear.',
        price: 16.50,
        originalPrice: 21.00,
        discountPercent: 21,
        rating: 4.8,
        reviewCount: 44,
        imageAsset: 'assets/images/prod_skirt.jpg',
        sizes: ['S', 'M', 'L'],
        colors: [
          ColorSwatchOption(name: 'Blush', color: Color(0xFFFBCFE8)),
          ColorSwatchOption(name: 'Cream', color: Color(0xFFF5F0E6)),
        ],
        isPopular: false,
        gender: 'Women',
      ),
      ProductModel(
        id: 48,
        categoryId: 14,
        categoryName: 'Skirts',
        name: 'Campus Pleated Skort',
        description: 'Built-in inner shorts pleated mini skort for confident everyday movement.',
        price: 15.00,
        originalPrice: 19.00,
        discountPercent: 21,
        rating: 4.9,
        reviewCount: 58,
        imageAsset: 'assets/images/prod_skirt.jpg',
        sizes: ['XS', 'S', 'M', 'L'],
        colors: [
          ColorSwatchOption(name: 'Pink', color: Color(0xFFF46293)),
          ColorSwatchOption(name: 'Navy', color: Color(0xFF1E293B)),
        ],
        isPopular: false,
        gender: 'Women',
      ),
      // === NEW CATEGORY 15: ACTIVEWEAR (4 items) ===
      ProductModel(
        id: 49,
        categoryId: 15,
        categoryName: 'Activewear',
        name: 'Pro Flex Track Jacket',
        description: 'Breathable four-way stretch charcoal zip track jacket built for training and street style.',
        price: 21.00,
        originalPrice: 27.00,
        discountPercent: 22,
        rating: 4.9,
        reviewCount: 78,
        imageAsset: 'assets/images/prod_activewear.jpg',
        sizes: ['S', 'M', 'L', 'XL', 'XXL'],
        colors: [
          ColorSwatchOption(name: 'Charcoal', color: Color(0xFF27272A)),
          ColorSwatchOption(name: 'Black', color: Color(0xFF18181B)),
        ],
        isPopular: true,
        gender: 'Unisex',
      ),
      ProductModel(
        id: 50,
        categoryId: 15,
        categoryName: 'Activewear',
        name: 'Aero Dry Running Top',
        description: 'Sweat-wicking lightweight athletic zip top with mesh ventilation panels.',
        price: 18.50,
        originalPrice: 24.00,
        discountPercent: 23,
        rating: 4.8,
        reviewCount: 54,
        imageAsset: 'assets/images/prod_activewear.jpg',
        sizes: ['S', 'M', 'L', 'XL'],
        colors: [
          ColorSwatchOption(name: 'Graphite', color: Color(0xFF3F3F46)),
          ColorSwatchOption(name: 'Navy', color: Color(0xFF1E293B)),
        ],
        isPopular: false,
        gender: 'Unisex',
      ),
      ProductModel(
        id: 51,
        categoryId: 15,
        categoryName: 'Activewear',
        name: 'Studio Sculpt Zip Jacket',
        description: 'Contour-fit activewear zip jacket with thumbholes and smooth matte finish.',
        price: 20.00,
        originalPrice: 26.00,
        discountPercent: 23,
        rating: 4.9,
        reviewCount: 66,
        imageAsset: 'assets/images/prod_activewear.jpg',
        sizes: ['XS', 'S', 'M', 'L'],
        colors: [
          ColorSwatchOption(name: 'Black', color: Color(0xFF18181B)),
          ColorSwatchOption(name: 'Blush', color: Color(0xFFF46293)),
        ],
        isPopular: false,
        gender: 'Women',
      ),
      ProductModel(
        id: 52,
        categoryId: 15,
        categoryName: 'Activewear',
        name: 'Motion Warm-Up Hoodie',
        description: 'Lightweight performance warm-up layer for gym sessions and outdoor jogs.',
        price: 19.50,
        originalPrice: 25.00,
        discountPercent: 22,
        rating: 4.7,
        reviewCount: 41,
        imageAsset: 'assets/images/prod_activewear.jpg',
        sizes: ['S', 'M', 'L', 'XL'],
        colors: [
          ColorSwatchOption(name: 'Charcoal', color: Color(0xFF27272A)),
          ColorSwatchOption(name: 'Gray', color: Color(0xFF9CA3AF)),
        ],
        isPopular: false,
        gender: 'Men',
      ),
      // === NEW CATEGORY 16: JEWELRY (4 items) ===
      ProductModel(
        id: 53,
        categoryId: 16,
        categoryName: 'Jewelry',
        name: 'Rose Gold Pendant Necklace',
        description: 'Dainty 18k rose-gold plated chain necklace with minimalist luminous pendant.',
        price: 12.00,
        originalPrice: 16.00,
        discountPercent: 25,
        rating: 4.9,
        reviewCount: 89,
        imageAsset: 'assets/images/prod_jewelry.jpg',
        sizes: ['One Size'],
        colors: [
          ColorSwatchOption(name: 'Rose Gold', color: Color(0xFFE11D48)),
          ColorSwatchOption(name: 'Gold', color: Color(0xFFD97706)),
        ],
        isPopular: true,
        gender: 'Women',
      ),
      ProductModel(
        id: 54,
        categoryId: 16,
        categoryName: 'Jewelry',
        name: 'Layered Minimalist Chain',
        description: 'Delicate tarnish-resistant double-layer necklace for everyday elegance.',
        price: 11.00,
        originalPrice: 14.50,
        discountPercent: 24,
        rating: 4.8,
        reviewCount: 52,
        imageAsset: 'assets/images/prod_jewelry.jpg',
        sizes: ['One Size'],
        colors: [
          ColorSwatchOption(name: 'Rose Gold', color: Color(0xFFF43F5E)),
          ColorSwatchOption(name: 'Silver', color: Color(0xFF9CA3AF)),
        ],
        isPopular: false,
        gender: 'Women',
      ),
      ProductModel(
        id: 55,
        categoryId: 16,
        categoryName: 'Jewelry',
        name: 'Pearl Drop Charm Necklace',
        description: 'Modern freshwater pearl charm suspended on a fine hypoallergenic chain.',
        price: 13.50,
        originalPrice: 18.00,
        discountPercent: 25,
        rating: 4.9,
        reviewCount: 61,
        imageAsset: 'assets/images/prod_jewelry.jpg',
        sizes: ['One Size'],
        colors: [
          ColorSwatchOption(name: 'Gold', color: Color(0xFFD97706)),
          ColorSwatchOption(name: 'Rose Gold', color: Color(0xFFE11D48)),
        ],
        isPopular: false,
        gender: 'Women',
      ),
      ProductModel(
        id: 56,
        categoryId: 16,
        categoryName: 'Jewelry',
        name: 'Signature Heart Locket',
        description: 'Polished minimalist heart pendant necklace in gift-ready velvet pouch.',
        price: 14.00,
        originalPrice: 19.00,
        discountPercent: 26,
        rating: 4.8,
        reviewCount: 47,
        imageAsset: 'assets/images/prod_jewelry.jpg',
        sizes: ['One Size'],
        colors: [
          ColorSwatchOption(name: 'Rose Gold', color: Color(0xFFE11D48)),
          ColorSwatchOption(name: 'Silver', color: Color(0xFF9CA3AF)),
        ],
        isPopular: false,
        gender: 'Women',
      ),
      // === NEW CATEGORY 17: BELTS (4 items) ===
      ProductModel(
        id: 57,
        categoryId: 17,
        categoryName: 'Belts',
        name: 'Classic Matte Leather Belt',
        description: 'Full-grain matte black leather belt with brushed silver rectangular buckle.',
        price: 9.00,
        originalPrice: 12.00,
        discountPercent: 25,
        rating: 4.8,
        reviewCount: 67,
        imageAsset: 'assets/images/prod_belt.jpg',
        sizes: ['S', 'M', 'L', 'XL'],
        colors: [
          ColorSwatchOption(name: 'Black', color: Color(0xFF18181B)),
          ColorSwatchOption(name: 'Brown', color: Color(0xFF78350F)),
        ],
        isPopular: true,
        gender: 'Unisex',
      ),
      ProductModel(
        id: 58,
        categoryId: 17,
        categoryName: 'Belts',
        name: 'Slim Dress Waist Belt',
        description: 'Sleek narrow leather belt ideal for cinching dresses, skirts, and tailored trousers.',
        price: 8.00,
        originalPrice: 10.50,
        discountPercent: 24,
        rating: 4.7,
        reviewCount: 38,
        imageAsset: 'assets/images/prod_belt.jpg',
        sizes: ['S', 'M', 'L'],
        colors: [
          ColorSwatchOption(name: 'Black', color: Color(0xFF18181B)),
          ColorSwatchOption(name: 'Beige', color: Color(0xFFD6BFA9)),
        ],
        isPopular: false,
        gender: 'Women',
      ),
      ProductModel(
        id: 59,
        categoryId: 17,
        categoryName: 'Belts',
        name: 'Urban Metal Buckle Belt',
        description: 'Durable everyday jeans belt with heavy-duty alloy buckle and clean stitched edges.',
        price: 10.00,
        originalPrice: 13.00,
        discountPercent: 23,
        rating: 4.8,
        reviewCount: 44,
        imageAsset: 'assets/images/prod_belt.jpg',
        sizes: ['M', 'L', 'XL'],
        colors: [
          ColorSwatchOption(name: 'Black', color: Color(0xFF18181B)),
          ColorSwatchOption(name: 'Charcoal', color: Color(0xFF374151)),
        ],
        isPopular: false,
        gender: 'Men',
      ),
      ProductModel(
        id: 60,
        categoryId: 17,
        categoryName: 'Belts',
        name: 'Reversible Executive Belt',
        description: 'Two-in-one twist-buckle leather belt switching seamlessly between black and espresso.',
        price: 11.50,
        originalPrice: 15.00,
        discountPercent: 23,
        rating: 4.9,
        reviewCount: 55,
        imageAsset: 'assets/images/prod_belt.jpg',
        sizes: ['S', 'M', 'L', 'XL'],
        colors: [
          ColorSwatchOption(name: 'Black/Brown', color: Color(0xFF18181B)),
        ],
        isPopular: false,
        gender: 'Men',
      ),
      // === NEW CATEGORY 18: SOCKS (4 items) ===
      ProductModel(
        id: 61,
        categoryId: 18,
        categoryName: 'Socks',
        name: 'PN Striped Crew Socks',
        description: 'Cushioned combed-cotton ribbed crew socks with signature blush-pink cuff stripes.',
        price: 4.50,
        originalPrice: 6.00,
        discountPercent: 25,
        rating: 4.9,
        reviewCount: 118,
        imageAsset: 'assets/images/prod_socks.jpg',
        sizes: ['One Size'],
        colors: [
          ColorSwatchOption(name: 'White/Pink', color: Color(0xFFFBCFE8)),
          ColorSwatchOption(name: 'White', color: Color(0xFFFFFFFF)),
        ],
        isPopular: true,
        gender: 'Unisex',
      ),
      ProductModel(
        id: 62,
        categoryId: 18,
        categoryName: 'Socks',
        name: 'Everyday 3-Pack Crew Socks',
        description: 'Value bundle of 3 breathable athletic ribbed crew socks with arch support.',
        price: 7.50,
        originalPrice: 10.00,
        discountPercent: 25,
        rating: 4.8,
        reviewCount: 76,
        imageAsset: 'assets/images/prod_socks.jpg',
        sizes: ['One Size'],
        colors: [
          ColorSwatchOption(name: 'White', color: Color(0xFFFFFFFF)),
          ColorSwatchOption(name: 'Black', color: Color(0xFF18181B)),
        ],
        isPopular: false,
        gender: 'Unisex',
      ),
      ProductModel(
        id: 63,
        categoryId: 18,
        categoryName: 'Socks',
        name: 'Retro Varsity Tube Socks',
        description: 'Classic mid-calf cushioned streetwear socks made for low-top sneakers.',
        price: 5.00,
        originalPrice: 6.50,
        discountPercent: 23,
        rating: 4.8,
        reviewCount: 49,
        imageAsset: 'assets/images/prod_socks.jpg',
        sizes: ['One Size'],
        colors: [
          ColorSwatchOption(name: 'White/Pink', color: Color(0xFFF46293)),
          ColorSwatchOption(name: 'Gray', color: Color(0xFF9CA3AF)),
        ],
        isPopular: false,
        gender: 'Unisex',
      ),
      ProductModel(
        id: 64,
        categoryId: 18,
        categoryName: 'Socks',
        name: 'Cozy Knit Ankle Socks',
        description: 'Ultra-soft low-cut breathable cotton socks for sneakers and loafers.',
        price: 4.00,
        originalPrice: 5.50,
        discountPercent: 27,
        rating: 4.7,
        reviewCount: 42,
        imageAsset: 'assets/images/prod_socks.jpg',
        sizes: ['One Size'],
        colors: [
          ColorSwatchOption(name: 'White', color: Color(0xFFFFFFFF)),
          ColorSwatchOption(name: 'Cream', color: Color(0xFFF5F0E6)),
        ],
        isPopular: false,
        gender: 'Unisex',
      ),
      // === BONUS EXTRA PRODUCTS FOR EXISTING CATEGORIES (8 items -> Total 72!) ===
      ProductModel(
        id: 65,
        categoryId: 1,
        categoryName: 'T-Shirts',
        name: 'Tokyo Vintage Wash Tee',
        description: 'Soft garment-dyed heavyweight boxy tee with relaxed streetwear drape.',
        price: 9.50,
        originalPrice: 12.50,
        discountPercent: 24,
        rating: 4.8,
        reviewCount: 71,
        imageAsset: 'assets/images/prod_la.png',
        sizes: ['S', 'M', 'L', 'XL', 'XXL'],
        colors: [
          ColorSwatchOption(name: 'Washed Black', color: Color(0xFF18181B)),
          ColorSwatchOption(name: 'White', color: Color(0xFFF9FAFB)),
        ],
        isPopular: false,
        gender: 'Unisex',
      ),
      ProductModel(
        id: 66,
        categoryId: 1,
        categoryName: 'T-Shirts',
        name: 'Minimalist Cream Boxy Tee',
        description: 'Clean heavyweight neutral jersey T-shirt with ribbed mock neck.',
        price: 10.00,
        originalPrice: 13.00,
        discountPercent: 23,
        rating: 4.9,
        reviewCount: 63,
        imageAsset: 'assets/images/prod_essentials.png',
        sizes: ['S', 'M', 'L', 'XL'],
        colors: [
          ColorSwatchOption(name: 'Cream', color: Color(0xFFD6BFA9)),
          ColorSwatchOption(name: 'White', color: Color(0xFFF9FAFB)),
        ],
        isPopular: false,
        gender: 'Unisex',
      ),
      ProductModel(
        id: 67,
        categoryId: 9,
        categoryName: 'Shorts',
        name: 'Chino Walk Shorts',
        description: 'Tailored above-knee cotton chino shorts for effortless summer style.',
        price: 13.00,
        originalPrice: 17.00,
        discountPercent: 24,
        rating: 4.8,
        reviewCount: 41,
        imageAsset: 'assets/images/prod_shorts.jpg',
        sizes: ['S', 'M', 'L', 'XL'],
        colors: [
          ColorSwatchOption(name: 'Khaki', color: Color(0xFFC2B280)),
          ColorSwatchOption(name: 'Navy', color: Color(0xFF1E293B)),
        ],
        isPopular: false,
        gender: 'Men',
      ),
      ProductModel(
        id: 68,
        categoryId: 10,
        categoryName: 'Sweaters',
        name: 'Cropped Ribbed Cardigan',
        description: 'Soft cream knit layer ideal over dresses, skirts, and high-waist denim.',
        price: 20.50,
        originalPrice: 26.00,
        discountPercent: 21,
        rating: 4.9,
        reviewCount: 57,
        imageAsset: 'assets/images/prod_sweater.jpg',
        sizes: ['XS', 'S', 'M', 'L'],
        colors: [
          ColorSwatchOption(name: 'Cream', color: Color(0xFFF5F0E6)),
          ColorSwatchOption(name: 'Pink', color: Color(0xFFF9A8D4)),
        ],
        isPopular: false,
        gender: 'Women',
      ),
      ProductModel(
        id: 69,
        categoryId: 11,
        categoryName: 'Glasses',
        name: 'Cat-Eye Chic Sunglasses',
        description: 'Bold dark-frame sunglasses with polarized UV400 protection.',
        price: 11.00,
        originalPrice: 15.00,
        discountPercent: 27,
        rating: 4.8,
        reviewCount: 44,
        imageAsset: 'assets/images/prod_sunglasses.jpg',
        sizes: ['One Size'],
        colors: [
          ColorSwatchOption(name: 'Black', color: Color(0xFF18181B)),
          ColorSwatchOption(name: 'Rose', color: Color(0xFFF46293)),
        ],
        isPopular: false,
        gender: 'Women',
      ),
      ProductModel(
        id: 70,
        categoryId: 12,
        categoryName: 'Watches',
        name: 'Classic Chrono Sport Watch',
        description: 'Sleek water-resistant everyday wristwatch with luminous hands and soft strap.',
        price: 31.00,
        originalPrice: 40.00,
        discountPercent: 23,
        rating: 4.9,
        reviewCount: 68,
        imageAsset: 'assets/images/prod_watch.jpg',
        sizes: ['One Size'],
        colors: [
          ColorSwatchOption(name: 'Black/Rose', color: Color(0xFF18181B)),
          ColorSwatchOption(name: 'Silver', color: Color(0xFF9CA3AF)),
        ],
        isPopular: false,
        gender: 'Men',
      ),
      ProductModel(
        id: 71,
        categoryId: 4,
        categoryName: 'Pants',
        name: 'Tailored Slim Chinos',
        description: 'Stretch cotton slim-fit trousers that transition smoothly from class to dinner.',
        price: 16.00,
        originalPrice: 21.00,
        discountPercent: 24,
        rating: 4.8,
        reviewCount: 53,
        imageAsset: 'assets/images/prod_cargo_pants.jpg',
        sizes: ['S', 'M', 'L', 'XL'],
        colors: [
          ColorSwatchOption(name: 'Olive', color: Color(0xFF4B553B)),
          ColorSwatchOption(name: 'Black', color: Color(0xFF18181B)),
        ],
        isPopular: false,
        gender: 'Men',
      ),
      ProductModel(
        id: 72,
        categoryId: 2,
        categoryName: 'Hoodies',
        name: 'Essential Zip-Up Hoodie',
        description: 'Full-zip heavyweight fleece hoodie with metal zipper and deep pockets.',
        price: 19.00,
        originalPrice: 24.00,
        discountPercent: 21,
        rating: 4.9,
        reviewCount: 88,
        imageAsset: 'assets/images/prod_black_hoodie.jpg',
        sizes: ['S', 'M', 'L', 'XL', 'XXL'],
        colors: [
          ColorSwatchOption(name: 'Black', color: Color(0xFF18181B)),
          ColorSwatchOption(name: 'Gray', color: Color(0xFF9CA3AF)),
        ],
        isPopular: false,
        gender: 'Unisex',
      ),
    ];

    cartItems = [
      CartEntry(
        id: 1,
        product: products[0], // T-Shirt Los Angeles $8.00
        selectedSize: 'L',
        selectedColor: 'Black',
        quantity: 1,
      ),
      CartEntry(
        id: 2,
        product: products[1], // Hoodie Brooklyn $16.00
        selectedSize: 'L',
        selectedColor: 'Gray',
        quantity: 1,
      ),
    ];

    addresses = [
      AddressModel(
        id: 1,
        fullName: 'Von Panha',
        phone: '+855 12 345 678',
        address: 'Kour Srov, Siem Reap, Cambodia',
        isDefault: true,
      ),
    ];

    orders = [
      OrderEntry(
        id: 1,
        orderCode: '#PN20261203',
        dateText: 'Dec 3, 2026 • 10:30 AM',
        status: 'Delivered',
        subtotal: 24.00,
        shippingFee: 0.00,
        totalAmount: 24.00,
        paymentMethod: 'ABA Pay',
        shippingAddress: 'Kour Srov, Siem Reap, Cambodia',
        items: [
          OrderLineItem(product: products[0], selectedSize: 'L', selectedColor: 'Black', quantity: 1, unitPrice: 8.00),
          OrderLineItem(product: products[1], selectedSize: 'L', selectedColor: 'Gray', quantity: 1, unitPrice: 16.00),
        ],
        extraCountDisplay: 1,
      ),
      OrderEntry(
        id: 2,
        orderCode: '#PN20261128',
        dateText: 'Nov 28, 2026 • 02:15 PM',
        status: 'Shipping',
        subtotal: 32.00,
        shippingFee: 0.00,
        totalAmount: 32.00,
        paymentMethod: 'ABA Pay',
        shippingAddress: 'Kour Srov, Siem Reap, Cambodia',
        items: [
          OrderLineItem(product: products[7], selectedSize: 'M', selectedColor: 'Pink', quantity: 1, unitPrice: 18.00),
          OrderLineItem(product: products[0], selectedSize: 'M', selectedColor: 'Black', quantity: 1, unitPrice: 14.00),
        ],
        extraCountDisplay: 1,
      ),
    ];

    notifications = [
      NotificationItem(
        id: 1,
        title: 'Order delivered',
        message: 'Your order #PN20261203 has been delivered.',
        orderCode: '#PN20261203',
        isUnread: true,
      ),
      NotificationItem(
        id: 2,
        title: 'Order on its way',
        message: 'Your order #PN20261128 is shipping.',
        orderCode: '#PN20261128',
        isUnread: true,
      ),
      NotificationItem(
        id: 3,
        title: 'Order placed',
        message: 'You placed order #PN20261128.',
        orderCode: '#PN20261128',
        dateLabel: 'Nov 28, 2026',
        isUnread: false,
      ),
    ];
  }

  // --- Computed Getters ---
  AddressModel get defaultAddress {
    if (addresses.isEmpty) {
      return AddressModel(
        id: 0,
        fullName: userName,
        phone: '+855 12 345 678',
        address: 'Kour Srov, Siem Reap, Cambodia',
        isDefault: true,
      );
    }
    return addresses.firstWhere((a) => a.isDefault, orElse: () => addresses.first);
  }

  int get totalCartBadgeCount => cartItems.fold<int>(0, (s, i) => s + i.quantity);

  List<CartEntry> get selectedCartItems => cartItems.where((i) => i.isSelected).toList();

  int get selectedCartItemsCount => selectedCartItems.fold<int>(0, (s, i) => s + i.quantity);

  double get cartSubtotal => selectedCartItems.fold<double>(0.0, (s, i) => s + i.lineTotal);

  double get promoDiscountAmount {
    final promo = appliedPromo;
    if (promo == null || !promo.isActive || cartSubtotal <= 0) return 0.0;
    return double.parse((cartSubtotal * promo.discountPercent / 100.0).toStringAsFixed(2));
  }

  /// Matches Checkout screen ($24.00 -> $1.50 shipping = $25.50; Free shipping >= $30.00)
  double get shippingFee {
    final sub = cartSubtotal;
    if (sub <= 0) return 0.0;
    if (sub >= 30.0) return 0.0;
    return 1.50;
  }

  double get cartTotal => (cartSubtotal - promoDiscountAmount).clamp(0.0, double.infinity) + shippingFee;

  List<PromotionModel> get activePromotions => promotions.where((p) => p.isActive).toList();

  PromotionModel? applyPromoCode(String rawCode) {
    final clean = rawCode.trim().toUpperCase();
    if (clean.isEmpty) {
      appliedPromo = null;
      notifyListeners();
      return null;
    }
    for (final p in promotions) {
      if (p.isActive && p.code.toUpperCase() == clean) {
        appliedPromo = p;
        notifyListeners();
        return p;
      }
    }
    return null;
  }

  void clearPromoCode() {
    appliedPromo = null;
    notifyListeners();
  }

  int get unreadNotificationCount => notifications.where((n) => n.isUnread).length;

  List<ProductModel> get wishlistedProducts =>
      products.where((p) => wishlistIds.contains(p.id)).toList();

  List<ProductModel> get hotDealProducts =>
      products.where((p) => p.isPopular).toList();

  bool isWishlisted(int productId) => wishlistIds.contains(productId);

  // --- Actions with Live Spring Boot REST Sync ---
  Future<void> syncWithBackend() async {
    try {
      final prodRes = await _httpJson('GET', '/products');
      if (prodRes is List && prodRes.isNotEmpty) {
        backendConnected = true;
        // If no local edits exist yet, also sync promotions from PostgreSQL
        if (!_hasLocalStoreData) {
          final promoRes = await _httpJson('GET', '/promotions');
          if (promoRes is List && promoRes.isNotEmpty) {
            promotions = promoRes.whereType<Map<String, dynamic>>().map((p) {
              return PromotionModel(
                id: (p['id'] as num?)?.toInt() ?? _nextPromotionId++,
                title: p['title'] as String? ?? '',
                subtitle: p['subtitle'] as String? ?? '',
                code: p['code'] as String? ?? 'PN10',
                discountPercent: (p['discountPercent'] as num?)?.toInt() ?? 10,
                imageAsset: p['bannerImageUrl'] as String? ?? 'assets/images/hero_banner.png',
                isActive: p['active'] as bool? ?? true,
              );
            }).toList();
          }
        }
        notifyListeners();
      }
    } catch (_) {
      backendConnected = false;
    }
  }

  void toggleWishlist(int productId) {
    if (wishlistIds.contains(productId)) {
      wishlistIds.remove(productId);
    } else {
      wishlistIds.add(productId);
    }
    notifyListeners();
    _httpJson('POST', '/wishlist', body: {'userId': userId, 'productId': productId}).ignore();
  }

  void addToCart(ProductModel product, {String? size, String? color, int quantity = 1}) {
    final chosenSize = size ?? (product.sizes.contains('L') ? 'L' : product.sizes.first);
    final chosenColor = color ?? product.colors.first.name;

    final existingIdx = cartItems.indexWhere(
      (i) => i.product.id == product.id && i.selectedSize == chosenSize && i.selectedColor == chosenColor,
    );

    if (existingIdx != -1) {
      cartItems[existingIdx].quantity += quantity;
      cartItems[existingIdx].isSelected = true;
    } else {
      cartItems.add(
        CartEntry(
          id: _nextCartId++,
          product: product,
          selectedSize: chosenSize,
          selectedColor: chosenColor,
          quantity: quantity,
          isSelected: true,
        ),
      );
    }
    notifyListeners();
    _httpJson('POST', '/cart', body: {
      'userId': userId,
      'productId': product.id,
      'selectedSize': chosenSize,
      'selectedColor': chosenColor,
      'quantity': quantity,
    }).ignore();
  }

  void toggleCartSelection(int cartId) {
    final idx = cartItems.indexWhere((c) => c.id == cartId);
    if (idx != -1) {
      cartItems[idx].isSelected = !cartItems[idx].isSelected;
      notifyListeners();
    }
  }

  void updateCartQuantity(int cartId, int delta) {
    final idx = cartItems.indexWhere((c) => c.id == cartId);
    if (idx == -1) return;
    final nextQty = cartItems[idx].quantity + delta;
    if (nextQty <= 0) {
      cartItems.removeAt(idx);
      _httpJson('DELETE', '/cart/$cartId').ignore();
    } else {
      cartItems[idx].quantity = nextQty;
      _httpJson('PUT', '/cart/$cartId', body: {'cartItemId': cartId, 'quantity': nextQty}).ignore();
    }
    notifyListeners();
  }

  void clearSelectedCart() {
    cartItems.removeWhere((c) => c.isSelected);
    notifyListeners();
  }

  void selectPayment(String method) {
    selectedPaymentMethod = method;
    notifyListeners();
  }

  OrderEntry placeOrder() {
    final itemsToOrder = selectedCartItems.isNotEmpty ? selectedCartItems : List<CartEntry>.from(cartItems);
    final sub = itemsToOrder.fold<double>(0.0, (s, i) => s + i.lineTotal);
    final discount = (appliedPromo != null && appliedPromo!.isActive && sub > 0)
        ? double.parse((sub * appliedPromo!.discountPercent / 100.0).toStringAsFixed(2))
        : 0.0;
    final ship = (sub <= 0 || sub >= 30.0) ? 0.0 : 1.50;
    final total = (sub - discount).clamp(0.0, double.infinity) + ship;

    final now = DateTime.now();
    final code = '#PN2026${(1204 + orders.length).toString().padLeft(4, '0')}';
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    final hour12 = now.hour % 12 == 0 ? 12 : now.hour % 12;
    final ampm = now.hour >= 12 ? 'PM' : 'AM';
    final minStr = now.minute.toString().padLeft(2, '0');
    final dateText = '${months[now.month - 1]} ${now.day}, ${now.year} • $hour12:$minStr $ampm';

    final newOrder = OrderEntry(
      id: _nextOrderId++,
      orderCode: code,
      dateText: dateText,
      status: 'Shipping',
      subtotal: sub,
      shippingFee: ship,
      totalAmount: total,
      paymentMethod: selectedPaymentMethod,
      shippingAddress: defaultAddress.address,
      items: itemsToOrder
          .map(
            (c) => OrderLineItem(
              product: c.product,
              selectedSize: c.selectedSize,
              selectedColor: c.selectedColor,
              quantity: c.quantity,
              unitPrice: c.product.price,
            ),
          )
          .toList(),
    );

    orders.insert(0, newOrder);
    final firstItemName = itemsToOrder.isNotEmpty ? itemsToOrder.first.product.name : 'Fashion Order';
    final extraText = itemsToOrder.length > 1 ? ' +${itemsToOrder.length - 1} more' : '';
    final notifTitle = 'New Order $code';
    final notifBody = '$firstItemName$extraText • \$${total.toStringAsFixed(2)} via $selectedPaymentMethod';
    notifications.insert(
      0,
      NotificationItem(
        id: DateTime.now().millisecondsSinceEpoch,
        title: notifTitle,
        message: notifBody,
        orderCode: code,
        isUnread: true,
      ),
    );
    _showPhoneNotification(title: notifTitle, body: notifBody);
    cartItems.removeWhere((c) => itemsToOrder.contains(c));
    notifyListeners();

    _httpJson('POST', '/orders/checkout', body: {'userId': userId}).ignore();
    return newOrder;
  }

  void addAddress(String fullName, String phone, String address) {
    for (final a in addresses) {
      a.isDefault = false;
    }
    addresses.insert(
      0,
      AddressModel(
        id: _nextAddressId++,
        fullName: fullName,
        phone: phone,
        address: address,
        isDefault: true,
      ),
    );
    notifyListeners();
    _httpJson('PUT', '/users/$userId/address', body: {
      'fullName': fullName,
      'phone': phone,
      'address': address,
    }).ignore();
  }

  void updateAddress(int id, String fullName, String phone, String address) {
    final idx = addresses.indexWhere((a) => a.id == id);
    if (idx != -1) {
      addresses[idx].fullName = fullName;
      addresses[idx].phone = phone;
      addresses[idx].address = address;
      notifyListeners();
      _httpJson('PUT', '/users/$userId/address', body: {
        'fullName': fullName,
        'phone': phone,
        'address': address,
      }).ignore();
    }
  }

  void setDefaultAddress(int id) {
    for (final a in addresses) {
      a.isDefault = (a.id == id);
    }
    notifyListeners();
  }

  void markNotificationRead(int notifId) {
    final idx = notifications.indexWhere((n) => n.id == notifId);
    if (idx != -1) {
      notifications[idx].isUnread = false;
      notifyListeners();
    }
  }

  OrderEntry? findOrderByCode(String code) {
    for (final o in orders) {
      if (o.orderCode == code) return o;
    }
    return orders.isNotEmpty ? orders.first : null;
  }

  String? signIn(String email, String password) {
    final normalized = email.trim().toLowerCase();
    if (normalized.isEmpty || password.isEmpty) {
      return 'Please enter your email and password.';
    }
    final lookupKey = normalized == 'admin' ? 'admin@pnfashion.com' : normalized;
    final acc = _accounts[lookupKey];
    if (acc == null) {
      return 'No account found for "$lookupKey". Please create an account first.';
    }
    if (acc.password != password) {
      return 'Incorrect password. Try again or use Forgot Password.';
    }
    userId = acc.id;
    userEmail = acc.email;
    userName = acc.fullName;
    userRole = acc.role;
    isLoggedIn = true;
    _persistSession();
    notifyListeners();
    _httpJson('POST', '/auth/login', body: {'email': userEmail, 'password': password}).ignore();
    return null;
  }

  void loginAsAdmin() {
    final adminAcc = _accounts['admin@pnfashion.com']!;
    userId = adminAcc.id;
    userName = adminAcc.fullName;
    userEmail = adminAcc.email;
    userRole = 'ADMIN';
    isLoggedIn = true;
    _persistSession();
    notifyListeners();
  }

  void switchToCustomer() {
    final custAcc = _accounts['vonpanha@gmail.com']!;
    userId = custAcc.id;
    userName = custAcc.fullName;
    userEmail = custAcc.email;
    userRole = 'USER';
    isLoggedIn = true;
    _persistSession();
    notifyListeners();
  }

  String? registerAccount(String fullName, String email, String password) {
    final cleanName = fullName.trim();
    final cleanEmail = email.trim().toLowerCase();
    if (cleanName.isEmpty) {
      return 'Please enter your full name.';
    }
    if (cleanEmail.isEmpty || !cleanEmail.contains('@')) {
      return 'Please enter a valid email address.';
    }
    if (password.length < 6) {
      return 'Password must be at least 6 characters.';
    }
    if (_accounts.containsKey(cleanEmail)) {
      return 'An account with "$cleanEmail" already exists. Please sign in.';
    }
    final newId = _accounts.length + 1;
    _accounts[cleanEmail] = _UserAccount(
      id: newId,
      fullName: cleanName,
      email: cleanEmail,
      password: password,
      role: 'USER',
    );
    userId = newId;
    userName = cleanName;
    userEmail = cleanEmail;
    userRole = 'USER';
    isLoggedIn = true;
    _persistAccounts();
    _persistSession();
    notifyListeners();
    _httpJson('POST', '/auth/register', body: {
      'fullName': userName,
      'email': userEmail,
      'password': password,
    }).ignore();
    return null;
  }

  String? updateProfileName(String newName) {
    final clean = newName.trim();
    if (clean.isEmpty) return 'Name cannot be empty.';
    userName = clean;
    final acc = _accounts[userEmail.toLowerCase()];
    if (acc != null) acc.fullName = clean;
    _persistAccounts();
    if (isLoggedIn) _persistSession();
    notifyListeners();
    _httpJson('PUT', '/users/$userId/profile', body: {'fullName': clean}).ignore();
    return null;
  }

  String? changePassword({required String oldPassword, required String newPassword}) {
    final acc = _accounts[userEmail.toLowerCase()];
    if (acc == null) return 'Account not found.';
    if (acc.password != oldPassword) {
      return 'Current password is incorrect.';
    }
    if (newPassword.length < 6) {
      return 'New password must be at least 6 characters.';
    }
    acc.password = newPassword;
    _persistAccounts();
    notifyListeners();
    _httpJson('PUT', '/users/$userId/password', body: {
      'oldPassword': oldPassword,
      'newPassword': newPassword,
    }).ignore();
    return null;
  }

  String? requestPasswordResetCode(String email) {
    final clean = email.trim().toLowerCase();
    if (!_accounts.containsKey(clean)) {
      return null;
    }
    final code = (100000 + (DateTime.now().millisecondsSinceEpoch % 899999)).toString();
    _pendingResetCodes[clean] = code;
    _httpJson('POST', '/auth/forgot-password', body: {'email': clean}).ignore();
    return code;
  }

  String? resetPasswordWithEmail({
    required String email,
    required String code,
    required String newPassword,
  }) {
    final clean = email.trim().toLowerCase();
    final acc = _accounts[clean];
    if (acc == null) return 'No account found with this email.';
    final expected = _pendingResetCodes[clean];
    if (expected == null || code.trim() != expected) {
      return 'Invalid verification code. Please check the 6-digit code.';
    }
    if (newPassword.length < 6) {
      return 'New password must be at least 6 characters.';
    }
    acc.password = newPassword;
    _pendingResetCodes.remove(clean);
    _persistAccounts();
    notifyListeners();
    _httpJson('POST', '/auth/reset-password', body: {
      'email': clean,
      'newPassword': newPassword,
    }).ignore();
    return null;
  }

  void logOut() {
    isLoggedIn = false;
    userRole = 'USER';
    _clearPersistedSession();
    notifyListeners();
  }

  // ==================== ADMIN INTRO SLIDES & HOME BANNERS ====================

  void addIntroSlide({
    required String tag,
    required String title,
    required String subtitle,
    required String imageAsset,
  }) {
    introSlides.add(
      SlideBannerModel(
        id: _nextSlideId++,
        tag: tag.trim().isEmpty ? 'PN-FASHION' : tag.trim().toUpperCase(),
        title: title.trim().isEmpty ? 'New Collection' : title.trim(),
        subtitle: subtitle.trim(),
        imageAsset: imageAsset.trim().isEmpty ? 'assets/images/prod_la.png' : imageAsset.trim(),
      ),
    );
    notifyListeners();
  }

  void updateIntroSlide({
    required int id,
    required String tag,
    required String title,
    required String subtitle,
    required String imageAsset,
  }) {
    final idx = introSlides.indexWhere((s) => s.id == id);
    if (idx == -1) return;
    introSlides[idx] = SlideBannerModel(
      id: id,
      tag: tag.trim().isEmpty ? introSlides[idx].tag : tag.trim().toUpperCase(),
      title: title.trim().isEmpty ? introSlides[idx].title : title.trim(),
      subtitle: subtitle.trim(),
      imageAsset: imageAsset.trim().isEmpty ? introSlides[idx].imageAsset : imageAsset.trim(),
    );
    notifyListeners();
  }

  void deleteIntroSlide(int id) {
    if (introSlides.length <= 1) return; // keep at least 1 slide
    introSlides.removeWhere((s) => s.id == id);
    notifyListeners();
  }

  void addHomeBanner({
    required String tag,
    required String title,
    required String subtitle,
    required String imageAsset,
    bool isFullImage = true,
  }) {
    homeBanners.insert(
      0,
      SlideBannerModel(
        id: _nextSlideId++,
        tag: tag.trim().isEmpty ? 'FEATURED' : tag.trim().toUpperCase(),
        title: title.trim().isEmpty ? 'NEW STYLE 2026' : title.trim(),
        subtitle: subtitle.trim(),
        imageAsset: imageAsset.trim().isEmpty ? 'assets/images/hero_banner.png' : imageAsset.trim(),
        isFullImage: isFullImage,
      ),
    );
    notifyListeners();
  }

  void updateHomeBanner({
    required int id,
    required String tag,
    required String title,
    required String subtitle,
    required String imageAsset,
    required bool isFullImage,
  }) {
    final idx = homeBanners.indexWhere((b) => b.id == id);
    if (idx == -1) return;
    homeBanners[idx] = SlideBannerModel(
      id: id,
      tag: tag.trim().isEmpty ? homeBanners[idx].tag : tag.trim().toUpperCase(),
      title: title.trim().isEmpty ? homeBanners[idx].title : title.trim(),
      subtitle: subtitle.trim(),
      imageAsset: imageAsset.trim().isEmpty ? homeBanners[idx].imageAsset : imageAsset.trim(),
      isFullImage: isFullImage,
    );
    notifyListeners();
  }

  void deleteHomeBanner(int id) {
    if (homeBanners.length <= 1) return;
    homeBanners.removeWhere((b) => b.id == id);
    notifyListeners();
  }

  // ==================== ADMIN FULL CRUD ====================

  void addCategory({
    required String name,
    required String iconAsset,
    String group = 'Men',
  }) {
    final cleanName = name.trim();
    if (cleanName.isEmpty) return;
    final cleanImg = iconAsset.trim().isEmpty ? 'assets/images/cat_tshirt.png' : iconAsset.trim();
    final shortName = cleanName.endsWith('s') && cleanName.length > 4
        ? cleanName.substring(0, cleanName.length - 1)
        : cleanName;
    categories.add(
      CategoryModel(
        id: _nextCategoryId++,
        name: cleanName,
        shortHomeName: shortName,
        iconAsset: cleanImg,
        itemCount: 0,
        group: group,
      ),
    );
    notifyListeners();
    _httpJson('POST', '/categories', body: {'nameKh': cleanName, 'iconUrl': cleanImg}).ignore();
  }

  void updateCategory({
    required int id,
    required String name,
    required String iconAsset,
    required String group,
  }) {
    final idx = categories.indexWhere((c) => c.id == id);
    if (idx == -1) return;
    final old = categories[idx];
    final cleanName = name.trim().isEmpty ? old.name : name.trim();
    final cleanImg = iconAsset.trim().isEmpty ? old.iconAsset : iconAsset.trim();
    final shortName = cleanName.endsWith('s') && cleanName.length > 4
        ? cleanName.substring(0, cleanName.length - 1)
        : cleanName;
    categories[idx] = CategoryModel(
      id: old.id,
      name: cleanName,
      shortHomeName: shortName,
      iconAsset: cleanImg,
      itemCount: old.itemCount,
      group: group,
    );
    // Keep product categoryName in sync
    for (int i = 0; i < products.length; i++) {
      if (products[i].categoryId == id) {
        final p = products[i];
        products[i] = ProductModel(
          id: p.id,
          categoryId: p.categoryId,
          categoryName: cleanName,
          name: p.name,
          description: p.description,
          price: p.price,
          originalPrice: p.originalPrice,
          discountPercent: p.discountPercent,
          rating: p.rating,
          reviewCount: p.reviewCount,
          imageAsset: p.imageAsset,
          sizes: p.sizes,
          colors: p.colors,
          isPopular: p.isPopular,
          gender: p.gender,
        );
      }
    }
    notifyListeners();
    _httpJson('PUT', '/categories/$id', body: {'nameKh': cleanName, 'iconUrl': cleanImg}).ignore();
  }

  void deleteCategory(int id) {
    categories.removeWhere((c) => c.id == id);
    notifyListeners();
    _httpJson('DELETE', '/categories/$id').ignore();
  }

  void addProduct({
    required int categoryId,
    required String name,
    required String description,
    required double price,
    required double originalPrice,
    required int discountPercent,
    required String imageAsset,
    required List<String> sizes,
    required bool isPopular,
    String gender = 'Unisex',
  }) {
    final cat = categories.firstWhere(
      (c) => c.id == categoryId,
      orElse: () => categories.first,
    );
    final cleanImg = imageAsset.trim().isEmpty ? 'assets/images/prod_la.png' : imageAsset.trim();
    final effectiveOrig = originalPrice >= price ? originalPrice : price;
    final effectiveDisc = discountPercent > 0
        ? discountPercent
        : (effectiveOrig > price
            ? (((effectiveOrig - price) / effectiveOrig) * 100).round()
            : 0);

    final newProduct = ProductModel(
      id: _nextProductId++,
      categoryId: cat.id,
      categoryName: cat.name,
      name: name.trim(),
      description: description.trim().isEmpty
          ? 'Premium streetwear item curated by PN-Fashion.'
          : description.trim(),
      price: price,
      originalPrice: effectiveOrig,
      discountPercent: effectiveDisc,
      rating: 4.9,
      reviewCount: 15,
      imageAsset: cleanImg,
      sizes: sizes.isEmpty ? const ['S', 'M', 'L', 'XL'] : sizes,
      colors: const [
        ColorSwatchOption(name: 'Black', color: Color(0xFF18181B)),
        ColorSwatchOption(name: 'White', color: Color(0xFFF3F4F6)),
        ColorSwatchOption(name: 'Pink', color: Color(0xFFF46293)),
      ],
      isPopular: isPopular,
      gender: gender,
    );
    products.insert(0, newProduct);
    notifyListeners();
    _httpJson('POST', '/products', body: {
      'categoryId': cat.id,
      'name': newProduct.name,
      'description': newProduct.description,
      'price': newProduct.price,
      'originalPrice': newProduct.originalPrice,
      'discountPercent': newProduct.discountPercent,
      'imageUrl': newProduct.imageAsset,
      'sizes': newProduct.sizes.join(','),
      'colors': 'Black:#18181B,White:#F3F4F6',
      'isPopular': newProduct.isPopular,
    }).ignore();
  }

  void updateProduct({
    required int id,
    required int categoryId,
    required String name,
    required String description,
    required double price,
    required double originalPrice,
    required int discountPercent,
    required String imageAsset,
    required List<String> sizes,
    required bool isPopular,
    String gender = 'Unisex',
  }) {
    final idx = products.indexWhere((p) => p.id == id);
    if (idx == -1) return;
    final old = products[idx];
    final cat = categories.firstWhere(
      (c) => c.id == categoryId,
      orElse: () => categories.first,
    );
    final cleanImg = imageAsset.trim().isEmpty ? old.imageAsset : imageAsset.trim();
    final effectiveOrig = originalPrice >= price ? originalPrice : price;
    final effectiveDisc = discountPercent >= 0 ? discountPercent : 0;

    products[idx] = ProductModel(
      id: old.id,
      categoryId: cat.id,
      categoryName: cat.name,
      name: name.trim().isEmpty ? old.name : name.trim(),
      description: description.trim().isEmpty ? old.description : description.trim(),
      price: price,
      originalPrice: effectiveOrig,
      discountPercent: effectiveDisc,
      rating: old.rating,
      reviewCount: old.reviewCount,
      imageAsset: cleanImg,
      sizes: sizes.isEmpty ? old.sizes : sizes,
      colors: old.colors,
      isPopular: isPopular,
      gender: gender,
    );
    notifyListeners();
    _httpJson('PUT', '/products/$id', body: {
      'categoryId': cat.id,
      'name': products[idx].name,
      'description': products[idx].description,
      'price': products[idx].price,
      'originalPrice': products[idx].originalPrice,
      'discountPercent': products[idx].discountPercent,
      'imageUrl': products[idx].imageAsset,
      'sizes': products[idx].sizes.join(','),
      'isPopular': products[idx].isPopular,
    }).ignore();
  }

  void deleteProduct(int id) {
    products.removeWhere((p) => p.id == id);
    wishlistIds.remove(id);
    cartItems.removeWhere((c) => c.product.id == id);
    notifyListeners();
    _httpJson('DELETE', '/products/$id').ignore();
  }

  void addPromotion({
    required String title,
    required String subtitle,
    required String code,
    required int discountPercent,
    required String imageAsset,
    bool isActive = true,
  }) {
    final cleanCode = code.trim().toUpperCase();
    if (title.trim().isEmpty || cleanCode.isEmpty) return;
    final cleanImg = imageAsset.trim().isEmpty ? 'assets/images/hero_banner.png' : imageAsset.trim();
    promotions.insert(
      0,
      PromotionModel(
        id: _nextPromotionId++,
        title: title.trim(),
        subtitle: subtitle.trim(),
        code: cleanCode,
        discountPercent: discountPercent.clamp(1, 90),
        imageAsset: cleanImg,
        isActive: isActive,
      ),
    );
    notifyListeners();
    _httpJson('POST', '/promotions', body: {
      'title': title.trim(),
      'subtitle': subtitle.trim(),
      'code': cleanCode,
      'discountPercent': discountPercent.clamp(1, 90),
      'bannerImageUrl': cleanImg,
      'active': isActive,
    }).ignore();
  }

  void updatePromotion({
    required int id,
    required String title,
    required String subtitle,
    required String code,
    required int discountPercent,
    required String imageAsset,
    required bool isActive,
  }) {
    final idx = promotions.indexWhere((p) => p.id == id);
    if (idx == -1) return;
    final cleanCode = code.trim().toUpperCase();
    final cleanImg = imageAsset.trim().isEmpty ? promotions[idx].imageAsset : imageAsset.trim();
    promotions[idx] = PromotionModel(
      id: id,
      title: title.trim(),
      subtitle: subtitle.trim(),
      code: cleanCode,
      discountPercent: discountPercent.clamp(1, 90),
      imageAsset: cleanImg,
      isActive: isActive,
    );
    if (appliedPromo?.id == id) {
      appliedPromo = isActive ? promotions[idx] : null;
    }
    notifyListeners();
    _httpJson('PUT', '/promotions/$id', body: {
      'title': title.trim(),
      'subtitle': subtitle.trim(),
      'code': cleanCode,
      'discountPercent': discountPercent.clamp(1, 90),
      'bannerImageUrl': cleanImg,
      'active': isActive,
    }).ignore();
  }

  void togglePromotionActive(int id) {
    final idx = promotions.indexWhere((p) => p.id == id);
    if (idx == -1) return;
    final p = promotions[idx];
    updatePromotion(
      id: p.id,
      title: p.title,
      subtitle: p.subtitle,
      code: p.code,
      discountPercent: p.discountPercent,
      imageAsset: p.imageAsset,
      isActive: !p.isActive,
    );
  }

  void deletePromotion(int id) {
    promotions.removeWhere((p) => p.id == id);
    if (appliedPromo?.id == id) appliedPromo = null;
    notifyListeners();
    _httpJson('DELETE', '/promotions/$id').ignore();
  }

  void sendPromotionNotification(PromotionModel promo) {
    final title = '🔥 ${promo.title} (-${promo.discountPercent}%)';
    final sub = promo.subtitle.trim().isNotEmpty
        ? '${promo.subtitle.trim()} • Code: ${promo.code}'
        : 'Use code ${promo.code} at checkout to save ${promo.discountPercent}%!';
    notifications.insert(
      0,
      NotificationItem(
        id: DateTime.now().millisecondsSinceEpoch,
        title: title,
        message: sub,
        orderCode: promo.code,
        isUnread: true,
      ),
    );
    _showPhoneNotification(title: title, body: sub);
    notifyListeners();
  }

  void updateOrderStatus(int orderId, String newStatus) {
    final idx = orders.indexWhere((o) => o.id == orderId);
    if (idx == -1) return;
    final o = orders[idx];
    orders[idx] = OrderEntry(
      id: o.id,
      orderCode: o.orderCode,
      dateText: o.dateText,
      status: newStatus,
      subtotal: o.subtotal,
      shippingFee: o.shippingFee,
      totalAmount: o.totalAmount,
      paymentMethod: o.paymentMethod,
      shippingAddress: o.shippingAddress,
      items: o.items,
      extraCountDisplay: o.extraCountDisplay,
    );
    final statusTitle = 'Order ${o.orderCode} • $newStatus';
    final statusBody = 'Your order status has been updated to $newStatus.';
    notifications.insert(
      0,
      NotificationItem(
        id: DateTime.now().millisecondsSinceEpoch,
        title: statusTitle,
        message: statusBody,
        orderCode: o.orderCode,
        isUnread: true,
      ),
    );
    _showPhoneNotification(title: statusTitle, body: statusBody);
    notifyListeners();
    _httpJson('PUT', '/orders/$orderId/status', body: {'status': newStatus}).ignore();
  }

  void _showPhoneNotification({required String title, required String body}) {
    _notifChannel.invokeMethod('showOrderNotification', {
      'id': DateTime.now().millisecondsSinceEpoch % 100000,
      'title': title,
      'body': body,
    }).catchError((_) => null);
  }

  int productCountForCategory(int categoryId) {
    return products.where((p) => p.categoryId == categoryId).length;
  }

  double get totalRevenue => orders.fold<double>(0.0, (s, o) => s + o.totalAmount);

  Future<dynamic> _httpJson(String method, String path, {Map<String, dynamic>? body}) {
    return sendBackendJson(method, path, body: body);
  }
}

class _UserAccount {
  final int id;
  String fullName;
  final String email;
  String password;
  final String role;

  _UserAccount({
    required this.id,
    required this.fullName,
    required this.email,
    required this.password,
    required this.role,
  });
}
