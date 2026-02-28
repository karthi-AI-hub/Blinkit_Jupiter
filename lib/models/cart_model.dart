
import 'package:hive/hive.dart';
import 'product_model.dart';

part 'cart_model.g.dart';

@HiveType(typeId: 4)
class CartItem extends HiveObject {
  @HiveField(0)
  String productId;

  @HiveField(1)
  String productName;

  @HiveField(2)
  String productImage;

  @HiveField(3)
  double price;

  @HiveField(4)
  double? discountPrice;

  @HiveField(5)
  int quantity;

  @HiveField(6)
  String unit;

  @HiveField(7)
  DateTime addedAt;

  CartItem({
    required this.productId,
    required this.productName,
    required this.productImage,
    required this.price,
    this.discountPrice,
    required this.quantity,
    required this.unit,
    required this.addedAt,
  });

  double get finalPrice => discountPrice ?? price;
  double get totalPrice => finalPrice * quantity;

  factory CartItem.fromProduct(Product product, int quantity) {
    return CartItem(
      productId: product.id,
      productName: product.name,
      productImage: product.imageUrl,
      price: product.price,
      discountPrice: product.discountPrice,
      quantity: quantity,
      unit: product.unit,
      addedAt: DateTime.now(),
    );
  }

  factory CartItem.fromJson(Map<String, dynamic> json) {
    return CartItem(
      productId: json['product_id'],
      productName: json['product_name'],
      productImage: json['product_image'],
      price: json['price'].toDouble(),
      discountPrice: json['discount_price']?.toDouble(),
      quantity: json['quantity'],
      unit: json['unit'],
      addedAt: DateTime.parse(json['added_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'product_id': productId,
      'product_name': productName,
      'product_image': productImage,
      'price': price,
      'discount_price': discountPrice,
      'quantity': quantity,
      'unit': unit,
      'added_at': addedAt.toIso8601String(),
    };
  }
}

@HiveType(typeId: 5)
class Cart extends HiveObject {
  @HiveField(0)
  List<CartItem> items;

  @HiveField(1)
  DateTime updatedAt;

  Cart({
    this.items = const [],
    required this.updatedAt,
  });

  int get totalItems => items.fold(0, (sum, item) => sum + item.quantity);
  
  double get subtotal => items.fold(0, (sum, item) => sum + item.totalPrice);
  
  double get deliveryFee => subtotal > 199 ? 0 : 25;
  
  double get platformFee => 2;
  
  double get total => subtotal + deliveryFee + platformFee;

  void addItem(CartItem item) {
    final existingIndex = items.indexWhere((i) => i.productId == item.productId);
    if (existingIndex >= 0) {
      items[existingIndex].quantity += item.quantity;
    } else {
      items.add(item);
    }
    updatedAt = DateTime.now();
  }

  void removeItem(String productId) {
    items.removeWhere((item) => item.productId == productId);
    updatedAt = DateTime.now();
  }

  void updateQuantity(String productId, int quantity) {
    final index = items.indexWhere((item) => item.productId == productId);
    if (index >= 0) {
      if (quantity <= 0) {
        items.removeAt(index);
      } else {
        items[index].quantity = quantity;
      }
      updatedAt = DateTime.now();
    }
  }

  void clear() {
    items.clear();
    updatedAt = DateTime.now();
  }
}
