# API Integration - Login va Token Management

## Qo'shilgan Funksiyalar

### 1. **Login API Integration**
- Real API orqali login qilish
- Username va password yuborish
- Access token va refresh token qabul qilish

### 2. **Token Storage**
- Tokenlar xavfsiz saqlash (Flutter Secure Storage)
- Access token
- Refresh token
- User ma'lumotlari (username, user_id)

### 3. **Auto Token Refresh**
- Token muddati tugashidan 5 daqiqa oldin avtomatik yangilanadi
- Har bir API request oldidan token tekshiriladi
- Agar token expired bo'lsa, avtomatik refresh qilinadi

### 4. **Auto Login**
- Ilova ochilganda avtomatik login tekshiriladi
- Agar token mavjud bo'lsa, dashboard ga yo'naltiriladi
- Agar token yo'q bo'lsa, login sahifasiga yo'naltiriladi

## API Configuration

`lib/core/constants/api_constants.dart` faylida API manzilini o'zgartiring:

```dart
static const String baseUrl = 'http://localhost:8000';
```

**Muhim:** Agar real qurilmada test qilsangiz, `localhost` o'rniga kompyuteringizning IP manzilini kiriting:
```dart
static const String baseUrl = 'http://192.168.1.100:8000';
```

## API Endpoints

### Login
- **Endpoint:** `/api/auth/login/`
- **Method:** POST
- **Request Body:**
```json
{
  "login": "username",
  "password": "password"
}
```
- **Response:**
```json
{
  "access_token": "...",
  "refresh_token": "...",
  "user": {
    "id": 1,
    "username": "username",
    "first_name": "...",
    "last_name": "..."
  }
}
```

### Refresh Token
- **Endpoint:** `/api/auth/refresh/`
- **Method:** POST
- **Request Body:**
```json
{
  "refresh": "refresh_token"
}
```
- **Response:**
```json
{
  "access": "new_access_token"
}
```

## Qanday Ishlaydi

### 1. Login Jarayoni
1. Foydalanuvchi username va password kiritadi
2. `AuthService.login()` API ga so'rov yuboradi
3. Muvaffaqiyatli bo'lsa, tokenlar `TokenStorageService` ga saqlanadi
4. Foydalanuvchi dashboard ga yo'naltiriladi

### 2. Token Yangilash
1. Har bir API request oldidan token muddati tekshiriladi
2. Agar token 5 daqiqadan kam vaqt qolgan bo'lsa:
   - Refresh token orqali yangi access token olinadi
   - Yangi token saqlanadi
   - Request davom ettiriladi

### 3. Auto Login
1. Ilova ochilganda `AuthService.isLoggedIn()` chaqiriladi
2. Agar tokenlar mavjud bo'lsa:
   - Foydalanuvchi dashboard ga yo'naltiriladi
3. Agar tokenlar yo'q bo'lsa:
   - Login sahifasi ko'rsatiladi

## Authenticated Requests

Boshqa API requestlar uchun `HttpInterceptor` dan foydalaning:

```dart
final interceptor = HttpInterceptor();

// GET request
final response = await interceptor.get('/api/orders/');

// POST request
final response = await interceptor.post(
  '/api/orders/',
  body: {'key': 'value'},
);

// PUT request
final response = await interceptor.put(
  '/api/orders/1/',
  body: {'key': 'value'},
);

// DELETE request
final response = await interceptor.delete('/api/orders/1/');
```

## Logout

```dart
final authService = AuthService();
await authService.logout();
// Foydalanuvchi login sahifasiga yo'naltiriladi
```

## Xavfsizlik

- Tokenlar `flutter_secure_storage` orqali xavfsiz saqlanadi
- Android: EncryptedSharedPreferences
- iOS: Keychain
- Web: Web Crypto API
- Desktop: Platform-specific secure storage

## Test Qilish

1. Backend serverni ishga tushiring
2. `api_constants.dart` da to'g'ri URL ni kiriting
3. Ilovani ishga tushiring
4. Login qiling
5. Ilovani yoping va qayta oching - avtomatik login bo'lishi kerak

## Troubleshooting

### "Serverga ulanishda xatolik"
- Backend server ishlab turganini tekshiring
- API URL to'g'ri ekanligini tekshiring
- Network connection borligini tekshiring

### "Token yangilashda xatolik"
- Refresh token endpoint to'g'ri ishlayotganini tekshiring
- Refresh token muddati tugamaganligini tekshiring

### Auto login ishlamayapti
- Tokenlar to'g'ri saqlanganligini tekshiring
- `TokenStorageService.isLoggedIn()` true qaytarayotganini tekshiring
