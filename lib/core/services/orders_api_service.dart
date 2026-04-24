import 'dart:convert';
import 'http_interceptor.dart';

/// Orders API Service - HttpInterceptor dan foydalanish misoli
/// Bu service avtomatik token refresh va authentication bilan ishlaydi
class OrdersApiService {
  final HttpInterceptor _http = HttpInterceptor();
  
  // Get all orders
  Future<List<dynamic>> getOrders() async {
    try {
      final response = await _http.get('/api/orders/');
      
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Buyurtmalarni yuklashda xatolik');
      }
    } catch (e) {
      throw Exception('Buyurtmalarni yuklashda xatolik: $e');
    }
  }
  
  // Get single order
  Future<Map<String, dynamic>> getOrder(int orderId) async {
    try {
      final response = await _http.get('/api/orders/$orderId/');
      
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Buyurtmani yuklashda xatolik');
      }
    } catch (e) {
      throw Exception('Buyurtmani yuklashda xatolik: $e');
    }
  }
  
  // Update order status
  Future<Map<String, dynamic>> updateOrderStatus(
    int orderId,
    String status,
  ) async {
    try {
      final response = await _http.put(
        '/api/orders/$orderId/',
        body: {'status': status},
      );
      
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Buyurtma statusini yangilashda xatolik');
      }
    } catch (e) {
      throw Exception('Buyurtma statusini yangilashda xatolik: $e');
    }
  }
  
  // Create order
  Future<Map<String, dynamic>> createOrder(Map<String, dynamic> orderData) async {
    try {
      final response = await _http.post(
        '/api/orders/',
        body: orderData,
      );
      
      if (response.statusCode == 201) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Buyurtma yaratishda xatolik');
      }
    } catch (e) {
      throw Exception('Buyurtma yaratishda xatolik: $e');
    }
  }
  
  // Delete order
  Future<void> deleteOrder(int orderId) async {
    try {
      final response = await _http.delete('/api/orders/$orderId/');
      
      if (response.statusCode != 204) {
        throw Exception('Buyurtmani o\'chirishda xatolik');
      }
    } catch (e) {
      throw Exception('Buyurtmani o\'chirishda xatolik: $e');
    }
  }
}
