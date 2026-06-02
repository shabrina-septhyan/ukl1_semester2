# Debugging Guide - Backend Integration Issues

## Masalah yang Dihadapi
Error 404 saat login menunjukkan endpoint tidak ditemukan. Ini sudah diperbaiki dengan:

### ✅ Perubahan yang Sudah Dibuat:

1. **Endpoints Updated** 
   - Dari: `/api/auth/login` → Ke: `/auth` (tanpa /api/)
   - Semua endpoints di BillService, CustomerService, PaymentService juga sudah dihapus `/api/`nya

2. **AuthService Improvements**
   - Lebih robust dalam parsing response
   - Support berbagai format response dari backend
   - Better error messages dengan status code dan response body

3. **LoginScreen Improvements**
   - Input validation
   - Loading state indicator
   - Better error messages dengan debugging info
   - Disabled button saat loading

---

## Endpoint Struktur Sekarang

### Auth Endpoints
```
POST /auth                    → Login
POST /admins                  → Register Admin
POST /customers               → Register Customer
GET  /auth/me                 → Get Current User (with token)
PUT  /auth/profile            → Update Profile (with token)
POST /auth/change-password    → Change Password (with token)
POST /auth/logout             → Logout (with token)
```

### Bill Endpoints
```
GET    /bills                           → Get All Bills
GET    /bills/{id}                      → Get Bill By ID
GET    /customers/{id}/bills            → Get Bills by Customer
POST   /bills                           → Create Bill
PUT    /bills/{id}                      → Update Bill
DELETE /bills/{id}                      → Delete Bill
```

### Customer Endpoints
```
GET    /customers                       → Get All Customers
GET    /customers/{id}                  → Get Customer By ID
GET    /customers/search?q={query}      → Search Customers
POST   /customers                       → Create Customer
PUT    /customers/{id}                  → Update Customer
DELETE /customers/{id}                  → Delete Customer
```

### Payment Endpoints
```
GET    /payments                        → Get All Payments
GET    /payments/{id}                   → Get Payment By ID
GET    /bills/{id}/payments             → Get Bill Payments
GET    /customers/{id}/payments         → Get Customer Payment History
POST   /payments                        → Upload Payment Proof (multipart)
PUT    /payments/{id}/verify            → Verify Payment
PUT    /payments/{id}/reject            → Reject Payment
```

---

## Expected Backend Response Format

### Success Response (200/201)
```json
{
  "success": true,
  "data": {
    "id": "...",
    "username": "...",
    "role": "ADMIN",
    "token": "..."
  },
  "message": "Login berhasil"
}
```

Or simple format (will be wrapped automatically):
```json
{
  "id": "...",
  "username": "...",
  "role": "ADMIN",
  "token": "..."
}
```

### Error Response (non-200)
```json
{
  "success": false,
  "message": "Invalid credentials"
}
```

---

## How to Debug

### 1. Check Console Logs
Saat login gagal, console akan menampilkan:
- Status code
- Response body lengkap
- Error message yang detail

### 2. Test dengan Postman
```bash
POST https://learn.smktelkom-mlg.sch.id/pdam/auth
Headers:
  Content-Type: application/json
  Accept: application/json
  app-key: da90760feb89bf96e5ac0f1029fc370c9f4597ba

Body:
{
  "username": "shabrinasep",
  "password": "password"
}
```

### 3. Verify Headers
Login screen sekarang memvalidasi input kosong. Pastikan:
- Username tidak kosong
- Password tidak kosong
- Network connection aktif

---

## Testing Checklist

- [ ] Coba login dengan credentials yang benar
- [ ] Periksa response di flutter console (print statement sudah ditambahkan)
- [ ] Verify endpoint path dengan postman/curl
- [ ] Check backend logs untuk error details
- [ ] Verify app-key header dikirim dengan setiap request
- [ ] Ensure token dari login response disimpan untuk request selanjutnya

---

## Next Steps

1. **Test Login**: Coba login dengan username/password yang valid di backend
2. **Verify Response**: Lihat format response dari backend di console
3. **Update Response Handling**: Jika format response berbeda, sesuaikan parsing di auth_service.dart
4. **Store Token**: Tambahkan token storage (shared_preferences) untuk keep user logged in
5. **Integrate Screens**: Update bill, customer, payment screens dengan API calls

---

## File yang Sudah Diubah

1. `lib/services/url.dart` - Base config + headers helper
2. `lib/services/auth_service.dart` - Better response handling
3. `lib/services/bill_service.dart` - Hapus /api/ dari endpoints
4. `lib/services/customer_service.dart` - Hapus /api/ dari endpoints
5. `lib/services/payment_service.dart` - Hapus /api/ dari endpoints
6. `lib/screens/auth/login_screen.dart` - Better error handling + loading state

