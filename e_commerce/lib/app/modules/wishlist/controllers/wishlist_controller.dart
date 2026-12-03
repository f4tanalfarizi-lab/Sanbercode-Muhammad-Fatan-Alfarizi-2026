import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:e_commerce/app/core/theme/app_colors.dart';
import 'package:e_commerce/app/data/models/product_model.dart';
import 'package:e_commerce/app/data/repository/product_repository.dart';
import 'package:e_commerce/app/modules/cart/controllers/cart_controller.dart';
import 'package:e_commerce/app/modules/home/controllers/home_controller.dart';

class WishlistController extends GetxController {
  final ProductRepository _productRepository;

  WishlistController(this._productRepository);

  final wishlist = <ProductModel>[].obs;

  HomeController get homeController => Get.find<HomeController>();

  CartController get cartController {
    if (Get.isRegistered<CartController>()) {
      return Get.find<CartController>();
    }
    return Get.put(CartController());
  }

  int get totalCount => wishlist.length;

  int get cartCount => cartController.totalItemCount;

  @override
  void onInit() {
    super.onInit();
    loadWishlist();
    ever(homeController.favoriteIds, (_) => loadWishlist());
  }

  void loadWishlist() {
    wishlist.assignAll(_productRepository.getWishlist());
  }

  Future<void> removeFromWishlist(ProductModel product) async {
    await homeController.toggleFavorite(product.id);
    loadWishlist();
    Get.snackbar(
      'Dihapus',
      '${product.name} dihapus dari wishlist.',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: AppColors.darkSurfaceCard,
      colorText: Colors.white,
      margin: const EdgeInsets.all(16),
      borderRadius: 12,
      duration: const Duration(seconds: 2),
    );
  }

  Future<void> moveToCart(ProductModel product) async {
    cartController.addItem(product);
    await homeController.toggleFavorite(product.id);
    loadWishlist();
    Get.snackbar(
      'Keranjang',
      '${product.name} dipindahkan ke keranjang belanja!',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: AppColors.success,
      colorText: Colors.white,
      margin: const EdgeInsets.all(16),
      borderRadius: 12,
      duration: const Duration(seconds: 2),
    );
  }

  void clearWishlist() {
    Get.defaultDialog(
      title: 'Kosongkan Wishlist?',
      titleStyle: const TextStyle(color: Color(0xFFEF4444), fontWeight: FontWeight.bold),
      middleText:
          'Apakah Anda yakin ingin menghapus seluruh sepatu favorit dari memori penyimpanan lokal?',
      radius: 12,
      cancel: TextButton(
        onPressed: () => Get.back(),
        style: TextButton.styleFrom(foregroundColor: Colors.grey),
        child: const Text('Batal'),
      ),
      confirm: ElevatedButton(
        onPressed: _confirmClearWishlist,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFFEF4444),
          foregroundColor: Colors.white,
        ),
        child: const Text('Hapus Semua'),
      ),
    );
  }

  Future<void> _confirmClearWishlist() async {
    await _productRepository.clearWishlist();
    wishlist.clear();
    homeController.favoriteIds.clear();
    Get.back();
    Get.snackbar(
      'Wishlist Dikosongkan',
      'Seluruh produk favorit berhasil dihapus dari penyimpanan.',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: const Color(0xFFEF4444),
      colorText: Colors.white,
      margin: const EdgeInsets.all(16),
      borderRadius: 12,
      duration: const Duration(seconds: 2),
      icon: const Icon(Icons.delete_sweep_rounded, color: Colors.white),
    );
  }
}
