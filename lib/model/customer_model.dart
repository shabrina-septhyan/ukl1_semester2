class Customer {
  final String id;
  final String name;
  final String phone;
  final String address;
  final String email;
  final String accountNumber;
  final String? meterNumber;

  Customer({
    required this.id,
    required this.name,
    required this.phone,
    required this.address,
    required this.email,
    required this.accountNumber,
    this.meterNumber,
  });

  factory Customer.fromJson(Map<String, dynamic> json) {
    return Customer(
      id: json['id'].toString(),
      name: json['name'] ?? '',
      phone: json['phone'] ?? '',
      address: json['address'] ?? '',
      email: json['email'] ?? '',
      accountNumber: json['account_number'] ?? '',
      meterNumber: json['meter_number'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'phone': phone,
      'address': address,
      'email': email,
      'account_number': accountNumber,
      'meter_number': meterNumber,
    };
  }
}