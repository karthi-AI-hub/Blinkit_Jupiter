
import '../models/product_model.dart';
import 'supabase_service.dart';

class ProductService {
  static final _client = SupabaseService.client;
  
  // Get all categories
  static Future<List<Category>> getCategories() async {
    final response = await _client
        .from('categories')
        .select()
        .eq('is_active', true)
        .order('sort_order');
    
    return (response as List)
        .map((json) => Category.fromJson(json))
        .toList();
  }
  
  // Get products by category
  static Future<List<Product>> getProductsByCategory(
    String categoryId, {
    int limit = 20,
    int offset = 0,
  }) async {
    final response = await _client
        .from('products')
        .select()
        .eq('category_id', categoryId)
        .eq('is_available', true)
        .order('created_at', ascending: false)
        .range(offset, offset + limit - 1);
    
    return (response as List)
        .map((json) => Product.fromJson(json))
        .toList();
  }
  
  // Search products
  static Future<List<Product>> searchProducts(
    String query, {
    int limit = 20,
    int offset = 0,
  }) async {
    final response = await _client
        .from('products')
        .select()
        .or('name.ilike.%$query%,description.ilike.%$query%,tags.cs.{$query}')
        .eq('is_available', true)
        .order('rating', ascending: false)
        .range(offset, offset + limit - 1);
    
    return (response as List)
        .map((json) => Product.fromJson(json))
        .toList();
  }
  
  // Get featured products
  static Future<List<Product>> getFeaturedProducts({int limit = 10}) async {
    final response = await _client
        .from('products')
        .select()
        .eq('is_available', true)
        .not('discount_price', 'is', null)
        .order('rating', ascending: false)
        .limit(limit);
    
    return (response as List)
        .map((json) => Product.fromJson(json))
        .toList();
  }
  
  // Get product by ID
  static Future<Product?> getProductById(String productId) async {
    final response = await _client
        .from('products')
        .select()
        .eq('id', productId)
        .single();
    
    return Product.fromJson(response);
  }
  
  // Get trending products (most ordered)
  static Future<List<Product>> getTrendingProducts({int limit = 10}) async {
    final response = await _client.rpc('get_trending_products', params: {
      'limit_count': limit,
    });
    
    return (response as List)
        .map((json) => Product.fromJson(json))
        .toList();
  }
  
  // Update product stock (admin function)
  static Future<void> updateProductStock(String productId, int newStock) async {
    await _client
        .from('products')
        .update({'stock': newStock})
        .eq('id', productId);
  }
  
  // Get products with low stock
  static Future<List<Product>> getLowStockProducts({int threshold = 10}) async {
    final response = await _client
        .from('products')
        .select()
        .lt('stock', threshold)
        .eq('is_available', true)
        .order('stock');
    
    return (response as List)
        .map((json) => Product.fromJson(json))
        .toList();
  }
}
