import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:e_commerce/app/core/network/result.dart';
import 'package:e_commerce/app/data/models/product_model.dart';
import 'package:e_commerce/app/data/repository/product_repository.dart';
import 'package:e_commerce/app/modules/cart/controllers/cart_controller.dart';
import 'package:e_commerce/app/routes/app_pages.dart';

class HomeController extends GetxController {
  final ProductRepository _productRepository;

  HomeController(this._productRepository);

  final products = <ProductModel>[].obs;
  final selectedCategory = 'Semua'.obs;
  final favoriteIds = <String>{}.obs;

  final isLoading = false.obs;
  final errorMessage = ''.obs;

  List<String> get categories {
    final names = products.map((p) => p.category).toSet().toList()..sort();
    return ['Semua', ...names];
  }

  CartController get cartController {
    if (Get.isRegistered<CartController>()) {
      return Get.find<CartController>();
    }
    return Get.put(CartController());
  }

  int get cartCount => cartController.totalItemCount;

  List<ProductModel> get filteredProducts {
    final category = selectedCategory.value;
    if (category == 'Semua') return products.toList();
    return products.where((p) => p.category == category).toList();
  }

  @override
  void onInit() {
    super.onInit();
    favoriteIds.assignAll(_productRepository.getWishlist().map((e) => e.id));
    final cached = _productRepository.getCachedProducts();
    if (cached.isNotEmpty) {
      products.assignAll(cached);
    }
    fetchProducts();
  }

  Future<void> fetchProducts() async {
    isLoading.value = true;
    errorMessage.value = '';

    final result = await _productRepository.fetchProducts();

    switch (result) {
      case Success(data: final remoteProducts):
        if (remoteProducts.isNotEmpty) {
          products.assignAll(remoteProducts);
          if (!categories.contains(selectedCategory.value)) {
            selectedCategory.value = 'Semua';
          }
          Get.snackbar(
            'Katalog Berhasil Diperbarui',
            'Berhasil mengunduh ${remoteProducts.length} sepatu terbaru dari server!',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: const Color(0xFF10B981),
            colorText: Colors.white,
            margin: const EdgeInsets.all(16),
            borderRadius: 12,
            duration: const Duration(seconds: 2),
            icon: const Icon(Icons.cloud_done_rounded, color: Colors.white),
          );
        }
      case Failure(error: final error):
        if (products.isEmpty) {
          final cached = _productRepository.getCachedProducts();
          if (cached.isNotEmpty) {
            products.assignAll(cached);
          }
        }
        if (products.isNotEmpty) {
          Get.snackbar(
            'Mode Offline',
            'Koneksi ke server terputus. Menampilkan data katalog yang tersimpan di perangkat.',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: const Color(0xFFEF4444),
            colorText: Colors.white,
            margin: const EdgeInsets.all(16),
            borderRadius: 12,
            duration: const Duration(seconds: 3),
            icon: const Icon(Icons.cloud_off_rounded, color: Colors.white),
          );
        } else {
          errorMessage.value = error;
        }
    }

    isLoading.value = false;
  }

  void changeCategory(String category) {
    selectedCategory.value = category;
  }

  bool isFavorite(String productId) => favoriteIds.contains(productId);

  Future<void> toggleFavorite(String productId) async {
    final product =
        products.firstWhereOrNull((p) => p.id == productId) ??
        _productRepository.getWishlist().firstWhereOrNull((p) => p.id == productId);
    if (product == null) return;

    final nowFavorite = await _productRepository.toggleWishlist(product);
    if (nowFavorite) {
      favoriteIds.add(productId);
    } else {
      favoriteIds.remove(productId);
    }
  }

  void addToCart(ProductModel product) {
    cartController.addItem(product);
  }

  void openDetail(ProductModel product) {
    Get.toNamed(Routes.DETAIL, arguments: product);
  }
}
