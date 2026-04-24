import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../constants/api_constants.dart';
import 'token_storage_service.dart';

class ApiService {
  final TokenStorageService _tokenStorage = TokenStorageService();
  
  // Login
  Future<Map<String, dynamic>> login({
    required String username,
    required String password,
  }) async {
    try {
      final url = Uri.parse('${ApiConstants.baseUrl}${ApiConstants.loginEndpoint}');
      
      print('🔵 Login request to: $url');
      print('🔵 Request body: {"login": "$username", "password": "***"}');
      
      final response = await http.post(
        url,
        headers: ApiConstants.headers,
        body: jsonEncode({
          'login': username,
          'password': password,
        }),
      ).timeout(ApiConstants.timeout);
      
      print('🔵 Response status: ${response.statusCode}');
      print('🔵 Response body: ${response.body}');
      
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        
        // Response strukturasini tekshirish
        if (data['access_token'] == null || data['refresh_token'] == null) {
          return {
            'success': false,
            'message': 'Server javobida tokenlar topilmadi',
          };
        }
        
        return {
          'success': true,
          'data': data,
        };
      } else if (response.statusCode == 400 || response.statusCode == 401) {
        try {
          final errorData = jsonDecode(response.body);
          return {
            'success': false,
            'message': errorData['detail'] ?? errorData['message'] ?? 'Login yoki parol noto\'g\'ri',
          };
        } catch (e) {
          return {
            'success': false,
            'message': 'Login yoki parol noto\'g\'ri',
          };
        }
      } else {
        return {
          'success': false,
          'message': 'Server xatolik qaytardi (${response.statusCode})',
        };
      }
    } on TimeoutException {
      return {
        'success': false,
        'message': 'Serverga ulanish vaqti tugadi. Internetni tekshiring.',
      };
    } on SocketException {
      return {
        'success': false,
        'message': 'Internet aloqasi yo\'q. Internetni tekshiring.',
      };
    } catch (e) {
      print('🔴 Login error: $e');
      return {
        'success': false,
        'message': 'Xatolik yuz berdi: ${e.toString()}',
      };
    }
  }
  
  // Refresh token
  Future<Map<String, dynamic>> refreshToken() async {
    try {
      final refreshToken = await _tokenStorage.getRefreshToken();
      
      if (refreshToken == null) {
        return {
          'success': false,
          'message': 'Refresh token topilmadi',
        };
      }
      
      final url = Uri.parse('${ApiConstants.baseUrl}${ApiConstants.refreshEndpoint}');
      
      print('🔵 Refresh token request to: $url');
      
      final response = await http.post(
        url,
        headers: ApiConstants.headers,
        body: jsonEncode({
          'refresh': refreshToken,
        }),
      ).timeout(ApiConstants.timeout);
      
      print('🔵 Refresh response status: ${response.statusCode}');
      
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {
          'success': true,
          'data': data,
        };
      } else {
        print('🔴 Refresh token failed: ${response.body}');
        return {
          'success': false,
          'message': 'Token yangilashda xatolik',
        };
      }
    } on TimeoutException {
      return {
        'success': false,
        'message': 'Token yangilash vaqti tugadi',
      };
    } on SocketException {
      return {
        'success': false,
        'message': 'Internet aloqasi yo\'q',
      };
    } catch (e) {
      print('🔴 Refresh token error: $e');
      return {
        'success': false,
        'message': 'Token yangilashda xatolik: ${e.toString()}',
      };
    }
  }
  
  // Authenticated request helper
  Future<http.Response> authenticatedRequest({
    required String method,
    required String endpoint,
    Map<String, dynamic>? body,
    Map<String, String>? additionalHeaders,
  }) async {
    // Token expired bo'lsa yangilash
    if (await _tokenStorage.isTokenExpired()) {
      final refreshResult = await refreshToken();
      if (refreshResult['success']) {
        final newAccessToken = refreshResult['data']['access'];
        await _tokenStorage.saveTokens(
          accessToken: newAccessToken,
          refreshToken: await _tokenStorage.getRefreshToken() ?? '',
        );
      } else {
        throw Exception('Token yangilashda xatolik');
      }
    }
    
    final accessToken = await _tokenStorage.getAccessToken();
    final url = Uri.parse('${ApiConstants.baseUrl}$endpoint');
    
    final headers = {
      ...ApiConstants.headers,
      'Authorization': 'Bearer $accessToken',
      if (additionalHeaders != null) ...additionalHeaders,
    };
    
    switch (method.toUpperCase()) {
      case 'GET':
        return await http.get(url, headers: headers).timeout(ApiConstants.timeout);
      case 'POST':
        return await http.post(
          url,
          headers: headers,
          body: body != null ? jsonEncode(body) : null,
        ).timeout(ApiConstants.timeout);
      case 'PUT':
        return await http.put(
          url,
          headers: headers,
          body: body != null ? jsonEncode(body) : null,
        ).timeout(ApiConstants.timeout);
      case 'DELETE':
        return await http.delete(url, headers: headers).timeout(ApiConstants.timeout);
      default:
        throw Exception('Unsupported HTTP method: $method');
    }
  }
}
