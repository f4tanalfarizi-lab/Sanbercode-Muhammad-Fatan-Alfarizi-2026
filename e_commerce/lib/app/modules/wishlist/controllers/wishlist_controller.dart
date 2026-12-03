import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:e_commerce/app/core/theme/app_colors.dart';
import 'package:e_commerce/app/data/models/product_model.dart';
import 'package:e_commerce/app/modules/cart/controllers/cart_controller.dart';
import 'package:e_commerce/app/modules/home/controllers/home_controller.dart';

class WishlistController extends GetxController {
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

  List<ProductModel> get wishlistItems => homeController.products
      .where((p) => homeController.favoriteIds.contains(p.id))
      .toList();

  int get totalCount => wishlistItems.length;

  int get cartCount => cartController.totalItemCount;

  void removeFromWishlist(ProductModel product) {
    homeController.favoriteIds.remove(product.id);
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

  void moveToCart(ProductModel product) {
    cartController.addItem(product);
    homeController.favoriteIds.remove(product.id);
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
}
