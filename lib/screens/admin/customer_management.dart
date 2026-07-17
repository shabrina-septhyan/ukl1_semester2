import 'dart:async';
import 'package:flutter/material.dart';
import '../../model/customer_model.dart';
import '../../model/service_model.dart';
import '../../services/customer_service.dart';
import '../../services/service_service.dart';
import '../../services/storage_service.dart';

class CustomerManagementScreen extends StatefulWidget {
  const CustomerManagementScreen({super.key});

  @override
  State<CustomerManagementScreen> createState() => _CustomerManagementScreenState();
}

class _CustomerManagementScreenState extends State<CustomerManagementScreen> {
  final _customerService = CustomerService();
  final _serviceService = ServiceService();
  final _storageService = StorageService();
  
  // Variabel Manajemen Data untuk Filter Lokal
  List<Customer> _allCustomers = [];
  List<Customer> _filteredCustomers = [];
  bool _isLoading = true;
  String _errorMessage = '';
  
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadCustomersData();
    
    // Dengarkan setiap ketikan di search bar
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    super.dispose();
  }

  // Ambil semua data dari server satu kali di awal
  Future<void> _loadCustomersData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });
    
    try {
      final token = await _storageService.getToken();
      if (token == null) {
        setState(() {
          _isLoading = false;
          _errorMessage = 'Sesi habis, silakan login kembali.';
        });
        return;
      }
      
      final result = await _customerService.getCustomers(token: token);
      
      if (result['success'] == true) {
        final customersList = List<Customer>.from(result['data']);
        setState(() {
          _allCustomers = customersList;
          _filteredCustomers = customersList; // Set awal data filter sama dengan data asli
          _isLoading = false;
        });
      } else {
        setState(() {
          _errorMessage = result['message'] ?? 'Gagal memuat data pelanggan';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Terjadi kesalahan sistem: $e';
        _isLoading = false;
      });
    }
  }

  // Fungsi Logika Penyaringan Pencarian
  void _onSearchChanged() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      if (query.isEmpty) {
        _filteredCustomers = _allCustomers;
      } else {
        _filteredCustomers = _allCustomers.where((customer) {
          final name = customer.name.toLowerCase();
          final phone = customer.phone.toLowerCase();
          final custNum = (customer.customerNumber ?? '').toLowerCase();
          
          // Cari berdasarkan Nama, Nomor HP, atau Nomor Pelanggan
          return name.contains(query) || phone.contains(query) || custNum.contains(query);
        }).toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.black87, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "Kelola Customer",
          style: TextStyle(color: Colors.black87, fontSize: 16, fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle, color: Color(0xFF2563EB), size: 28),
            onPressed: () => _showCustomerDialog(null),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          // Search Bar Widget
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade200),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.01),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  )
                ],
              ),
              child: TextField(
                controller: _searchController, // Hubungkan controller di sini
                decoration: InputDecoration(
                  hintText: 'Cari Customer...',
                  hintStyle: const TextStyle(color: Colors.grey, fontSize: 14),
                  prefixIcon: const Icon(Icons.search, color: Colors.grey, size: 20),
                  // Menambahkan tombol clear teks jika sedang mengetik
                  suffixIcon: _searchController.text.isNotEmpty 
                    ? IconButton(
                        icon: const Icon(Icons.clear, color: Colors.grey, size: 18),
                        onPressed: () => _searchController.clear(),
                      )
                    : const Icon(Icons.filter_list, color: Colors.grey, size: 20),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ),
          ),
          
          // Tampilan List Data menggunakan State Lokal
          Expanded(
            child: _buildBodyContent(),
          ),
        ],
      ),
    );
  }

  Widget _buildBodyContent() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator(color: Color(0xFF2563EB)));
    }

    if (_errorMessage.isNotEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 64, color: Colors.grey.shade400),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Text(
                _errorMessage, 
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey.shade600),
              ),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: _loadCustomersData,
              child: const Text('Coba Lagi'),
            )
          ],
        ),
      );
    }

    if (_filteredCustomers.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.people_outline, size: 64, color: Colors.grey.shade400),
            const SizedBox(height: 16),
            Text('Tidak ada pelanggan ditemukan', style: TextStyle(color: Colors.grey.shade600)),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadCustomersData,
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
        itemCount: _filteredCustomers.length,
        itemBuilder: (context, index) {
          final customer = _filteredCustomers[index];
          return _customerCard(customer);
        },
      ),
    );
  }

  Widget _customerCard(Customer customer) {
    final String avatarText = customer.name.length >= 2 
        ? customer.name.substring(0, 2).toUpperCase() 
        : (customer.name.isNotEmpty ? customer.name.toUpperCase() : 'CU');

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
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
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: const Color(0xFFEBF3FF),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: Text(
                avatarText,
                style: const TextStyle(
                  color: Color(0xFF2563EB),
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'CUST-${(customer.customerNumber ?? '').isNotEmpty ? customer.customerNumber : customer.id}',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF2563EB),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  customer.name,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  customer.phone,
                  style: const TextStyle(
                    color: Colors.grey,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Row(
            children: [
              InkWell(
                onTap: () => _showCustomerDialog(customer),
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
                onTap: () => _showDeleteConfirm(customer),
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
          ),
        ],
      ),
    );
  }

  void _showDeleteConfirm(Customer customer) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white, 
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Hapus Pelanggan?'),
        content: Text('Anda yakin ingin menghapus ${customer.name}? Aksi ini tidak dapat dibatalkan.'),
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
                final result = await _customerService.deleteCustomer(token: token, customerId: customer.id);
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(result['message'] ?? 'Berhasil'))
                  );
                  _loadCustomersData();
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

  void _showCustomerDialog(Customer? customer) {
    final isEdit = customer != null;
    final nameCtrl = TextEditingController(text: customer?.name);
    final phoneCtrl = TextEditingController(text: customer?.phone);
    final addressCtrl = TextEditingController(text: customer?.address);
    final customerNumCtrl = TextEditingController(text: customer?.customerNumber);
    final usernameCtrl = TextEditingController();
    final passwordCtrl = TextEditingController();
    
    String? selectedServiceId = customer?.serviceId?.toString();
    
    final Future<Map<String, dynamic>> servicesFuture = () async {
      final token = await _storageService.getToken();
      return _serviceService.getServices(token: token ?? '');
    }();
    
    showDialog(
      context: context,
      barrierDismissible: false, 
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: Colors.white, 
              surfaceTintColor: Colors.white, 
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              title: Text(
                isEdit ? 'Edit Customer' : 'Tambah Customer',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              content: SizedBox(
                width: 400, 
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const SizedBox(height: 8),
                      if (!isEdit) ...[
                        TextField(
                          controller: usernameCtrl,
                          decoration: const InputDecoration(labelText: 'Username', border: OutlineInputBorder(), filled: true, fillColor: Colors.white),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: passwordCtrl,
                          obscureText: true,
                          decoration: const InputDecoration(labelText: 'Password', border: OutlineInputBorder(), filled: true, fillColor: Colors.white),
                        ),
                        const SizedBox(height: 12),
                      ],
                      TextField(
                        controller: nameCtrl,
                        decoration: const InputDecoration(labelText: 'Nama Lengkap', border: OutlineInputBorder(), filled: true, fillColor: Colors.white),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: customerNumCtrl,
                        decoration: const InputDecoration(labelText: 'Nomor Pelanggan', border: OutlineInputBorder(), filled: true, fillColor: Colors.white),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: phoneCtrl,
                        keyboardType: TextInputType.phone,
                        decoration: const InputDecoration(labelText: 'No. HP', border: OutlineInputBorder(), filled: true, fillColor: Colors.white),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: addressCtrl,
                        decoration: const InputDecoration(labelText: 'Alamat', border: OutlineInputBorder(), filled: true, fillColor: Colors.white),
                      ),
                      const SizedBox(height: 12),
                      FutureBuilder<Map<String, dynamic>>(
                        future: servicesFuture,
                        builder: (context, snapshot) {
                          if (snapshot.connectionState == ConnectionState.waiting) {
                            return const Padding(
                              padding: EdgeInsets.symmetric(vertical: 8.0),
                              child: Center(child: CircularProgressIndicator(color: Color(0xFF2563EB))),
                            );
                          }
                          if (snapshot.hasError || snapshot.data?['success'] != true) {
                            return const Text('Gagal memuat layanan', style: TextStyle(color: Colors.red));
                          }
                          
                          final rawServices = snapshot.data!['data'] as List<dynamic>;
                          final services = rawServices.map((json) => ServiceModel.fromJson(json)).toList();
                          
                          if (selectedServiceId != null && !services.any((s) => s.id?.toString() == selectedServiceId)) {
                            selectedServiceId = null;
                          }
                          
                          return DropdownButtonFormField<String>(
                            dropdownColor: Colors.white,
                            decoration: const InputDecoration(
                              labelText: 'Layanan', 
                              border: OutlineInputBorder(),
                              filled: true,
                              fillColor: Colors.white,
                            ),
                            value: selectedServiceId,
                            hint: const Text('--- Pilih Layanan ---'),
                            items: services.map((s) => DropdownMenuItem<String>(
                              value: s.id?.toString(), 
                              child: Text(s.name)
                            )).toList(),
                            onChanged: (val) {
                              setDialogState(() {
                                selectedServiceId = val;
                              });
                            },
                          );
                        },
                      )
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Batal', style: TextStyle(color: Colors.grey)),
                ),
                ElevatedButton(
                  onPressed: () async {
                    // ==========================================
                    // 1. VALIDASI KELENGKAPAN INPUT DATA
                    // ==========================================
                    final isNameEmpty = nameCtrl.text.trim().isEmpty;
                    final isCustNumEmpty = customerNumCtrl.text.trim().isEmpty;
                    final isPhoneEmpty = phoneCtrl.text.trim().isEmpty;
                    final isAddressEmpty = addressCtrl.text.trim().isEmpty;
                    final isServiceNull = selectedServiceId == null;
                    
                    // Validasi tambahan khusus jika form bernilai 'Tambah Customer' baru
                    final isUsernameEmpty = !isEdit && usernameCtrl.text.trim().isEmpty;
                    final isPasswordEmpty = !isEdit && passwordCtrl.text.trim().isEmpty;

                    if (isNameEmpty || isCustNumEmpty || isPhoneEmpty || isAddressEmpty || isServiceNull || isUsernameEmpty || isPasswordEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Harap lengkapi semua data sebelum menyimpan!'),
                          backgroundColor: Color(0xFFEF4444),
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                      return; // Membatalkan eksekusi, mencegah berlanjut ke dialog konfirmasi/simpan
                    }
                    
                    // ==========================================
                    // 2. VALIDASI KONFIRMASI YAKIN (HANYA SAAT EDIT)
                    // ==========================================
                    if (isEdit) {
                      bool konfirmasiUbah = await showDialog(
                        context: context,
                        barrierDismissible: false,
                        builder: (BuildContext ctx) {
                          return AlertDialog(
                            backgroundColor: Colors.white,
                            surfaceTintColor: Colors.white,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                            title: const Row(
                              children: [
                                Icon(Icons.info_outline, color: Color(0xFF2563EB)),
                                SizedBox(width: 8),
                                Text('Konfirmasi Ubah', style: TextStyle(fontWeight: FontWeight.bold)),
                              ],
                            ),
                            content: const Text('Apakah Anda yakin ingin menyimpan perubahan data customer ini?'),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(ctx, false),
                                child: const Text('Batal', style: TextStyle(color: Colors.grey)),
                              ),
                              ElevatedButton(
                                onPressed: () => Navigator.pop(ctx, true),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF2563EB),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                ),
                                child: const Text('Yakin', style: TextStyle(color: Colors.white)),
                              ),
                            ],
                          );
                        },
                      ) ?? false;

                      if (!konfirmasiUbah) return; // Menghentikan kirim data jika klik "Batal"
                    }

                    // ==========================================
                    // 3. PROSES SIMPAN DATA KE API SERVER
                    // ==========================================
                    if (context.mounted) Navigator.pop(context); 

                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Sedang menyimpan data...'), duration: Duration(seconds: 1)),
                    );
                    
                    try {
                      final token = await _storageService.getToken();
                      if (token == null) throw Exception("Token login tidak ditemukan.");
                      
                      final intServiceId = int.tryParse(selectedServiceId!);
                      if (intServiceId == null) {
                        throw Exception("ID Layanan ('$selectedServiceId') gagal diubah ke Integer.");
                      }
                      
                      Map<String, dynamic> result;
                      if (isEdit) {
                        result = await _customerService.updateCustomer(
                          token: token,
                          customerId: customer!.id,
                          name: nameCtrl.text,
                          phone: phoneCtrl.text,
                          address: addressCtrl.text,
                          customerNumber: customerNumCtrl.text,
                          serviceId: intServiceId, 
                        );
                      } else {
                        result = await _customerService.createCustomer(
                          token: token,
                          username: usernameCtrl.text,
                          password: passwordCtrl.text,
                          customerNumber: customerNumCtrl.text,
                          name: nameCtrl.text,
                          phone: phoneCtrl.text,
                          address: addressCtrl.text,
                          serviceId: intServiceId, 
                        );
                      }
                      
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(result['message'] ?? 'Berhasil menyimpan data!'))
                        );
                        _loadCustomersData();
                      }

                    } catch (e) {
                      if (context.mounted) {
                        showDialog(
                          context: context,
                          builder: (ctx) => AlertDialog(
                            backgroundColor: Colors.white,
                            surfaceTintColor: Colors.white,
                            title: const Row(
                              children: [
                                Icon(Icons.warning_amber_rounded, color: Colors.red),
                                SizedBox(width: 8),
                                Text('Sistem Error'),
                              ],
                            ),
                            content: Text('Gagal memproses data ke server.\n\nDetail Error:\n$e'),
                            actions: [
                              TextButton(
                                  onPressed: () => Navigator.pop(ctx),
                                  child: const Text('Mengerti', style: TextStyle(color: Color(0xFF2563EB))),
                              )
                            ],
                          ),
                        );
                      }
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
      },
    );
  }
}