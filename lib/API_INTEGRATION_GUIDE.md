# API Integration Guide - PDAM Application

## Base Configuration
- **Base URL**: https://learn.smktelkom-mlg.sch.id/pdam
- **App Key**: da90760feb89bf96e5ac0f1029fc370c9f4597ba
- **Headers**: Automatically includes `Content-Type`, `Accept`, dan `app-key`

---

## Authentication Service

### 1. Login
```dart
final authService = AuthService();

final result = await authService.login(
  username: "user123",
  password: "password123",
);

if (result["success"] == true) {
  String token = result["token"];
  String role = result["role"];
  // Navigate based on role (ADMIN or CUSTOMER)
}
```

### 2. Register Admin
```dart
final result = await authService.registerAdmin(
  username: "admin123",
  password: "password123",
  name: "Admin Name",
  phone: "08123456789",
);
```

### 3. Register Customer
```dart
final result = await authService.registerCustomer(
  username: "customer123",
  password: "password123",
  name: "Customer Name",
  phone: "08123456789",
  email: "customer@example.com",
  address: "Jalan ABC No 123",
);
```

### 4. Get Current User Profile
```dart
final result = await authService.getCurrentUser(token: token);
if (result["success"] == true) {
  User user = result["data"];
}
```

### 5. Update Profile
```dart
final result = await authService.updateProfile(
  token: token,
  name: "New Name",
  phone: "08987654321",
  email: "newemail@example.com",
);
```

### 6. Change Password
```dart
final result = await authService.changePassword(
  token: token,
  oldPassword: "oldpassword",
  newPassword: "newpassword",
);
```

### 7. Logout
```dart
final result = await authService.logout(token: token);
```

---

## Bill Service

### 1. Get All Bills
```dart
final billService = BillService();

final result = await billService.getBills(
  token: token,
  customerId: null, // optional
  status: null, // optional: "pending", "paid", etc
);

if (result["success"] == true) {
  List<Bill> bills = result["data"];
}
```

### 2. Get Bill By ID
```dart
final result = await billService.getBillById(
  token: token,
  billId: "bill_123",
);
```

### 3. Get Bills by Customer
```dart
final result = await billService.getBillsByCustomer(
  token: token,
  customerId: "customer_123",
);

if (result["success"] == true) {
  List<Bill> bills = result["data"];
}
```

### 4. Create Bill (Admin Only)
```dart
final result = await billService.createBill(
  token: token,
  customerId: "customer_123",
  month: "2025-01",
  amount: 150000,
  dueDate: "2025-01-31",
);
```

### 5. Update Bill (Admin Only)
```dart
final result = await billService.updateBill(
  token: token,
  billId: "bill_123",
  month: "2025-02",
  amount: 160000,
  status: "paid",
  dueDate: "2025-02-28",
);
```

### 6. Delete Bill (Admin Only)
```dart
final result = await billService.deleteBill(
  token: token,
  billId: "bill_123",
);
```

---

## Customer Service

### 1. Get All Customers (Admin Only)
```dart
final customerService = CustomerService();

final result = await customerService.getCustomers(token: token);

if (result["success"] == true) {
  List<Customer> customers = result["data"];
}
```

### 2. Get Customer By ID
```dart
final result = await customerService.getCustomerById(
  token: token,
  customerId: "customer_123",
);
```

### 3. Create Customer (Admin Only)
```dart
final result = await customerService.createCustomer(
  token: token,
  name: "Budi Santoso",
  phone: "08123456789",
  address: "Jalan ABC No 123",
  email: "budi@example.com",
  accountNumber: "ACC001",
  meterNumber: "METER001",
);
```

### 4. Update Customer
```dart
final result = await customerService.updateCustomer(
  token: token,
  customerId: "customer_123",
  name: "Budi Santoso Updated",
  phone: "08987654321",
  address: "Jalan XYZ No 456",
  email: "budi.new@example.com",
);
```

### 5. Delete Customer (Admin Only)
```dart
final result = await customerService.deleteCustomer(
  token: token,
  customerId: "customer_123",
);
```

### 6. Search Customers (Admin Only)
```dart
final result = await customerService.searchCustomers(
  token: token,
  query: "Budi",
);

if (result["success"] == true) {
  List<Customer> customers = result["data"];
}
```

---

## Payment Service

### 1. Get All Payments (Admin Only)
```dart
final paymentService = PaymentService();

final result = await paymentService.getPayments(
  token: token,
  status: null, // optional: "pending", "approved", "rejected"
);

if (result["success"] == true) {
  List<Payment> payments = result["data"];
}
```

### 2. Get Payment By ID
```dart
final result = await paymentService.getPaymentById(
  token: token,
  paymentId: "payment_123",
);
```

### 3. Upload Payment Proof (Customer)
```dart
final result = await paymentService.uploadPaymentProof(
  token: token,
  billId: "bill_123",
  imagePath: "/path/to/image.jpg",
  paymentMethod: "transfer", // optional
);

if (result["success"] == true) {
  Payment payment = result["data"];
  // Payment uploaded and waiting for verification
}
```

### 4. Verify Payment (Admin Only)
```dart
final result = await paymentService.verifyPayment(
  token: token,
  paymentId: "payment_123",
  status: "approved", // or "rejected"
);
```

### 5. Reject Payment (Admin Only)
```dart
final result = await paymentService.rejectPayment(
  token: token,
  paymentId: "payment_123",
  reason: "Bukti tidak jelas", // optional
);
```

### 6. Get Payments By Bill
```dart
final result = await paymentService.getPaymentsByBill(
  token: token,
  billId: "bill_123",
);

if (result["success"] == true) {
  List<Payment> payments = result["data"];
}
```

### 7. Get Payment History (Customer)
```dart
final result = await paymentService.getPaymentHistory(
  token: token,
  customerId: "customer_123",
);

if (result["success"] == true) {
  List<Payment> payments = result["data"];
}
```

---

## Integration Examples

### Example 1: Fetch and Display Bills in Admin Screen
```dart
import 'package:flutter/material.dart';
import '../../services/bill_service.dart';
import '../../model/bill_model.dart';

class BillManagementScreen extends StatefulWidget {
  final String token;
  
  const BillManagementScreen({
    required this.token,
    super.key,
  });

  @override
  State<BillManagementScreen> createState() => _BillManagementScreenState();
}

class _BillManagementScreenState extends State<BillManagementScreen> {
  final billService = BillService();
  late Future<Map<String, dynamic>> billsFuture;

  @override
  void initState() {
    super.initState();
    billsFuture = billService.getBills(token: widget.token);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Kelola Tagihan")),
      body: FutureBuilder<Map<String, dynamic>>(
        future: billsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          final data = snapshot.data;
          if (data?['success'] != true) {
            return Center(child: Text(data?['message'] ?? 'Error'));
          }

          final List<Bill> bills = data?['data'] ?? [];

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

### Example 2: Upload Payment Proof (Customer)
```dart
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../services/payment_service.dart';

class UploadPaymentScreen extends StatefulWidget {
  final String token;
  final String billId;
  
  const UploadPaymentScreen({
    required this.token,
    required this.billId,
    super.key,
  });

  @override
  State<UploadPaymentScreen> createState() => _UploadPaymentScreenState();
}

class _UploadPaymentScreenState extends State<UploadPaymentScreen> {
  final paymentService = PaymentService();
  String? selectedImagePath;
  bool isLoading = false;

  Future<void> pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    
    if (pickedFile != null) {
      setState(() {
        selectedImagePath = pickedFile.path;
      });
    }
  }

  Future<void> uploadPayment() async {
    if (selectedImagePath == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pilih gambar terlebih dahulu')),
      );
      return;
    }

    setState(() => isLoading = true);

    final result = await paymentService.uploadPaymentProof(
      token: widget.token,
      billId: widget.billId,
      imagePath: selectedImagePath!,
      paymentMethod: 'transfer',
    );

    setState(() => isLoading = false);

    if (result['success'] == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Bukti pembayaran berhasil diunggah')),
      );
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result['message'] ?? 'Error')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Unggah Bukti Pembayaran")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            ElevatedButton(
              onPressed: pickImage,
              child: const Text("Pilih Gambar"),
            ),
            if (selectedImagePath != null)
              Image.file(File(selectedImagePath!)),
            ElevatedButton(
              onPressed: isLoading ? null : uploadPayment,
              child: isLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(),
                    )
                  : const Text("Unggah"),
            ),
          ],
        ),
      ),
    );
  }
}
```

---

## Error Handling

All service methods return a `Map<String, dynamic>` with the following structure:

```dart
{
  "success": true/false,
  "data": dynamic, // optional, contains the actual data
  "message": String, // error or success message
}
```

### Standard Error Handling:
```dart
final result = await service.method(parameters);

if (result["success"] == true) {
  // Handle success
  var data = result["data"];
} else {
  // Handle error
  String errorMessage = result["message"] ?? "Unknown error";
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(errorMessage)),
  );
}
```

---

## Notes

1. **Token Management**: Store token securely (use shared_preferences or similar)
2. **Authorization**: Add token to headers using "Bearer $token"
3. **Multipart Requests**: Payment image uploads use multipart/form-data
4. **Status Values**: Common statuses are "pending", "paid", "rejected", "approved"
5. **DateTime Format**: Use ISO 8601 format (YYYY-MM-DD)

