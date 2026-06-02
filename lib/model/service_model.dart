class ServiceModel {
  final int id;
  final String name;
  final double tariff;

  ServiceModel({
    required this.id,
    required this.name,
    required this.tariff,
  });

  // Mengubah data JSON Postman menjadi objek model Flutter
  factory ServiceModel.fromJson(Map<String, dynamic> json) {
    return ServiceModel(
      id: json['id'] ?? 0,
      // Gunakan fallback nama_layanan jika key di database menggunakan bahasa Indonesia
      name: json['name'] ?? json['nama_layanan'] ?? '', 
      tariff: double.tryParse(json['tariff']?.toString() ?? json['tarif']?.toString() ?? '0') ?? 0.0,
    );
  }
}