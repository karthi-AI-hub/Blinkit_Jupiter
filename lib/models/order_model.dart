
import 'package:hive/hive.dart';
import 'cart_model.dart';
import 'user_model.dart';

part 'order_model.g.dart';

enum OrderStatus {
  pending,
  confirmed,
  preparing,
  outForDelivery,
  delivered,
  cancelled,
  refunded
}

enum PaymentStatus {
  pending,
  paid,
  failed,
  refunded
}

@HiveType(typeId: 6)
class Order extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String userId;

  @HiveField(2)
  List<CartItem> items;

  @HiveField(3)
  double subtotal;

  @HiveField(4)
  double deliveryFee;

  @HiveField(5)
  double platformFee;

  @HiveField(6)
  double total;

  @HiveField(7)
  OrderStatus status;

  @HiveField(8)
  PaymentStatus paymentStatus;

  @HiveField(9)
  String paymentMethod;

  @HiveField(10)
  Address deliveryAddress;

  @HiveField(11)
  DateTime orderDate;

  @HiveField(12)
  DateTime? deliveryDate;

  @HiveField(13)
  String? deliveryInstructions;

  @HiveField(14)
  String? trackingId;

  @HiveField(15)
  List<OrderStatusUpdate> statusUpdates;

  Order({
    required this.id,
    required this.userId,
    required this.items,
    required this.subtotal,
    required this.deliveryFee,
    required this.platformFee,
    required this.total,
    this.status = OrderStatus.pending,
    this.paymentStatus = PaymentStatus.pending,
    required this.paymentMethod,
    required this.deliveryAddress,
    required this.orderDate,
    this.deliveryDate,
    this.deliveryInstructions,
    this.trackingId,
    this.statusUpdates = const [],
  });

  String get statusText {
    switch (status) {
      case OrderStatus.pending:
        return 'Order Placed';
      case OrderStatus.confirmed:
        return 'Order Confirmed';
      case OrderStatus.preparing:
        return 'Preparing Order';
      case OrderStatus.outForDelivery:
        return 'Out for Delivery';
      case OrderStatus.delivered:
        return 'Delivered';
      case OrderStatus.cancelled:
        return 'Cancelled';
      case OrderStatus.refunded:
        return 'Refunded';
    }
  }

  factory Order.fromJson(Map<String, dynamic> json) {
    return Order(
      id: json['id'],
      userId: json['user_id'],
      items: (json['items'] as List)
          .map((e) => CartItem.fromJson(e))
          .toList(),
      subtotal: json['subtotal'].toDouble(),
      deliveryFee: json['delivery_fee'].toDouble(),
      platformFee: json['platform_fee'].toDouble(),
      total: json['total'].toDouble(),
      status: OrderStatus.values[json['status']],
      paymentStatus: PaymentStatus.values[json['payment_status']],
      paymentMethod: json['payment_method'],
      deliveryAddress: Address.fromJson(json['delivery_address']),
      orderDate: DateTime.parse(json['order_date']),
      deliveryDate: json['delivery_date'] != null 
          ? DateTime.parse(json['delivery_date']) 
          : null,
      deliveryInstructions: json['delivery_instructions'],
      trackingId: json['tracking_id'],
      statusUpdates: (json['status_updates'] as List?)
          ?.map((e) => OrderStatusUpdate.fromJson(e))
          .toList() ?? [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'items': items.map((e) => e.toJson()).toList(),
      'subtotal': subtotal,
      'delivery_fee': deliveryFee,
      'platform_fee': platformFee,
      'total': total,
      'status': status.index,
      'payment_status': paymentStatus.index,
      'payment_method': paymentMethod,
      'delivery_address': deliveryAddress.toJson(),
      'order_date': orderDate.toIso8601String(),
      'delivery_date': deliveryDate?.toIso8601String(),
      'delivery_instructions': deliveryInstructions,
      'tracking_id': trackingId,
      'status_updates': statusUpdates.map((e) => e.toJson()).toList(),
    };
  }
}

@HiveType(typeId: 7)
class OrderStatusUpdate extends HiveObject {
  @HiveField(0)
  OrderStatus status;

  @HiveField(1)
  DateTime timestamp;

  @HiveField(2)
  String? message;

  OrderStatusUpdate({
    required this.status,
    required this.timestamp,
    this.message,
  });

  factory OrderStatusUpdate.fromJson(Map<String, dynamic> json) {
    return OrderStatusUpdate(
      status: OrderStatus.values[json['status']],
      timestamp: DateTime.parse(json['timestamp']),
      message: json['message'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'status': status.index,
      'timestamp': timestamp.toIso8601String(),
      'message': message,
    };
  }
}
