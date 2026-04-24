import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class TokenStorageService {
  static const _storage = FlutterSecureStorage();
  
  // Keys
  static const _accessTokenKey = 'access_token';
  static const _refreshTokenKey = 'refresh_token';
  static const _usernameKey = 'username';
  static const _userIdKey = 'user_id';
  static const _tokenExpiryKey = 'token_expiry';
  static const _firstNameKey = 'first_name';
  static const _lastNameKey = 'last_name';
  static const _fullNameKey = 'full_name';
  static const _roleKey = 'role';
  
  // Save tokens
  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
    String? username,
    int? userId,
    String? firstName,
    String? lastName,
    String? fullName,
    String? role,
  }) async {
    await _storage.write(key: _accessTokenKey, value: accessToken);
    await _storage.write(key: _refreshTokenKey, value: refreshToken);
    
    if (username != null) {
      await _storage.write(key: _usernameKey, value: username);
    }
    
    if (userId != null) {
      await _storage.write(key: _userIdKey, value: userId.toString());
    }
    
    if (firstName != null) {
      await _storage.write(key: _firstNameKey, value: firstName);
    }
    
    if (lastName != null) {
      await _storage.write(key: _lastNameKey, value: lastName);
    }
    
    if (fullName != null) {
      await _storage.write(key: _fullNameKey, value: fullName);
    }
    
    if (role != null) {
      await _storage.write(key: _roleKey, value: role);
    }
    
    // Token expiry vaqtini saqlash (access token odatda 1 soat amal qiladi)
    final expiryTime = DateTime.now().add(const Duration(hours: 1));
    await _storage.write(key: _tokenExpiryKey, value: expiryTime.toIso8601String());
  }
  
  // Get access token
  Future<String?> getAccessToken() async {
    return await _storage.read(key: _accessTokenKey);
  }
  
  // Get refresh token
  Future<String?> getRefreshToken() async {
    return await _storage.read(key: _refreshTokenKey);
  }
  
  // Get username
  Future<String?> getUsername() async {
    return await _storage.read(key: _usernameKey);
  }
  
  // Get user ID
  Future<int?> getUserId() async {
    final userIdStr = await _storage.read(key: _userIdKey);
    return userIdStr != null ? int.tryParse(userIdStr) : null;
  }
  
  // Get first name
  Future<String?> getFirstName() async {
    return await _storage.read(key: _firstNameKey);
  }
  
  // Get last name
  Future<String?> getLastName() async {
    return await _storage.read(key: _lastNameKey);
  }
  
  // Get full name
  Future<String?> getFullName() async {
    return await _storage.read(key: _fullNameKey);
  }
  
  // Get role
  Future<String?> getRole() async {
    return await _storage.read(key: _roleKey);
  }
  
  // Check if token is expired
  Future<bool> isTokenExpired() async {
    final expiryStr = await _storage.read(key: _tokenExpiryKey);
    if (expiryStr == null) return true;
    
    try {
      final expiryTime = DateTime.parse(expiryStr);
      // 5 daqiqa oldin yangilash uchun
      return DateTime.now().isAfter(expiryTime.subtract(const Duration(minutes: 5)));
    } catch (e) {
      return true;
    }
  }
  
  // Check if user is logged in
  Future<bool> isLoggedIn() async {
    final accessToken = await getAccessToken();
    final refreshToken = await getRefreshToken();
    return accessToken != null && refreshToken != null;
  }
  
  // Clear all tokens (logout)
  Future<void> clearTokens() async {
    await _storage.delete(key: _accessTokenKey);
    await _storage.delete(key: _refreshTokenKey);
    await _storage.delete(key: _usernameKey);
    await _storage.delete(key: _userIdKey);
    await _storage.delete(key: _tokenExpiryKey);
    await _storage.delete(key: _firstNameKey);
    await _storage.delete(key: _lastNameKey);
    await _storage.delete(key: _fullNameKey);
    await _storage.delete(key: _roleKey);
  }
  
  // Clear all storage
  Future<void> clearAll() async {
    await _storage.deleteAll();
  }
}
