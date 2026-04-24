# Quick Start - API Integration

## 1. API Manzili

API base URL: `http://localhost:8000/api`

**Muhim:** Agar real qurilmada test qilsangiz, `localhost` o'rniga kompyuteringizning IP manzilini kiriting.

### API Manzilini O'zgartirish

Agar kerak bo'lsa, `lib/core/constants/api_constants.dart` faylida o'zgartiring:

```dart
static const String baseUrl = 'http://YOUR_SERVER_IP:8000/api';
```

**Masalan:**
- Local test: `http://localhost:8000/api`
- Real qurilma: `http://192.168.1.100:8000/api` (kompyuteringizning IP manzili)

## 2. Paketlarni O'rnatish

```bash
cd girgitton
flutter pub get
```

## 3. Ilovani Ishga Tushirish

```bash
flutter run
```

## 4. Login Qilish

1. Ilovani oching
2. Username va password kiriting
3. "Kirish" tugmasini bosing
4. Muvaffaqiyatli bo'lsa, dashboard ga o'tasiz

## 5. Auto Login Test

1. Ilovani yoping
2. Qayta oching
3. Avtomatik dashboard ga o'tishi kerak (login so'ramasligi kerak)

## 6. Logout

1. Profile sahifasiga o'ting
2. "Chiqish" tugmasini bosing
3. Login sahifasiga qaytasiz

## Asosiy Fayllar

### API Configuration
- `lib/core/constants/api_constants.dart` - API manzil va sozlamalar

### Services
- `lib/core/services/auth_service.dart` - Login, logout, token management
- `lib/core/services/api_service.dart` - API requests (login, refresh)
- `lib/core/services/token_storage_service.dart` - Token storage (secure)
- `lib/core/services/http_interceptor.dart` - Authenticated requests

### UI
- `lib/features/auth/presentation/login_screen.dart` - Login sahifasi
- `lib/features/profile/presentation/profile_screen.dart` - Profile va logout

### Routing
- `lib/core/routing/app_router.dart` - Auto login redirect

## Boshqa API Requestlar

Boshqa API endpointlar uchun `HttpInterceptor` dan foydalaning:

```dart
final interceptor = HttpInterceptor();

// GET
final response = await interceptor.get('/api/endpoint/');

// POST
final response = await interceptor.post('/api/endpoint/', body: {...});

// PUT
final response = await interceptor.put('/api/endpoint/', body: {...});

// DELETE
final response = await interceptor.delete('/api/endpoint/');
```

Misol: `lib/core/services/orders_api_service.dart`

## Xatoliklarni Hal Qilish

### "Serverga ulanishda xatolik"
✅ Backend server ishlab turganini tekshiring
✅ API URL to'g'ri ekanligini tekshiring
✅ Network connection borligini tekshiring

### "Token yangilashda xatolik"
✅ Refresh token endpoint ishlayotganini tekshiring
✅ Backend da refresh token muddati tugamaganligini tekshiring

### Auto login ishlamayapti
✅ Birinchi marta login qilganingizda tokenlar saqlanganini tekshiring
✅ `flutter clean` va `flutter pub get` bajaring

## Backend Requirements

Backend API quyidagi endpointlarni qo'llab-quvvatlashi kerak:

### POST /api/auth/login/
**Full URL:** `http://localhost:8000/api/auth/login/`

Request:
```json
{
  "login": "username",
  "password": "password"
}
```

Response (200):
```json
{
  "access_token": "eyJ0eXAiOiJKV1QiLCJhbGc...",
  "refresh_token": "eyJ0eXAiOiJKV1QiLCJhbGc...",
  "user": {
    "id": 1,
    "username": "username",
    "first_name": "First",
    "last_name": "Last",
    "full_name": "First Last",
    "role": "chef"
  }
}
```

### POST /api/auth/refresh/
**Full URL:** `http://localhost:8000/api/auth/refresh/`

Request:
```json
{
  "refresh": "refresh_token"
}
```

Response (200):
```json
{
  "access": "new_access_token"
}
```

## Keyingi Qadamlar

1. ✅ Login API integration - **TAYYOR**
2. ✅ Token storage - **TAYYOR**
3. ✅ Auto token refresh - **TAYYOR**
4. ✅ Auto login - **TAYYOR**
5. 🔄 Boshqa API endpointlarni ulash (orders, products, etc.)
6. 🔄 Error handling va user feedback yaxshilash
7. 🔄 Loading states va offline mode

## Yordam

Batafsil ma'lumot uchun `API_INTEGRATION.md` faylini o'qing.
