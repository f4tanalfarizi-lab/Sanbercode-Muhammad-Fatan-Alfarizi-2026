import 'package:hive_ce/hive.dart';
import 'package:intl/intl.dart';

part 'product_model.g.dart';

@HiveType(typeId: 0)
class ProductModel {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String name;

  @HiveField(2)
  final String category;

  @HiveField(3)
  final int price;

  @HiveField(4)
  final double rating;

  @HiveField(5)
  final int reviewCount;

  @HiveField(6)
  final String imageUrl;

  @HiveField(7)
  final String description;

  @HiveField(8)
  final bool isFavorite;

  const ProductModel({
    required this.id,
    required this.name,
    required this.category,
    required this.price,
    required this.rating,
    required this.reviewCount,
    required this.imageUrl,
    required this.description,
    this.isFavorite = false,
  });

  static final NumberFormat _rupiah = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  static String formatRupiah(num value) => _rupiah.format(value);

  String get formattedPrice => formatRupiah(price);

  ProductModel copyWith({
    String? id,
    String? name,
    String? category,
    int? price,
    double? rating,
    int? reviewCount,
    String? imageUrl,
    String? description,
    bool? isFavorite,
  }) {
    return ProductModel(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      price: price ?? this.price,
      rating: rating ?? this.rating,
      reviewCount: reviewCount ?? this.reviewCount,
      imageUrl: imageUrl ?? this.imageUrl,
      description: description ?? this.description,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    final rawId = json['id'];
    final id = rawId != null ? rawId.toString() : 'prod-${DateTime.now().millisecondsSinceEpoch}';

    final name = (json['title'] ?? json['name'] ?? 'Sepatu Sneakers').toString();

    final rawCategory = (json['brand'] ?? json['category'] ?? 'Lifestyle').toString();
    final category = rawCategory.isNotEmpty
        ? '${rawCategory[0].toUpperCase()}${rawCategory.substring(1)}'
        : 'General';

    final rawPrice = (json['price'] as num?) ?? 150000;
    final price = rawPrice < 1000 ? (rawPrice * 15000).round() : rawPrice.round();

    final rating = (json['rating'] as num?)?.toDouble() ?? 4.8;
    final imageUrl =
        (json['thumbnail'] ??
                json['imageUrl'] ??
                'https://images.unsplash.com/photo-1542291026-7eec264c27ff')
            .toString();
    final description = (json['description'] ?? 'Sepatu sneakers berkualitas tinggi.').toString();

    return ProductModel(
      id: id,
      name: name,
      category: category,
      price: price,
      rating: rating,
      reviewCount: 50 + (price % 150),
      imageUrl: imageUrl,
      description: description,
      isFavorite: json['isFavorite'] as bool? ?? false,
    );
  }

  factory ProductModel.fromMap(Map<String, dynamic> map) {
    return ProductModel(
      id: (map['id'] ?? '').toString(),
      name: (map['name'] ?? 'Sepatu Sneakers').toString(),
      category: (map['category'] ?? 'Lifestyle').toString(),
      price: (map['price'] as num?)?.toInt() ?? 0,
      rating: (map['rating'] as num?)?.toDouble() ?? 4.8,
      reviewCount: (map['reviewCount'] as num?)?.toInt() ?? 0,
      imageUrl: (map['imageUrl'] ?? '').toString(),
      description: (map['description'] ?? '').toString(),
      isFavorite: map['isFavorite'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'category': category,
      'price': price,
      'rating': rating,
      'reviewCount': reviewCount,
      'imageUrl': imageUrl,
      'description': description,
      'isFavorite': isFavorite,
    };
  }
}
