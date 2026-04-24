import 'api_service.dart';
import 'token_storage_service.dart';

class AuthService {
  final ApiService _apiService = ApiService();
  final TokenStorageService _tokenStorage = TokenStorageService();

  // Check if user is logged in
  Future<bool> isLoggedIn() async {
    return await _tokenStorage.isLoggedIn();
  }

  // Get access token
  Future<String?> getToken() async {
    // Agar token expired bo'lsa, yangilash
    if (await _tokenStorage.isTokenExpired()) {
      final refreshed = await refreshToken();
      if (!refreshed) {
        return null;
      }
    }
    return await _tokenStorage.getAccessToken();
  }

  // Get username
  Future<String?> getUsername() async {
    return await _tokenStorage.getUsername();
  }

  // Get user ID
  Future<int?> getUserId() async {
    return await _tokenStorage.getUserId();
  }

  // Login with API
  Future<LoginResult> login(String username, String password) async {
    try {
      final result = await _apiService.login(
        username: username,
        password: password,
      );

      if (result['success']) {
        final data = result['data'];
        final user = data['user'];
        
        // Tokenlarni va user ma'lumotlarini saqlash
        await _tokenStorage.saveTokens(
          accessToken: data['access_token'],
          refreshToken: data['refresh_token'],
          username: user?['username'] ?? username,
          userId: user?['id'],
          firstName: user?['first_name'],
          lastName: user?['last_name'],
          fullName: user?['full_name'],
          role: user?['role'],
        );

        return LoginResult(
          success: true,
          message: 'Muvaffaqiyatli kirdingiz',
          user: user,
        );
      } else {
        return LoginResult(
          success: false,
          message: result['message'] ?? 'Login yoki parol noto\'g\'ri',
        );
      }
    } catch (e) {
      return LoginResult(
        success: false,
        message: 'Xatolik yuz berdi: ${e.toString()}',
      );
    }
  }

  // Refresh token
  Future<bool> refreshToken() async {
    try {
      final result = await _apiService.refreshToken();

      if (result['success']) {
        final data = result['data'];
        final currentRefreshToken = await _tokenStorage.getRefreshToken();
        
        await _tokenStorage.saveTokens(
          accessToken: data['access'],
          refreshToken: currentRefreshToken ?? data['refresh'] ?? '',
        );

        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  // Logout
  Future<void> logout() async {
    await _tokenStorage.clearTokens();
  }
}

// Login result model
class LoginResult {
  final bool success;
  final String message;
  final Map<String, dynamic>? user;

  LoginResult({
    required this.success,
    required this.message,
    this.user,
  });
}
