# Integration Status - PDAM Backend Connection

## ✅ BERHASIL - Login Integration Complete

Berdasarkan Postman test, login sudah berhasil dengan response format:

```json
{
  "success": true,
  "message": "User has login successfully.",
  "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
  "role": "CUSTOMER",
  "id": "123",
  "username": "shabrinasep"
}
```

Status Code: **201 Created** ✅

---

## 🔧 Perubahan yang Dilakukan untuk Sesuai Postman

### 1. Support Status Code 201
- Auth Service sekarang support `201 Created` (bukan hanya 200)
- Postman menunjukkan response 201 ✅

### 2. Token Storage Service (NEW)
Dibuat `StorageService` untuk menyimpan token ke SharedPreferences:

```dart
// Simpan token
await storageService.saveToken(token);

// Ambil token
String? token = await storageService.getToken();

// Simpan user data
await storageService.saveUserData(
  userId: id,
  username: username,
  role: role,
);

// Check login
bool logged = await storageService.isLoggedIn();

// Logout
await storageService.clearAll();
```

### 3. Login Screen Update
- Extract dan simpan token dari response
- Extract dan simpan user data
- Console logging dengan emoji (✅/❌)
- Loading state indicator

### 4. Dependencies
- Added `shared_preferences: ^2.2.2` di pubspec.yaml
- Jalankan `flutter pub get`

---

## 🎯 Endpoint Structure

Semua endpoints sudah sesuai tanpa `/api/`:

```
# Auth
POST /auth                    → Login (201 Created)
POST /admins                  → Register Admin
POST /customers               → Register Customer
GET  /auth/me                 → Get Current User
PUT  /auth/profile            → Update Profile
POST /auth/change-password    → Change Password
POST /auth/logout             → Logout

# Bills
GET    /bills                 → Get All Bills
POST   /bills                 → Create Bill
GET    /bills/{id}            → Get Bill By ID
PUT    /bills/{id}            → Update Bill
DELETE /bills/{id}            → Delete Bill
GET    /customers/{id}/bills  → Get Bills by Customer

# Customers
GET    /customers             → Get All Customers
POST   /customers             → Create Customer
GET    /customers/{id}        → Get Customer By ID
PUT    /customers/{id}        → Update Customer
DELETE /customers/{id}        → Delete Customer
GET    /customers/search      → Search Customers

# Payments
GET    /payments              → Get All Payments
POST   /payments              → Upload Payment Proof
GET    /payments/{id}         → Get Payment By ID
PUT    /payments/{id}/verify  → Verify Payment
PUT    /payments/{id}/reject  → Reject Payment
GET    /bills/{id}/payments   → Get Bill Payments
GET    /customers/{id}/payments → Get Customer Payment History
```

---

## 📝 Contoh: Menggunakan Token di Dashboard

```dart
import '../../services/storage_service.dart';
import '../../services/bill_service.dart';

class DashboardAdminScreen extends StatefulWidget {
  const DashboardAdminScreen({super.key});

  @override
  State<DashboardAdminScreen> createState() => _DashboardAdminScreenState();
}

class _DashboardAdminScreenState extends State<DashboardAdminScreen> {
  final billService = BillService();
  final storageService = StorageService();
  
  late Future<Map<String, dynamic>> billsFuture;

  @override
  void initState() {
    super.initState();
    billsFuture = _fetchBills();
  }

  Future<Map<String, dynamic>> _fetchBills() async {
    // Get token dari storage
    String? token = await storageService.getToken();
    
    if (token == null || token.isEmpty) {
      return {"success": false, "message": "Token tidak ditemukan"};
    }

    // Fetch bills dengan token
    return await billService.getBills(token: token);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Dashboard Admin")),
      body: FutureBuilder<Map<String, dynamic>>(
        future: billsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final data = snapshot.data;
          if (data == null || data['success'] != true) {
            return Center(
              child: Text(data?['message'] ?? 'Error loading data'),
            );
          }

          List<Bill> bills = data['data'] ?? [];

          return ListView.builder(
            itemCount: bills.length,
            itemBuilder: (context, index) {
              final bill = bills[index];
              return ListTile(
                title: Text(bill.month),
                subtitle: Text('Rp ${bill.amount}'),
                trailing: Chip(label: Text(bill.status)),
              );
            },
          );
        },
      ),
    );
  }
}
```

---

## 🔓 Logout Implementation

```dart
import '../../services/storage_service.dart';

Future<void> logout() async {
  final storageService = StorageService();
  String? token = await storageService.getToken();
  
  if (token != null) {
    await authService.logout(token: token);
  }
  
  // Clear stored data
  await storageService.clearAll();
  
  // Navigate to login
  Navigator.pushReplacementNamed(context, '/login');
}
```

---

## ✅ Sudah Diintegrasikan

| Feature | Status | File |
|---------|--------|------|
| Login dengan token storage | ✅ | login_screen.dart |
| Token management | ✅ | storage_service.dart |
| Auth endpoints | ✅ | auth_service.dart |
| Bill endpoints | ✅ | bill_service.dart |
| Customer endpoints | ✅ | customer_service.dart |
| Payment endpoints | ✅ | payment_service.dart |
| Response parsing | ✅ | All services |
| Status code 201 support | ✅ | auth_service.dart |

---

## 📋 TODO - Screen Integration

- [ ] Update DashboardAdminScreen untuk fetch data dengan token
- [ ] Update DashboardCustomerScreen untuk fetch data dengan token
- [ ] Update BillManagementScreen (admin) untuk fetch dari API
- [ ] Update BillCustomerScreen untuk fetch dari API
- [ ] Update PaymentHistoryScreen untuk fetch dari API
- [ ] Update UploadPaymentScreen untuk upload dengan token
- [ ] Update VerificationAdminScreen untuk fetch pending payments
- [ ] Add logout functionality di profile screens
- [ ] Add token refresh logic (jika diperlukan)
- [ ] Add error handling untuk invalid/expired token

---

## 🚀 Setup Instructions

1. **Install Dependencies**
   ```bash
   flutter pub get
   ```

2. **Test Login**
   - Buka app, coba login dengan credentials dari backend
   - Lihat console untuk ✅ atau ❌ status

3. **Check Token Storage**
   - Token akan otomatis disimpan ke SharedPreferences
   - Bisa diakses di screen lain via StorageService

4. **Update Other Screens**
   - Import StorageService
   - Get token: `String? token = await storageService.getToken();`
   - Pass token ke service methods

---

## 📞 Troubleshooting

### Token tidak tersimpan
- Check SharedPreferences permissions di AndroidManifest.xml
- Check iOS permissions

### Request dengan token gagal
- Verify token format di console log
- Check header: `Authorization: Bearer {token}`
- Verify token tidak expired

### CORS atau network error
- Check network connectivity
- Verify baseUrl sudah benar
- Check app-key header di setiap request

