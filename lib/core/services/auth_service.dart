import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  static const _tokenKey = 'auth_token';
  static const _usernameKey = 'username';

  // Mock credentials
  static const _validUsername = 'admin';
  static const _validPassword = '1234';

  Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(_tokenKey);
    return token != null && token.isNotEmpty;
  }

  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  Future<String?> getUsername() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_usernameKey);
  }

  Future<bool> login(String username, String password) async {
    // Mock validation
    if (username == _validUsername && password == _validPassword) {
      final prefs = await SharedPreferences.getInstance();
      final token = 'mock_token_${DateTime.now().millisecondsSinceEpoch}';
      await prefs.setString(_tokenKey, token);
      await prefs.setString(_usernameKey, username);
      return true;
    }
    return false;
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    await prefs.remove(_usernameKey);
  }
}
