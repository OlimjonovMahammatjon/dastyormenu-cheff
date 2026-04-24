import 'dart:convert';
import 'package:http/http.dart' as http;
import '../constants/api_constants.dart';
import 'token_storage_service.dart';
import 'api_service.dart';

class HttpInterceptor {
  final TokenStorageService _tokenStorage = TokenStorageService();
  final ApiService _apiService = ApiService();
  
  // Authenticated GET request
  Future<http.Response> get(String endpoint) async {
    await _ensureValidToken();
    final token = await _tokenStorage.getAccessToken();
    
    final url = Uri.parse('${ApiConstants.baseUrl}$endpoint');
    return await http.get(
      url,
      headers: {
        ...ApiConstants.headers,
        'Authorization': 'Bearer $token',
      },
    ).timeout(ApiConstants.timeout);
  }
  
  // Authenticated POST request
  Future<http.Response> post(String endpoint, {Map<String, dynamic>? body}) async {
    await _ensureValidToken();
    final token = await _tokenStorage.getAccessToken();
    
    final url = Uri.parse('${ApiConstants.baseUrl}$endpoint');
    return await http.post(
      url,
      headers: {
        ...ApiConstants.headers,
        'Authorization': 'Bearer $token',
      },
      body: body != null ? jsonEncode(body) : null,
    ).timeout(ApiConstants.timeout);
  }
  
  // Authenticated PUT request
  Future<http.Response> put(String endpoint, {Map<String, dynamic>? body}) async {
    await _ensureValidToken();
    final token = await _tokenStorage.getAccessToken();
    
    final url = Uri.parse('${ApiConstants.baseUrl}$endpoint');
    return await http.put(
      url,
      headers: {
        ...ApiConstants.headers,
        'Authorization': 'Bearer $token',
      },
      body: body != null ? jsonEncode(body) : null,
    ).timeout(ApiConstants.timeout);
  }
  
  // Authenticated DELETE request
  Future<http.Response> delete(String endpoint) async {
    await _ensureValidToken();
    final token = await _tokenStorage.getAccessToken();
    
    final url = Uri.parse('${ApiConstants.baseUrl}$endpoint');
    return await http.delete(
      url,
      headers: {
        ...ApiConstants.headers,
        'Authorization': 'Bearer $token',
      },
    ).timeout(ApiConstants.timeout);
  }
  
  // Token validligini tekshirish va kerak bo'lsa yangilash
  Future<void> _ensureValidToken() async {
    if (await _tokenStorage.isTokenExpired()) {
      final result = await _apiService.refreshToken();
      
      if (result['success']) {
        final newAccessToken = result['data']['access'];
        final currentRefreshToken = await _tokenStorage.getRefreshToken();
        
        await _tokenStorage.saveTokens(
          accessToken: newAccessToken,
          refreshToken: currentRefreshToken ?? '',
        );
      } else {
        throw Exception('Token yangilashda xatolik. Qaytadan login qiling.');
      }
    }
  }
}
