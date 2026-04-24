class ApiConstants {
  // Base URL - Production server
  // Agar local test qilmoqchi bo'lsangiz, quyidagi qatorni uncomment qiling
  // static const String baseUrl = 'http://localhost:8000/api';
  
  static const String baseUrl = 'https://dastyor-backend-production.up.railway.app/api';
  
  // Auth endpoints
  static const String loginEndpoint = '/auth/login/';
  static const String refreshEndpoint = '/auth/refresh/';
  
  // Headers
  static const Map<String, String> headers = {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };
  
  // Timeout
  static const Duration timeout = Duration(seconds: 30);
  
  // Full URLs for reference
  static String get loginUrl => '$baseUrl$loginEndpoint';
  static String get refreshUrl => '$baseUrl$refreshEndpoint';
}
