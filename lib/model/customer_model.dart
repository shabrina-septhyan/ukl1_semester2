class Customer {
  final String id;
  final String? userId;
  final String customerNumber;
  final String name;
  final String phone;
  final String address;
  final String? serviceId;
  final String? ownerToken;
  final String? createdAt;
  final String? updatedAt;

  Customer({
    required this.id,
    this.userId,
    required this.customerNumber,
    required this.name,
    required this.phone,
    required this.address,
    this.serviceId,
    this.ownerToken,
    this.createdAt,
    this.updatedAt,
  });

  factory Customer.fromJson(Map<String, dynamic> json) {
    return Customer(
      id: json['id'].toString(),
      userId: json['user_id']?.toString(),
      customerNumber: json['customer_number']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      phone: json['phone']?.toString() ?? '',
      address: json['address']?.toString() ?? '',
      serviceId: json['service_id']?.toString(),
      ownerToken: json['owner_token']?.toString(),
      createdAt: json['createdAt']?.toString() ?? json['created_at']?.toString(),
      updatedAt: json['updatedAt']?.toString() ?? json['updated_at']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'customer_number': customerNumber,
      'name': name,
      'phone': phone,
      'address': address,
      'service_id': serviceId,
      'owner_token': ownerToken,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
    };
  }
}