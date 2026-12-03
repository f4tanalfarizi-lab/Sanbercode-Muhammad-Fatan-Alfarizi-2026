import 'package:get/get.dart';

import 'package:e_commerce/app/data/models/product_model.dart';
import 'package:e_commerce/app/modules/cart/controllers/cart_controller.dart';
import 'package:e_commerce/app/routes/app_pages.dart';

class HomeController extends GetxController {
  final selectedCategory = 'Semua'.obs;
  final favoriteIds = <String>{}.obs;

  final List<String> categories = const [
    'Semua',
    'Lifestyle',
    'Running',
    'Basketball',
    'Skate',
    'Casual',
  ];

  final List<ProductModel> products = const [
    ProductModel(
      id: '1',
      name: 'Nike Air Jordan 1 Retro High',
      category: 'Basketball',
      price: 2499000,
      rating: 4.9,
      reviewCount: 214,
      imageUrl:
          'https://images.unsplash.com/photo-1552346154-21d32810aba3?w=500&q=80',
      description:
          'Sneakers basket ikonik dengan siluet tinggi, bantalan empuk, dan material kulit premium yang nyaman dipakai seharian.',
    ),
    ProductModel(
      id: '2',
      name: 'Nike Air Force 1 07 Triple White',
      category: 'Lifestyle',
      price: 1549000,
      rating: 4.8,
      reviewCount: 187,
      imageUrl:
          'https://images.unsplash.com/photo-1595950653106-6c9ebd614d3a?w=500&q=80',
      description:
          'Sneakers serba putih yang bersih dan serbaguna, cocok dipadukan dengan outfit santai maupun semi formal.',
    ),
    ProductModel(
      id: '3',
      name: 'Adidas Ultraboost Light Running',
      category: 'Running',
      price: 2899000,
      rating: 4.7,
      reviewCount: 152,
      imageUrl:
          'https://images.unsplash.com/photo-1584735935682-2f2b69dff9d2?w=500&q=80',
      description:
          'Sepatu lari ringan dengan sol responsif dan upper rajut yang menjaga sirkulasi udara selama berlari jauh.',
    ),
    ProductModel(
      id: '4',
      name: 'Puma Suede Classic XXI Black',
      category: 'Casual',
      price: 1099000,
      rating: 4.6,
      reviewCount: 96,
      imageUrl:
          'https://images.unsplash.com/photo-1608231387042-66d1773070a5?w=500&q=80',
      description:
          'Sepatu kasual berbahan suede lembut dengan gaya klasik yang tidak pernah ketinggalan zaman.',
    ),
    ProductModel(
      id: '5',
      name: 'New Balance 574 Core Grey',
      category: 'Lifestyle',
      price: 1499000,
      rating: 4.8,
      reviewCount: 133,
      imageUrl:
          'https://images.unsplash.com/photo-1539185441755-769473a23570?w=500&q=80',
      description:
          'Sneakers retro dengan bantalan ENCAP yang stabil dan nyaman untuk aktivitas harian di kota.',
    ),
    ProductModel(
      id: '6',
      name: 'Vans Old Skool Classic Skate',
      category: 'Skate',
      price: 999000,
      rating: 4.7,
      reviewCount: 121,
      imageUrl:
          'https://images.unsplash.com/photo-1525966222134-fcfa99b8ae77?w=500&q=80',
      description:
          'Sepatu skate legendaris dengan sol waffle yang kuat menahan gesekan dan tetap nyaman dipakai.',
    ),
  ];

  CartController get cartController {
    if (Get.isRegistered<CartController>()) {
      return Get.find<CartController>();
    }
    return Get.put(CartController());
  }

  int get cartCount => cartController.totalItemCount;

  List<ProductModel> get filteredProducts {
    final category = selectedCategory.value;
    if (category == 'Semua') return products;
    return products.where((p) => p.category == category).toList();
  }

  void changeCategory(String category) {
    selectedCategory.value = category;
  }

  bool isFavorite(String productId) => favoriteIds.contains(productId);

  void toggleFavorite(String productId) {
    if (favoriteIds.contains(productId)) {
      favoriteIds.remove(productId);
    } else {
      favoriteIds.add(productId);
    }
  }

  void addToCart(ProductModel product) {
    cartController.addItem(product);
  }

  void openDetail(ProductModel product) {
    Get.toNamed(Routes.DETAIL, arguments: product);
  }
}
