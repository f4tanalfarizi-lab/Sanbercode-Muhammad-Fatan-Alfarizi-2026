import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:e_commerce/app/core/theme/app_colors.dart';
import 'package:e_commerce/app/modules/home/controllers/home_controller.dart';

class DetailController extends GetxController {
  late final Map<String, dynamic> product;

  final quantity = 1.obs;
  final selectedSize = 42.obs;
  final List<int> sizes = const [39, 40, 41, 42, 43, 44];

  HomeController get homeController {
    if (Get.isRegistered<HomeController>()) {
      return Get.find<HomeController>();
    }
    return Get.put(HomeController());
  }

  String get productId => product['id'] as String;
  String get productName => product['name'] as String;
  String get formattedPrice => HomeController.formatRupiah(product['price'] as num);
  bool get isFavorite => homeController.isFavorite(productId);

  @override
  void onInit() {
    super.onInit();
    final arguments = Get.arguments;
    if (arguments is Map<String, dynamic>) {
      product = arguments;
    } else {
      product = homeController.products.first;
    }
  }

  void incrementQuantity() => quantity.value++;

  void decrementQuantity() {
    if (quantity.value > 1) quantity.value--;
  }

  void selectSize(int size) => selectedSize.value = size;

  void toggleFavorite() {
    homeController.toggleFavorite(productId);
    final nowFavorite = homeController.isFavorite(productId);
    Get.snackbar(
      nowFavorite ? 'Wishlist Ditambahkan' : 'Wishlist Dihapus',
      nowFavorite
          ? '$productName disimpan ke favorit!'
          : '$productName dihapus dari favorit.',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: nowFavorite ? AppColors.accent : AppColors.darkSurfaceCard,
      colorText: Colors.white,
      margin: const EdgeInsets.all(16),
      borderRadius: 12,
      duration: const Duration(seconds: 2),
    );
  }

  void addToCart() {
    homeController.addToCart(product, quantity: quantity.value);
    Get.snackbar(
      'Berhasil Ditambahkan',
      '${quantity.value} item $productName (Size ${selectedSize.value}) berhasil masuk ke keranjang!',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: AppColors.success,
      colorText: Colors.white,
      margin: const EdgeInsets.all(16),
      borderRadius: 12,
      duration: const Duration(seconds: 2),
    );
  }
}
