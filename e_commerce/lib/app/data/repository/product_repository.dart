import 'package:e_commerce/app/core/network/dio_exception.dart';
import 'package:e_commerce/app/core/network/result.dart';
import 'package:e_commerce/app/data/local/product_local_datasource.dart';
import 'package:e_commerce/app/data/models/product_model.dart';
import 'package:e_commerce/app/data/remote/product_remote_datasource.dart';

abstract class ProductRepository {
  Future<Result<List<ProductModel>, String>> fetchProducts();
  List<ProductModel> getCachedProducts();
  List<ProductModel> getWishlist();
  bool isFavorite(String productId);
  Future<bool> toggleWishlist(ProductModel product);
  Future<void> removeFromWishlist(String productId);
  Future<void> clearWishlist();
}

class ProductRepositoryImpl implements ProductRepository {
  final ProductRemoteDataSource _remoteDataSource;
  final ProductLocalDataSource _localDataSource;

  ProductRepositoryImpl(this._remoteDataSource, this._localDataSource);

  @override
  Future<Result<List<ProductModel>, String>> fetchProducts() async {
    try {
      final products = await _remoteDataSource.fetchProducts();
      if (products.isNotEmpty) {
        await _localDataSource.cacheProducts(products);
      }
      return Success(products);
    } on NetworkFailure catch (e) {
      return Failure(e.message);
    } catch (e) {
      return Failure('Gagal memuat katalog produk: ${e.toString()}');
    }
  }

  @override
  List<ProductModel> getCachedProducts() => _localDataSource.getCachedProducts();

  @override
  List<ProductModel> getWishlist() => _localDataSource.getWishlist();

  @override
  bool isFavorite(String productId) => _localDataSource.isInWishlist(productId);

  @override
  Future<bool> toggleWishlist(ProductModel product) async {
    if (_localDataSource.isInWishlist(product.id)) {
      await _localDataSource.removeFromWishlist(product.id);
      return false;
    }
    await _localDataSource.saveToWishlist(product);
    return true;
  }

  @override
  Future<void> removeFromWishlist(String productId) =>
      _localDataSource.removeFromWishlist(productId);

  @override
  Future<void> clearWishlist() => _localDataSource.clearWishlist();
}
