import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:e_commerce/app/core/theme/app_colors.dart';
import 'package:e_commerce/app/data/models/product_model.dart';
import 'package:e_commerce/app/modules/cart/controllers/cart_controller.dart';
import 'package:e_commerce/app/modules/home/controllers/home_controller.dart';

class DetailController extends GetxController {
  final product = Rx<ProductModel?>(null);

  final quantity = 1.obs;
  final selectedSize = 42.obs;
  final List<int> sizes = const [39, 40, 41, 42, 43, 44];

  HomeController get homeController {
    if (Get.isRegistered<HomeController>()) {
      return Get.find<HomeController>();
    }
    return Get.put(HomeController());
  }

  CartController get cartController {
    if (Get.isRegistered<CartController>()) {
      return Get.find<CartController>();
    }
    return Get.put(CartController());
  }

  int get cartCount => cartController.totalItemCount;

  bool get isFavorite {
    final current = product.value;
    if (current == null) return false;
    return homeController.isFavorite(current.id);
  }

  @override
  void onInit() {
    super.onInit();
    final arguments = Get.arguments;
    if (arguments is ProductModel) {
      product.value = arguments;
    } else {
      product.value = homeController.products.first;
    }
  }

  void incrementQuantity() => quantity.value++;

  void decrementQuantity() {
    if (quantity.value > 1) quantity.value--;
  }

  void selectSize(int size) => selectedSize.value = size;

  void toggleFavorite() {
    final current = product.value;
    if (current == null) return;
    homeController.toggleFavorite(current.id);
    final nowFavorite = homeController.isFavorite(current.id);
    Get.snackbar(
      nowFavorite ? 'Wishlist Ditambahkan' : 'Wishlist Dihapus',
      nowFavorite
          ? '${current.name} disimpan ke favorit!'
          : '${current.name} dihapus dari favorit.',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: nowFavorite ? AppColors.accent : AppColors.darkSurfaceCard,
      colorText: Colors.white,
      margin: const EdgeInsets.all(16),
      borderRadius: 12,
      duration: const Duration(seconds: 2),
    );
  }

  void addToCart() {
    final current = product.value;
    if (current == null) return;
    cartController.addItem(
      current,
      quantity: quantity.value,
      size: selectedSize.value.toString(),
    );
    Get.snackbar(
      'Berhasil Ditambahkan',
      '${quantity.value} item ${current.name} (Size ${selectedSize.value}) berhasil masuk ke keranjang!',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: AppColors.success,
      colorText: Colors.white,
      margin: const EdgeInsets.all(16),
      borderRadius: 12,
      duration: const Duration(seconds: 2),
    );
  }
}
