import 'package:flutter/material.dart';

class CategoryModel {
  final int id;
  final String name;
  final String shortHomeName;
  final String iconAsset;
  final int itemCount;
  final String group; // 'Men', 'Women', 'Accessories'

  const CategoryModel({
    required this.id,
    required this.name,
    required this.shortHomeName,
    required this.iconAsset,
    required this.itemCount,
    required this.group,
  });
}

class ColorSwatchOption {
  final String name;
  final Color color;

  const ColorSwatchOption({required this.name, required this.color});
}

class ProductModel {
  final int id;
  final int categoryId;
  final String categoryName;
  final String name;
  final String description;
  final double price;
  final double originalPrice;
  final int discountPercent;
  final double rating;
  final int reviewCount;
  final String imageAsset;
  final List<String> sizes;
  final List<ColorSwatchOption> colors;
  final bool isPopular;
  final String gender; // 'Men', 'Women', 'Unisex'

  const ProductModel({
    required this.id,
    required this.categoryId,
    required this.categoryName,
    required this.name,
    required this.description,
    required this.price,
    required this.originalPrice,
    required this.discountPercent,
    required this.rating,
    required this.reviewCount,
    required this.imageAsset,
    required this.sizes,
    required this.colors,
    required this.isPopular,
    this.gender = 'Unisex',
  });
}

class CartEntry {
  final int id;
  final ProductModel product;
  final String selectedSize;
  final String selectedColor;
  int quantity;
  bool isSelected;

  CartEntry({
    required this.id,
    required this.product,
    required this.selectedSize,
    required this.selectedColor,
    this.quantity = 1,
    this.isSelected = true,
  });

  double get lineTotal => product.price * quantity;
}

class AddressModel {
  final int id;
  String fullName;
  String phone;
  String address;
  bool isDefault;

  AddressModel({
    required this.id,
    required this.fullName,
    required this.phone,
    required this.address,
    this.isDefault = false,
  });
}

class OrderLineItem {
  final ProductModel product;
  final String selectedSize;
  final String selectedColor;
  final int quantity;
  final double unitPrice;

  const OrderLineItem({
    required this.product,
    required this.selectedSize,
    required this.selectedColor,
    required this.quantity,
    required this.unitPrice,
  });
}

class OrderEntry {
  final int id;
  final String orderCode;
  final String dateText;
  final String status; // 'Pending', 'Shipping', 'Delivered'
  final double subtotal;
  final double shippingFee;
  final double totalAmount;
  final String paymentMethod;
  final String shippingAddress;
  final List<OrderLineItem> items;
  final int extraCountDisplay;

  const OrderEntry({
    required this.id,
    required this.orderCode,
    required this.dateText,
    required this.status,
    required this.subtotal,
    required this.shippingFee,
    required this.totalAmount,
    required this.paymentMethod,
    required this.shippingAddress,
    required this.items,
    this.extraCountDisplay = 0,
  });

  int get totalItemsCount {
    final sum = items.fold<int>(0, (acc, e) => acc + e.quantity);
    return sum + extraCountDisplay;
  }
}

class NotificationItem {
  final int id;
  final String title;
  final String message;
  final String orderCode;
  final String? dateLabel;
  bool isUnread;

  NotificationItem({
    required this.id,
    required this.title,
    required this.message,
    required this.orderCode,
    this.dateLabel,
    this.isUnread = true,
  });
}

class PromotionModel {
  final int id;
  final String title;
  final String subtitle;
  final String code;
  final int discountPercent;
  final String imageAsset;
  final bool isActive;

  const PromotionModel({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.code,
    required this.discountPercent,
    required this.imageAsset,
    this.isActive = true,
  });
}

class SlideBannerModel {
  final int id;
  final String tag;
  final String title;
  final String subtitle;
  final String imageAsset;
  final bool isFullImage;

  const SlideBannerModel({
    required this.id,
    required this.tag,
    required this.title,
    required this.subtitle,
    required this.imageAsset,
    this.isFullImage = false,
  });
}
