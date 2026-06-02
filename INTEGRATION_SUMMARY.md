# Backend Integration Summary - PDAM Application

## ✅ Completed Integration

### 1. URL Configuration (url.dart)
- ✅ Base URL: `https://learn.smktelkom-mlg.sch.id/pdam`
- ✅ App Key: `da90760feb89bf96e5ac0f1029fc370c9f4597ba`
- ✅ Headers helper function with app-key included

### 2. Models Updated
- ✅ `User`: Added fromJson/toJson, username, phone fields
- ✅ `Bill`: Added customer_id, dueDate, createdAt fields
- ✅ `Customer`: Added email, accountNumber, meterNumber fields
- ✅ `Payment`: Added paymentMethod, paymentDate, approvedAt, approvedBy fields

### 3. Authentication Service (auth_service.dart)
Implemented methods:
- ✅ `login()` - User login
- ✅ `registerAdmin()` - Create new admin account
- ✅ `registerCustomer()` - Create new customer account
- ✅ `getCurrentUser()` - Get current user profile
- ✅ `updateProfile()` - Update user profile
- ✅ `changePassword()` - Change user password
- ✅ `logout()` - User logout

### 4. Bill Service (bill_service.dart)
Implemented methods:
- ✅ `getBills()` - Get all bills (with filters)
- ✅ `getBillById()` - Get single bill by ID
- ✅ `getBillsByCustomer()` - Get bills for specific customer
- ✅ `createBill()` - Create new bill (Admin)
- ✅ `updateBill()` - Update bill (Admin)
- ✅ `deleteBill()` - Delete bill (Admin)

### 5. Customer Service (customer_service.dart)
Implemented methods:
- ✅ `getCustomers()` - Get all customers
- ✅ `getCustomerById()` - Get single customer
- ✅ `createCustomer()` - Create new customer (Admin)
- ✅ `updateCustomer()` - Update customer data
- ✅ `deleteCustomer()` - Delete customer (Admin)
- ✅ `searchCustomers()` - Search customers by name

### 6. Payment Service (payment_service.dart)
Implemented methods:
- ✅ `getPayments()` - Get all payments (with status filter)
- ✅ `getPaymentById()` - Get single payment
- ✅ `uploadPaymentProof()` - Upload payment proof image (Customer)
- ✅ `verifyPayment()` - Verify payment (Admin)
- ✅ `rejectPayment()` - Reject payment with reason (Admin)
- ✅ `getPaymentsByBill()` - Get payments for specific bill
- ✅ `getPaymentHistory()` - Get payment history for customer

## 📋 API Endpoints Summary

### Authentication
- `POST /api/auth/login` - Login
- `POST /api/admins` - Register admin
- `POST /api/customers` - Register customer
- `GET /api/auth/me` - Get current user
- `PUT /api/auth/profile` - Update profile
- `POST /api/auth/change-password` - Change password
- `POST /api/auth/logout` - Logout

### Bills
- `GET /api/bills` - Get all bills
- `GET /api/bills/{id}` - Get bill by ID
- `GET /api/customers/{id}/bills` - Get customer bills
- `POST /api/bills` - Create bill
- `PUT /api/bills/{id}` - Update bill
- `DELETE /api/bills/{id}` - Delete bill

### Customers
- `GET /api/customers` - Get all customers
- `GET /api/customers/{id}` - Get customer by ID
- `GET /api/customers/search?q={query}` - Search customers
- `POST /api/customers` - Create customer
- `PUT /api/customers/{id}` - Update customer
- `DELETE /api/customers/{id}` - Delete customer

### Payments
- `GET /api/payments` - Get all payments
- `GET /api/payments/{id}` - Get payment by ID
- `GET /api/bills/{id}/payments` - Get bill payments
- `GET /api/customers/{id}/payments` - Get customer payment history
- `POST /api/payments` - Upload payment proof (multipart)
- `PUT /api/payments/{id}/verify` - Verify payment
- `PUT /api/payments/{id}/reject` - Reject payment

## 🔧 How to Use in Screens

### Step 1: Import Services
```dart
import 'package:ukl1_smster2/services/bill_service.dart';
import 'package:ukl1_smster2/services/auth_service.dart';
// etc.
```

### Step 2: Create Service Instance
```dart
final billService = BillService();
```

### Step 3: Call Methods with Token
```dart
final result = await billService.getBills(token: userToken);
if (result['success'] == true) {
  List<Bill> bills = result['data'];
}
```

## 🚀 Next Steps for Screen Integration

### Admin Screens to Update:
1. **dashboard_admin.dart** - Show dashboard with stats
2. **bill_management.dart** - Fetch bills from API
3. **customer_management.dart** - Fetch and manage customers
4. **verification_admin.dart** - Fetch pending payments for verification
5. **profile_admin.dart** - Show admin profile from API

### Customer Screens to Update:
1. **dashboard_customer.dart** - Show customer's bills overview
2. **bill_customer.dart** - Fetch customer's bills
3. **payment_history.dart** - Fetch payment history
4. **upload_payment.dart** - Upload payment proof
5. **profile_customer.dart** - Show customer profile from API

## 📱 Example: Updating bill_management.dart

Replace hardcoded data with API calls:

```dart
// Before (hardcoded):
children: [
  _billCard("Budi Santoso", "Januari 2025", "Rp 120.000"),
  _billCard("Siti Aminah", "Februari 2025", "Rp 135.000"),
]

// After (with API):
body: FutureBuilder<Map<String, dynamic>>(
  future: billService.getBills(token: token),
  builder: (context, snapshot) {
    if (snapshot.connectionState == ConnectionState.waiting) {
      return const Center(child: CircularProgressIndicator());
    }
    
    if (snapshot.hasError || snapshot.data?['success'] != true) {
      return const Center(child: Text('Failed to load bills'));
    }
    
    final bills = snapshot.data?['data'] as List<Bill>;
    return ListView.builder(
      itemCount: bills.length,
      itemBuilder: (context, index) {
        return _billCard(bills[index]);
      },
    );
  },
)
```

## ⚙️ Configuration Details

- **Base URL**: https://learn.smktelkom-mlg.sch.id/pdam
- **App Key Header**: da90760feb89bf96e5ac0f1029fc370c9f4597ba
- **Content Type**: application/json
- **Authorization**: Bearer {token}

## 📚 Documentation

Full documentation with examples is available in:
- `lib/API_INTEGRATION_GUIDE.md`

## ✨ Key Features

1. ✅ Error handling in all methods
2. ✅ Support for filters and optional parameters
3. ✅ Multipart form data for image uploads
4. ✅ JSON serialization for models
5. ✅ Proper HTTP status code handling
6. ✅ Token-based authentication
7. ✅ App key in headers for API security

