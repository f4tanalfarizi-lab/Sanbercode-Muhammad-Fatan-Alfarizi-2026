import 'package:get/get.dart';

import 'package:e_commerce/app/data/local/cart_local_datasource.dart';
import 'package:e_commerce/app/data/models/cart_item_model.dart';
import 'package:e_commerce/app/data/models/product_model.dart';

class CartController extends GetxController {
  static const double taxRate = 0.11;
  static const int freeShippingThreshold = 2000000;
  static const int flatShippingFee = 25000;

  final CartLocalDataSource _localDataSource;

  CartController({CartLocalDataSource? localDataSource})
    : _localDataSource = localDataSource ?? CartLocalDataSourceImpl();

  final items = <CartItemModel>[].obs;

  int get totalItemCount => items.fold<int>(0, (sum, item) => sum + item.quantity);

  final selectedItemIds = <String>{}.obs;

  List<CartItemModel> get selectedItems =>
      items.where((item) => selectedItemIds.contains(item.id)).toList();

  bool get isAllSelected => items.isNotEmpty && selectedItems.length == items.length;

  int get selectedItemCount => selectedItems.fold<int>(0, (sum, item) => sum + item.quantity);

  int get subtotal => selectedItems.fold<int>(0, (sum, item) => sum + item.subtotal);

  void toggleSelectItem(String id) {
    if (selectedItemIds.contains(id)) {
      selectedItemIds.remove(id);
    } else {
      selectedItemIds.add(id);
    }
  }

  void toggleSelectAll(bool? selectAll) {
    if (selectAll == true) {
      selectedItemIds.assignAll(items.map((item) => item.id));
    } else {
      selectedItemIds.clear();
    }
  }

  Future<void> removeSelectedItemsAsync() async {
    for (final id in selectedItemIds.toList()) {
      await removeItem(id);
    }
  }

  int get tax => (subtotal * taxRate).round();

  int get shippingFee {
    if (selectedItems.isEmpty) return 0;
    return subtotal >= freeShippingThreshold ? 0 : flatShippingFee;
  }

  int get totalAmount => subtotal + tax + shippingFee;

  String get formattedSubtotal => ProductModel.formatRupiah(subtotal);
  String get formattedTax => ProductModel.formatRupiah(tax);
  String get formattedShippingFee =>
      shippingFee == 0 ? 'Gratis' : ProductModel.formatRupiah(shippingFee);
  String get formattedTotalAmount => ProductModel.formatRupiah(totalAmount);

  @override
  void onInit() {
    super.onInit();
    _loadCartFromStorage();
  }

  void _loadCartFromStorage() {
    final saved = _localDataSource.getCartItems();
    if (saved.isNotEmpty) {
      items.assignAll(saved);
      toggleSelectAll(true);
    }
  }

  Future<void> addItemAsync(ProductModel product, {int quantity = 1, String size = '42'}) async {
    final id = CartItemModel.buildId(product.id, size);
    final index = items.indexWhere((item) => item.id == id);
    late final CartItemModel saved;
    if (index >= 0) {
      final existing = items[index];
      saved = existing.copyWith(quantity: existing.quantity + quantity);
      items[index] = saved;
    } else {
      saved = CartItemModel(id: id, product: product, selectedSize: size, quantity: quantity);
      items.add(saved);
    }
    selectedItemIds.add(id);
    await _localDataSource.saveCartItem(saved);
  }

  void addItem(ProductModel product, {int quantity = 1, String size = '42'}) {
    addItemAsync(product, quantity: quantity, size: size);
  }

  Future<void> increaseQuantity(String id) async {
    final index = items.indexWhere((item) => item.id == id);
    if (index < 0) return;
    final updated = items[index].copyWith(quantity: items[index].quantity + 1);
    items[index] = updated;
    await _localDataSource.saveCartItem(updated);
  }

  Future<void> decreaseQuantity(String id) async {
    final index = items.indexWhere((item) => item.id == id);
    if (index < 0) return;
    final existing = items[index];
    if (existing.quantity <= 1) {
      await removeItem(id);
      return;
    }
    final updated = existing.copyWith(quantity: existing.quantity - 1);
    items[index] = updated;
    await _localDataSource.saveCartItem(updated);
  }

  Future<void> removeItem(String id) async {
    items.removeWhere((item) => item.id == id);
    selectedItemIds.remove(id);
    await _localDataSource.removeCartItem(id);
  }

  Future<void> clearCartAsync() async {
    items.clear();
    selectedItemIds.clear();
    await _localDataSource.clearCart();
  }

  void clearCart() {
    clearCartAsync();
  }
}
