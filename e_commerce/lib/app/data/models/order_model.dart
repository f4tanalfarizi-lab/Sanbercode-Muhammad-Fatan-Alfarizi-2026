import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

import 'product_model.dart';

class OrderItemModel {
  final String productId;
  final String name;
  final String imageUrl;
  final String size;
  final int quantity;
  final int price;
  final int totalPrice;

  const OrderItemModel({
    required this.productId,
    required this.name,
    required this.imageUrl,
    required this.size,
    required this.quantity,
    required this.price,
    required this.totalPrice,
  });

  Map<String, dynamic> toMap() {
    return {
      'productId': productId,
      'name': name,
      'imageUrl': imageUrl,
      'size': size,
      'quantity': quantity,
      'price': price,
      'totalPrice': totalPrice,
    };
  }

  factory OrderItemModel.fromMap(Map<String, dynamic> map) {
    return OrderItemModel(
      productId: (map['productId'] ?? '').toString(),
      name: (map['name'] ?? 'Sepatu').toString(),
      imageUrl: (map['imageUrl'] ?? '').toString(),
      size: (map['size'] ?? '42').toString(),
      quantity: (map['quantity'] as num?)?.toInt() ?? 1,
      price: (map['price'] as num?)?.toInt() ?? 0,
      totalPrice: (map['totalPrice'] as num?)?.toInt() ?? 0,
    );
  }
}

class OrderModel {
  final String id;
  final String userId;
  final String userEmail;
  final String recipientName;
  final String recipientPhone;
  final String shippingAddress;
  final String courier;
  final String paymentMethod;
  final List<OrderItemModel> items;
  final int subtotal;
  final int tax;
  final int courierFee;
  final int discount;
  final int grandTotal;
  final String status;
  final DateTime createdAt;

  const OrderModel({
    required this.id,
    required this.userId,
    required this.userEmail,
    required this.recipientName,
    required this.recipientPhone,
    required this.shippingAddress,
    required this.courier,
    required this.paymentMethod,
    required this.items,
    required this.subtotal,
    required this.tax,
    required this.courierFee,
    required this.discount,
    required this.grandTotal,
    required this.createdAt,
    this.status = 'Selesai',
  });

  String get formattedGrandTotal => ProductModel.formatRupiah(grandTotal);

  String get formattedDate {
    try {
      return DateFormat('dd MMM yyyy, HH:mm', 'id_ID').format(createdAt);
    } catch (_) {
      return createdAt.toString().split('.').first;
    }
  }

  int get totalQuantity => items.fold<int>(0, (sum, item) => sum + item.quantity);

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'userEmail': userEmail,
      'recipientName': recipientName,
      'recipientPhone': recipientPhone,
      'shippingAddress': shippingAddress,
      'courier': courier,
      'paymentMethod': paymentMethod,
      'items': items.map((item) => item.toMap()).toList(),
      'subtotal': subtotal,
      'tax': tax,
      'courierFee': courierFee,
      'discount': discount,
      'grandTotal': grandTotal,
      'status': status,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory OrderModel.fromMap(Map<String, dynamic> map, [String? docId]) {
    final rawDate = map['createdAt'];
    var parsedDate = DateTime.now();
    if (rawDate is Timestamp) {
      parsedDate = rawDate.toDate();
    } else if (rawDate is String) {
      parsedDate = DateTime.tryParse(rawDate) ?? DateTime.now();
    }

    return OrderModel(
      id: docId ?? (map['id'] ?? '').toString(),
      userId: (map['userId'] ?? '').toString(),
      userEmail: (map['userEmail'] ?? '').toString(),
      recipientName: (map['recipientName'] ?? 'Pembeli KicksStore').toString(),
      recipientPhone: (map['recipientPhone'] ?? '').toString(),
      shippingAddress: (map['shippingAddress'] ?? '').toString(),
      courier: (map['courier'] ?? 'Reguler').toString(),
      paymentMethod: (map['paymentMethod'] ?? 'Transfer Bank').toString(),
      items: (map['items'] as List<dynamic>? ?? [])
          .map((item) => OrderItemModel.fromMap(Map<String, dynamic>.from(item as Map)))
          .toList(),
      subtotal: (map['subtotal'] as num?)?.toInt() ?? 0,
      tax: (map['tax'] as num?)?.toInt() ?? 0,
      courierFee: (map['courierFee'] as num?)?.toInt() ?? 0,
      discount: (map['discount'] as num?)?.toInt() ?? 0,
      grandTotal: (map['grandTotal'] as num?)?.toInt() ?? 0,
      status: (map['status'] ?? 'Selesai').toString(),
      createdAt: parsedDate,
    );
  }
}
