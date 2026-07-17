class ServiceModel {
  final String id;
  final String name;
  final double minUsage;
  final double maxUsage;
  final double price; // equivalent to tariff
  final String? ownerToken;
  final String? createdAt;
  final String? updatedAt;

  ServiceModel({
    required this.id,
    required this.name,
    required this.minUsage,
    required this.maxUsage,
    required this.price,
    this.ownerToken,
    this.createdAt,
    this.updatedAt,
  });

  factory ServiceModel.fromJson(Map<String, dynamic> json) {
    return ServiceModel(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? json['nama_layanan']?.toString() ?? '',
      minUsage: double.tryParse(json['min_usage']?.toString() ?? '0') ?? 0.0,
      maxUsage: double.tryParse(json['max_usage']?.toString() ?? '0') ?? 0.0,
      price: double.tryParse(json['price']?.toString() ?? json['tariff']?.toString() ?? json['tarif']?.toString() ?? '0') ?? 0.0,
      ownerToken: json['owner_token']?.toString(),
      createdAt: json['createdAt']?.toString() ?? json['created_at']?.toString(),
      updatedAt: json['updatedAt']?.toString() ?? json['updated_at']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'min_usage': minUsage,
      'max_usage': maxUsage,
      'price': price,
      'owner_token': ownerToken,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
    };
  }

  // Helper for UI
  double get tariff => price;
}