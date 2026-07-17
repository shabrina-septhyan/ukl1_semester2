import 'customer_model.dart'; // Pastikan path ini sesuai dengan struktur folder projekmu

class Bill {
  final String id;
  final String customerId;
  final String? adminId;
  final int month;
  final int year;
  final String measurementNumber;
  final double usageValue;
  final double price;
  final String serviceId;
  final String status; // Menjaga kompatibilitas logic UI lama
  final String? ownerToken;
  final String? createdAt;
  final String? updatedAt;
  final Customer? customer; // Menggunakan Objek Customer asli, bukan Map lagi
  final dynamic payments; // Bisa berupa Map atau List tergantung respon backend
  final bool? verifiedPayment;

  Bill({
    required this.id,
    required this.customerId,
    this.adminId,
    required this.month,
    required this.year,
    required this.measurementNumber,
    required this.usageValue,
    required this.price,
    required this.serviceId,
    required this.status,
    this.ownerToken,
    this.createdAt,
    this.updatedAt,
    this.customer,
    this.payments,
    this.verifiedPayment,
  });

  factory Bill.fromJson(Map<String, dynamic> json) {
    // Penanganan konversi data customer yang sangat aman dari segala bentuk tipe data
    Customer? parsedCustomer;
    if (json['customer'] != null) {
      if (json['customer'] is Map<String, dynamic>) {
        parsedCustomer = Customer.fromJson(json['customer'] as Map<String, dynamic>);
      } else if (json['customer'] is Customer) {
        parsedCustomer = json['customer'] as Customer;
      }
    }

    return Bill(
      id: json['id']?.toString() ?? '',
      customerId: json['customer_id']?.toString() ?? '',
      adminId: json['admin_id']?.toString(),
      month: int.tryParse(json['month']?.toString() ?? '1') ?? 1,
      year: int.tryParse(json['year']?.toString() ?? '2024') ?? 2024,
      measurementNumber: json['measurement_number']?.toString() ?? '',
      usageValue: double.tryParse(json['usage_value']?.toString() ?? '0') ?? 0,
      price: double.tryParse(json['price']?.toString() ?? '0') ?? 0,
      serviceId: json['service_id']?.toString() ?? '',
      status: (json['paid']?.toString() ?? json['status']?.toString() ?? 'false'),
      ownerToken: json['owner_token']?.toString(),
      createdAt: json['createdAt']?.toString() ?? json['created_at']?.toString(),
      updatedAt: json['updatedAt']?.toString() ?? json['updated_at']?.toString(),
      customer: parsedCustomer,
      payments: json['payments'],
      verifiedPayment: json['verified_payment'] is bool
          ? json['verified_payment'] 
          : (json['verified_payment']?.toString() == 'true'),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'customer_id': customerId,
      'admin_id': adminId,
      'month': month,
      'year': year,
      'measurement_number': measurementNumber,
      'usage_value': usageValue,
      'price': price,
      'service_id': serviceId,
      'paid': status == 'true',
      'owner_token': ownerToken,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
      'customer': customer?.toJson(),
    };
  }
}