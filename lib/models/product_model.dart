
import 'package:hive/hive.dart';

part 'product_model.g.dart';

@HiveType(typeId: 2)
class Product extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  String description;

  @HiveField(3)
  double price;

  @HiveField(4)
  double? discountPrice;

  @HiveField(5)
  String imageUrl;

  @HiveField(6)
  List<String> images;

  @HiveField(7)
  String categoryId;

  @HiveField(8)
  String categoryName;

  @HiveField(9)
  int stock;

  @HiveField(10)
  String unit;

  @HiveField(11)
  double rating;

  @HiveField(12)
  int reviewCount;

  @HiveField(13)
  bool isAvailable;

  @HiveField(14)
  Map<String, dynamic> nutritionInfo;

  @HiveField(15)
  List<String> tags;

  @HiveField(16)
  DateTime createdAt;

  Product({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    this.discountPrice,
    required this.imageUrl,
    this.images = const [],
    required this.categoryId,
    required this.categoryName,
    required this.stock,
    required this.unit,
    this.rating = 0.0,
    this.reviewCount = 0,
    this.isAvailable = true,
    this.nutritionInfo = const {},
    this.tags = const [],
    required this.createdAt,
  });

  double get finalPrice => discountPrice ?? price;
  
  double get discountPercentage {
    if (discountPrice == null) return 0;
    return ((price - discountPrice!) / price * 100);
  }

  bool get hasDiscount => discountPrice != null && discountPrice! < price;

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'],
      name: json['name'],
      description: json['description'],
      price: json['price'].toDouble(),
      discountPrice: json['discount_price']?.toDouble(),
      imageUrl: json['image_url'],
      images: List<String>.from(json['images'] ?? []),
      categoryId: json['category_id'],
      categoryName: json['category_name'],
      stock: json['stock'],
      unit: json['unit'],
      rating: json['rating']?.toDouble() ?? 0.0,
      reviewCount: json['review_count'] ?? 0,
      isAvailable: json['is_available'] ?? true,
      nutritionInfo: Map<String, dynamic>.from(json['nutrition_info'] ?? {}),
      tags: List<String>.from(json['tags'] ?? []),
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'price': price,
      'discount_price': discountPrice,
      'image_url': imageUrl,
      'images': images,
      'category_id': categoryId,
      'category_name': categoryName,
      'stock': stock,
      'unit': unit,
      'rating': rating,
      'review_count': reviewCount,
      'is_available': isAvailable,
      'nutrition_info': nutritionInfo,
      'tags': tags,
      'created_at': createdAt.toIso8601String(),
    };
  }
}

@HiveType(typeId: 3)
class Category extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  String imageUrl;

  @HiveField(3)
  String? description;

  @HiveField(4)
  bool isActive;

  @HiveField(5)
  int sortOrder;

  Category({
    required this.id,
    required this.name,
    required this.imageUrl,
    this.description,
    this.isActive = true,
    this.sortOrder = 0,
  });

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json['id'],
      name: json['name'],
      imageUrl: json['image_url'],
      description: json['description'],
      isActive: json['is_active'] ?? true,
      sortOrder: json['sort_order'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'image_url': imageUrl,
      'description': description,
      'is_active': isActive,
      'sort_order': sortOrder,
    };
  }
}
