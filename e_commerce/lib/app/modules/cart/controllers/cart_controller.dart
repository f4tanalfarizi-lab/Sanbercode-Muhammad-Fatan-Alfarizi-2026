import 'package:get/get.dart';

import 'package:e_commerce/app/data/models/cart_item_model.dart';
import 'package:e_commerce/app/data/models/product_model.dart';

class CartController extends GetxController {
  static const double taxRate = 0.11;
  static const int freeShippingThreshold = 2000000;
  static const int flatShippingFee = 25000;

  final items = <CartItemModel>[].obs;

  int get totalItemCount => items.fold<int>(0, (sum, item) => sum + item.quantity);

  int get subtotal => items.fold<int>(0, (sum, item) => sum + item.subtotal);

  int get tax => (subtotal * taxRate).round();

  int get shippingFee {
    if (items.isEmpty) return 0;
    return subtotal >= freeShippingThreshold ? 0 : flatShippingFee;
  }

  int get totalAmount => subtotal + tax + shippingFee;

  String get formattedSubtotal => ProductModel.formatRupiah(subtotal);
  String get formattedTax => ProductModel.formatRupiah(tax);
  String get formattedShippingFee =>
      shippingFee == 0 ? 'Gratis' : ProductModel.formatRupiah(shippingFee);
  String get formattedTotalAmount => ProductModel.formatRupiah(totalAmount);

  void addItem(ProductModel product, {int quantity = 1, String size = '42'}) {
    final id = CartItemModel.buildId(product.id, size);
    final index = items.indexWhere((item) => item.id == id);
    if (index >= 0) {
      final existing = items[index];
      items[index] = existing.copyWith(quantity: existing.quantity + quantity);
    } else {
      items.add(
        CartItemModel(
          id: id,
          product: product,
          selectedSize: size,
          quantity: quantity,
        ),
      );
    }
  }

  void increaseQuantity(String id) {
    final index = items.indexWhere((item) => item.id == id);
    if (index < 0) return;
    final existing = items[index];
    items[index] = existing.copyWith(quantity: existing.quantity + 1);
  }

  void decreaseQuantity(String id) {
    final index = items.indexWhere((item) => item.id == id);
    if (index < 0) return;
    final existing = items[index];
    if (existing.quantity <= 1) {
      items.removeAt(index);
    } else {
      items[index] = existing.copyWith(quantity: existing.quantity - 1);
    }
  }

  void removeItem(String id) {
    items.removeWhere((item) => item.id == id);
  }

  void clearCart() {
    items.clear();
  }
}
