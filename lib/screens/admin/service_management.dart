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
  final _serviceService = ServiceService();
  final _storageService = StorageService();
  late Future<Map<String, dynamic>> _servicesFuture;

  @override
  void initState() {
    super.initState();
    _servicesFuture = _fetchData();
  }

  Future<Map<String, dynamic>> _fetchData() async {
    final token = await _storageService.getToken();
    if (token == null) return {'success': false, 'message': 'Token missing'};
    return await _serviceService.getServices(token: token);
  }

  Future<void> _handleRefresh() async {
    setState(() {
      _servicesFuture = _fetchData();
    });
    await _servicesFuture;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9FAFB),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.black87, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "Kelola Layanan",
          style: TextStyle(
            color: Colors.black, 
            fontSize: 16, 
            fontWeight: FontWeight.bold
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_outline, color: Color(0xFF2563EB)),
            onPressed: () => _showServiceDialog(null),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _handleRefresh,
        color: const Color(0xFF2563EB),
        child: FutureBuilder<Map<String, dynamic>>(
          future: _servicesFuture,
          builder: (context, snapshot) {
            // State: Sedang Loading
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(color: Color(0xFF2563EB))
              );
            }

            // State: Gagal / Error
            if (snapshot.hasError || snapshot.data?['success'] != true) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Text(
                    snapshot.data?['message'] ?? "Gagal memuat data layanan",
                    textAlign: TextAlign.center,
                  ),
                ),
              );
            }

            // State: Berhasil mengambil raw data
            final List<dynamic> rawData = snapshot.data!['data'] ?? [];
            
            // Konversi ke List<ServiceModel> secara aman
            final List<ServiceModel> listLayanan = rawData
                .map((json) => ServiceModel.fromJson(json))
                .toList();

            // State: Data Kosong
            if (listLayanan.isEmpty) {
              return SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: Container(
                  height: MediaQuery.of(context).size.height * 0.7,
                  alignment: Alignment.center,
                  child: const Text("Tidak ada data layanan tersedia"),
                ),
              );
            }

            // State: Data Berhasil Ditampilkan
            return ListView.builder(
              padding: const EdgeInsets.all(20),
              physics: const AlwaysScrollableScrollPhysics(),
              itemCount: listLayanan.length,
              itemBuilder: (context, index) {
                final layanan = listLayanan[index];
                return _buildServiceCard(layanan);
              },
            );
          },
        ),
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
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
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
                  "Tarif: Rp ${layanan.price.toStringAsFixed(0)}",
                  style: const TextStyle(color: Colors.grey, fontSize: 12),
                ),
                const SizedBox(height: 2),
                Text(
                  "Penggunaan: ${layanan.minUsage} - ${layanan.maxUsage}",
                  style: const TextStyle(color: Colors.grey, fontSize: 10),
                ),
              ],
            ),
          ),
          Row(
            children: [
              InkWell(
                onTap: () => _showServiceDialog(layanan),
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFF2563EB).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.edit_outlined, size: 18, color: Color(0xFF2563EB)),
                ),
              ),
              const SizedBox(width: 8),
              InkWell(
                onTap: () => _showDeleteConfirm(layanan),
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEF4444).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.delete_outline, size: 18, color: Color(0xFFEF4444)),
                ),
              ),
            ],
          )
        ],
      ),
    );
  }

  void _showDeleteConfirm(ServiceModel layanan) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Hapus Layanan?'),
        content: Text('Anda yakin ingin menghapus layanan ${layanan.name}? Aksi ini tidak dapat dibatalkan.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              final token = await _storageService.getToken();
              if (token != null) {
                final result = await _serviceService.deleteService(token: token, serviceId: layanan.id);
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(result['message'] ?? 'Berhasil dihapus'))
                  );
                  _handleRefresh();
                }
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFEF4444),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text('Hapus', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _showServiceDialog(ServiceModel? layanan) {
    final isEdit = layanan != null;
    final nameCtrl = TextEditingController(text: layanan?.name);
    final minUsageCtrl = TextEditingController(text: layanan?.minUsage.toString() ?? '0');
    final maxUsageCtrl = TextEditingController(text: layanan?.maxUsage.toString() ?? '0');
    final priceCtrl = TextEditingController(text: layanan?.price.toString() ?? '0');

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Text(isEdit ? 'Edit Layanan' : 'Tambah Layanan'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(labelText: 'Nama Layanan', border: OutlineInputBorder()),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: minUsageCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Minimal Penggunaan', border: OutlineInputBorder()),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: maxUsageCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Maksimal Penggunaan', border: OutlineInputBorder()),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: priceCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Harga / Tarif', border: OutlineInputBorder()),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal', style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              onPressed: () async {
                final name = nameCtrl.text.trim();
                final minUsage = double.tryParse(minUsageCtrl.text) ?? 0;
                final maxUsage = double.tryParse(maxUsageCtrl.text) ?? 0;
                final price = double.tryParse(priceCtrl.text) ?? 0;

                if (name.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Nama layanan wajib diisi')));
                  return;
                }

                Navigator.pop(context);
                final token = await _storageService.getToken();
                if (token == null) return;

                Map<String, dynamic> result;
                if (isEdit) {
                  result = await _serviceService.updateService(
                    token: token,
                    serviceId: layanan.id,
                    name: name,
                    minUsage: minUsage,
                    maxUsage: maxUsage,
                    price: price,
                  );
                } else {
                  result = await _serviceService.createService(
                    token: token,
                    name: name,
                    minUsage: minUsage,
                    maxUsage: maxUsage,
                    price: price,
                  );
                }

                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(result['message'] ?? 'Berhasil tersimpan'))
                  );
                  _handleRefresh();
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2563EB),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              child: const Text('Simpan', style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }
}