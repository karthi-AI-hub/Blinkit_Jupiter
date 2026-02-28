
import '../models/order_model.dart';
import '../models/cart_model.dart';
import '../models/user_model.dart';
import 'supabase_service.dart';
import 'package:uuid/uuid.dart';

class OrderService {
  static final _client = SupabaseService.client;
  static const _uuid = Uuid();
  
  // Create new order
  static Future<Order> createOrder({
    required Cart cart,
    required Address deliveryAddress,
    required String paymentMethod,
    String? deliveryInstructions,
  }) async {
    final userId = SupabaseService.userId;
    if (userId == null) throw Exception('User not authenticated');
    
    final orderId = _uuid.v4();
    final now = DateTime.now();
    
    final order = Order(
      id: orderId,
      userId: userId,
      items: cart.items,
      subtotal: cart.subtotal,
      deliveryFee: cart.deliveryFee,
      platformFee: cart.platformFee,
      total: cart.total,
      paymentMethod: paymentMethod,
      deliveryAddress: deliveryAddress,
      orderDate: now,
      deliveryInstructions: deliveryInstructions,
      statusUpdates: [
        OrderStatusUpdate(
          status: OrderStatus.pending,
          timestamp: now,
          message: 'Order placed successfully',
        ),
      ],
    );
    
    // Insert order into database
    await _client.from('orders').insert(order.toJson());
    
    // Update product stock
    for (final item in cart.items) {
      await _client.rpc('update_product_stock', params: {
        'product_id': item.productId,
        'quantity_sold': item.quantity,
      });
    }
    
    return order;
  }
  
  // Get user orders
  static Future<List<Order>> getUserOrders({
    int limit = 20,
    int offset = 0,
  }) async {
    final userId = SupabaseService.userId;
    if (userId == null) throw Exception('User not authenticated');
    
    final response = await _client
        .from('orders')
        .select()
        .eq('user_id', userId)
        .order('order_date', ascending: false)
        .range(offset, offset + limit - 1);
    
    return (response as List)
        .map((json) => Order.fromJson(json))
        .toList();
  }
  
  // Get order by ID
  static Future<Order?> getOrderById(String orderId) async {
    final response = await _client
        .from('orders')
        .select()
        .eq('id', orderId)
        .single();
    
    return Order.fromJson(response);
  }
  
  // Update order status
  static Future<void> updateOrderStatus(
    String orderId,
    OrderStatus status, {
    String? message,
  }) async {
    final now = DateTime.now();
    
    // Get current order
    final order = await getOrderById(orderId);
    if (order == null) throw Exception('Order not found');
    
    // Add status update
    final statusUpdate = OrderStatusUpdate(
      status: status,
      timestamp: now,
      message: message,
    );
    
    final updatedStatusUpdates = [...order.statusUpdates, statusUpdate];
    
    // Update order in database
    await _client.from('orders').update({
      'status': status.index,
      'status_updates': updatedStatusUpdates.map((e) => e.toJson()).toList(),
      'delivery_date': status == OrderStatus.delivered ? now.toIso8601String() : null,
    }).eq('id', orderId);
  }
  
  // Cancel order
  static Future<void> cancelOrder(String orderId, String reason) async {
    await updateOrderStatus(
      orderId,
      OrderStatus.cancelled,
      message: 'Order cancelled: $reason',
    );
    
    // Restore product stock
    final order = await getOrderById(orderId);
    if (order != null) {
      for (final item in order.items) {
        await _client.rpc('restore_product_stock', params: {
          'product_id': item.productId,
          'quantity_to_restore': item.quantity,
        });
      }
    }
  }
  
  // Track order
  static Future<List<OrderStatusUpdate>> trackOrder(String orderId) async {
    final order = await getOrderById(orderId);
    return order?.statusUpdates ?? [];
  }
  
  // Get order analytics (for admin)
  static Future<Map<String, dynamic>> getOrderAnalytics({
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    final start = startDate ?? DateTime.now().subtract(const Duration(days: 30));
    final end = endDate ?? DateTime.now();
    
    final response = await _client.rpc('get_order_analytics', params: {
      'start_date': start.toIso8601String(),
      'end_date': end.toIso8601String(),
    });
    
    return response;
  }
  
  // Subscribe to order updates
  static Stream<Order> subscribeToOrderUpdates(String orderId) {
    return _client
        .from('orders')
        .stream(primaryKey: ['id'])
        .eq('id', orderId)
        .map((data) => Order.fromJson(data.first));
  }
}
