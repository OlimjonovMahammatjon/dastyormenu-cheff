# 🚀 Production API Setup - COMPLETE

## ✅ API Integration Tayyor

Login funksiyasi production API ga to'liq ulandi va test qilishga tayyor!

### 🌐 API Configuration

**Production Server:**
```
https://dastyor-backend-production.up.railway.app/api
```

**Endpoints:**
- Login: `POST /auth/login/`
- Refresh: `POST /auth/refresh/`

### 🔐 Demo Credentials

Rasmdan olingan test ma'lumotlari:
- **Username:** `Dehqon`
- **Password:** `Kamoliddin`

> Login sahifasida bu ma'lumotlar avtomatik to'ldirilgan

## 📱 Test Qilish

### 1. Ilovani Ishga Tushirish

```bash
cd girgitton
flutter run
```

### 2. Login Test

1. Ilova ochiladi
2. Login va parol avtomatik to'ldirilgan bo'ladi:
   - Login: `Dehqon`
   - Password: `Kamoliddin`
3. "Kirish" tugmasini bosing
4. ✅ Muvaffaqiyatli bo'lsa, dashboard ga o'tasiz

### 3. Auto Login Test

1. Login qiling
2. Ilovani yoping
3. Qayta oching
4. ✅ Avtomatik dashboard ga o'tishi kerak

### 4. Logout Test

1. Profile sahifasiga o'ting
2. "Chiqish" tugmasini bosing
3. ✅ Login sahifasiga qaytishi kerak

## 🔍 API Request/Response

### Login Request

```bash
curl -X POST \
  https://dastyor-backend-production.up.railway.app/api/auth/login/ \
  -H "Content-Type: application/json" \
  -d '{
    "login": "Dehqon",
    "password": "Kamoliddin"
  }'
```

### Expected Response (200)

```json
{
  "access_token": "eyJ0eXAiOiJKV1QiLCJhbGc...",
  "refresh_token": "eyJ0eXAiOiJKV1QiLCJhbGc...",
  "user": {
    "id": 1,
    "username": "Dehqon",
    "first_name": "...",
    "last_name": "...",
    "full_name": "...",
    "role": "chef",
    "organization": "...",
    "is_active": true,
    "created_at": "2024-04-23T10:41:47.287446-05:00",
    "updated_at": "2024-04-23T10:41:47.287446-05:00"
  }
}
```

## 🛠️ O'zgartirilgan Fayllar

### 1. `lib/core/constants/api_constants.dart`
```dart
static const String baseUrl = 
  'https://dastyor-backend-production.up.railway.app/api';
```

### 2. `lib/core/services/api_service.dart`
- Timeout handling qo'shildi
- SocketException handling
- Batafsil error messages
- Debug logging (print statements)

### 3. `lib/features/auth/presentation/login_screen.dart`
- Demo credentials: Dehqon / Kamoliddin
- API URL ko'rsatiladi
- Yaxshilangan error display

## 🐛 Troubleshooting

### "Internet aloqasi yo'q"

**Sabab:** Qurilmada internet yo'q yoki server ishlamayapti

**Yechim:**
1. Internet aloqasini tekshiring
2. Server ishlayotganini tekshiring:
   ```bash
   curl https://dastyor-backend-production.up.railway.app/api/auth/login/
   ```

### "Login yoki parol noto'g'ri"

**Sabab:** Noto'g'ri credentials

**Yechim:**
1. Username: `Dehqon` (katta harf bilan)
2. Password: `Kamoliddin` (katta harf bilan)
3. Backend da user mavjudligini tekshiring

### "Serverga ulanish vaqti tugadi"

**Sabab:** Server juda sekin javob bermoqda yoki ishlamayapti

**Yechim:**
1. Internet tezligini tekshiring
2. Server statusini tekshiring
3. Timeout vaqtini oshiring (api_constants.dart da)

### "Server xatolik qaytardi (500)"

**Sabab:** Backend server xatoligi

**Yechim:**
1. Backend logs ni tekshiring
2. Backend developer bilan bog'laning

## 📊 Debug Logging

API service da debug logging yoqilgan. Flutter logs da quyidagilarni ko'rasiz:

```
🔵 Login request to: https://dastyor-backend-production.up.railway.app/api/auth/login/
🔵 Request body: {"login": "Dehqon", "password": "***"}
🔵 Response status: 200
🔵 Response body: {"access_token": "...", ...}
```

Logs ni ko'rish:
```bash
flutter logs
```

## 🔄 Local Development

Agar local backend bilan test qilmoqchi bo'lsangiz:

### 1. API Constants ni O'zgartiring

`lib/core/constants/api_constants.dart`:
```dart
// Production
// static const String baseUrl = 'https://dastyor-backend-production.up.railway.app/api';

// Local
static const String baseUrl = 'http://localhost:8000/api';
```

### 2. Backend Serverni Ishga Tushiring

```bash
python manage.py runserver
```

### 3. Real Qurilmada Test (Local)

Agar telefonda test qilsangiz, kompyuter IP manzilini ishlating:

```dart
static const String baseUrl = 'http://192.168.1.100:8000/api';
```

Backend:
```bash
python manage.py runserver 0.0.0.0:8000
```

## ✨ Qo'shimcha Xususiyatlar

### 1. Auto Token Refresh ✅
- Token 5 daqiqa oldin avtomatik yangilanadi
- Har bir API request oldidan tekshiriladi

### 2. Secure Storage ✅
- Tokenlar encrypted storage da saqlanadi
- Platform-specific security

### 3. Error Handling ✅
- Network errors
- Timeout errors
- Server errors
- User-friendly messages

### 4. Loading States ✅
- Login button loading indicator
- Disabled inputs during loading

### 5. Form Validation ✅
- Required field validation
- Real-time error display

## 🎯 Keyingi Qadamlar

1. ✅ **Login API** - TAYYOR
2. ✅ **Token Management** - TAYYOR
3. ✅ **Auto Login** - TAYYOR
4. ✅ **Production API** - TAYYOR
5. 🔄 **Orders API Integration**
6. 🔄 **Real-time Updates**
7. 🔄 **Push Notifications**

## 📞 Yordam

Muammolar bo'lsa:
1. Flutter logs ni tekshiring: `flutter logs`
2. API ni Postman da test qiling
3. Backend logs ni tekshiring
4. Network traffic ni tekshiring

---

**🎉 Login API production server ga muvaffaqiyatli ulandi!**

Test qilish uchun:
```bash
flutter run
```

Login: `Dehqon`  
Password: `Kamoliddin`
