import 'package:hive_ce/hive.dart';

import 'product_model.dart';

part 'cart_item_model.g.dart';

@HiveType(typeId: 1)
class CartItemModel {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final ProductModel product;

  @HiveField(2)
  final String selectedSize;

  @HiveField(3)
  int quantity;

  CartItemModel({
    required this.id,
    required this.product,
    required this.selectedSize,
    this.quantity = 1,
  });

  static String buildId(String productId, String size) => '${productId}_$size';

  int get subtotal => product.price * quantity;

  String get formattedSubtotal => ProductModel.formatRupiah(subtotal);

  CartItemModel copyWith({String? id, ProductModel? product, String? selectedSize, int? quantity}) {
    return CartItemModel(
      id: id ?? this.id,
      product: product ?? this.product,
      selectedSize: selectedSize ?? this.selectedSize,
      quantity: quantity ?? this.quantity,
    );
  }

  factory CartItemModel.fromMap(Map<String, dynamic> map) {
    return CartItemModel(
      id: (map['id'] ?? '').toString(),
      product: ProductModel.fromMap(Map<String, dynamic>.from(map['product'] as Map)),
      selectedSize: (map['selectedSize'] ?? '42').toString(),
      quantity: (map['quantity'] as num?)?.toInt() ?? 1,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'product': product.toMap(),
      'selectedSize': selectedSize,
      'quantity': quantity,
    };
  }
}
