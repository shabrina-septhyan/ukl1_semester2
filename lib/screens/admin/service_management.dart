import 'package:flutter/material.dart';
import '../../model/service_model.dart';
import '../../services/service_service.dart';
import '../../services/storage_service.dart';

class ServiceManagementScreen extends StatefulWidget {
  const ServiceManagementScreen({super.key});

  @override
  State<ServiceManagementScreen> createState() => _ServiceManagementScreenState();
}

class _ServiceManagementScreenState extends State<ServiceManagementScreen> {
  final serviceService = ServiceService();
  final storageService = StorageService();
  late Future<Map<String, dynamic>> _servicesFuture;

  @override
  void initState() {
    super.initState();
    // Inisialisasi awal mengambil data dari API saat halaman dimuat
    _servicesFuture = _loadServicesData();
  }

  Future<Map<String, dynamic>> _loadServicesData() async {
    // Memasukkan token terbaru Anda untuk bypass masalah expired session
    const String terbaruToken = "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpZCI6MTMwOSwicm9sZSI6IkFETUlOIiwiaWF0IjoxNzgwMzk1NDE2LCJleHAiOjE3ODA0ODE4MTZ9.ikPS5H4ItN3WT97Q18IfJGfb1Kf5gktmp-Y3vl4wDzg";
    
    return serviceService.getServices(token: terbaruToken);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9FAFB),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          "Kelola Layanan",
          style: TextStyle(color: Colors.black, fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ),
      body: FutureBuilder<Map<String, dynamic>>(
        future: _servicesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: Color(0xFF2563EB)));
          }

          if (snapshot.hasError || snapshot.data?['success'] != true) {
            return Center(
              child: Text(snapshot.data?['message'] ?? "Gagal memuat data layanan"),
            );
          }

          final List<dynamic> rawData = snapshot.data!['data'] ?? [];
          final List<ServiceModel> listLayanan = rawData.map((json) => ServiceModel.fromJson(json)).toList();

          if (listLayanan.isEmpty) {
            return const Center(child: Text("Tidak ada data layanan tersedia"));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(20),
            itemCount: listLayanan.length,
            itemBuilder: (context, index) {
              final layanan = listLayanan[index];
              return _buildServiceCard(layanan);
            },
          );
        },
      ),
    );
  }

  Widget _buildServiceCard(ServiceModel layanan) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.shade100),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFFE8F0FF),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.water_drop, color: Color(0xFF2563EB)),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  layanan.name,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                ),
                const SizedBox(height: 4),
                Text(
                  "Tarif: Rp ${layanan.tariff.toStringAsFixed(0)} / m³",
                  style: const TextStyle(color: Colors.grey, fontSize: 12),
                ),
              ],
            ),
          ),
          Row(
            children: [
              IconButton(
                icon: const Icon(Icons.edit_outlined, size: 20, color: Color(0xFF2563EB)),
                onPressed: () {
                  // Tempat aksi pengeditan data layanan
                },
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline, size: 20, color: Colors.red),
                onPressed: () {
                  // Tempat aksi penghapusan data layanan
                },
              ),
            ],
          )
        ],
      ),
    );
  }
}