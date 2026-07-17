import 'package:flutter/material.dart';
import '../../model/bill_model.dart';
import '../../model/customer_model.dart';
import '../../services/bill_service.dart';
import '../../services/customer_service.dart';
import '../../services/storage_service.dart';

// Import seluruh halaman admin untuk navigasi
import '../admin/bill_management.dart';
import '../admin/customer_management.dart';
import '../admin/profile_admin.dart';
import '../admin/service_management.dart'; // PERBAIKAN: Pastikan file ini ada untuk menu Layanan

class DashboardAdminScreen extends StatefulWidget {
  const DashboardAdminScreen({super.key});

  @override
  State<DashboardAdminScreen> createState() => _DashboardAdminScreenState();
}

class _DashboardAdminScreenState extends State<DashboardAdminScreen> {
  int _selectedIndex = 0; // Mengontrol indeks halaman aktif

  // PERBAIKAN: List halaman diatur berurutan sesuai dengan 5 menu di Navbar
  final List<Widget> _pages = [
    const _DashboardContent(),         // Indeks 0: Isi Konten Dashboard utama
    const CustomerManagementScreen(), // Indeks 1: Halaman Kelola Customer
    const ServiceManagementScreen(),  // Indeks 2: Halaman Kelola Layanan
    const BillManagementScreen(),     // Indeks 3: Halaman Kelola Bill
    const ProfileAdminScreen(),       // Indeks 4: Halaman Profil Admin
  ];

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: Theme.of(context).copyWith(
        navigationBarTheme: const NavigationBarThemeData(
          indicatorColor: Colors.transparent, // Menghilangkan background kapsul di Material 3
        ),
      ),
      child: Scaffold(
        backgroundColor: const Color(0xFFF9FAFB),
        // PERBAIKAN: Body akan berubah secara dinamis tanpa menumpuk halaman baru (Navigator.push)
        body: IndexedStack(
          index: _selectedIndex,
          children: _pages,
        ),
        bottomNavigationBar: Container(
          decoration: BoxDecoration(
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, -2),
              ),
            ],
          ),
          child: BottomNavigationBar(
            currentIndex: _selectedIndex,
            onTap: (index) {
              setState(() {
                _selectedIndex = index; // Mengubah state indeks aktif saat diklik
              });
            },
            type: BottomNavigationBarType.fixed, // Memastikan 5 menu muat sejajar rata
            backgroundColor: Colors.white,
            selectedItemColor: const Color(0xFF2563EB), // Biru Figma saat aktif
            unselectedItemColor: Colors.grey.shade400, // Abu-abu saat tidak aktif
            selectedLabelStyle: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
            unselectedLabelStyle: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.normal,
            ),
            // PERBAIKAN: Menyediakan 5 item menu yang pas dengan list _pages
            items: const [
              BottomNavigationBarItem(
                icon: Icon(Icons.home_outlined),
                activeIcon: Icon(Icons.home),
                label: 'Dashboard',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.people_outline),
                activeIcon: Icon(Icons.people),
                label: 'Customer',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.bubble_chart_outlined),
                activeIcon: Icon(Icons.bubble_chart),
                label: 'Layanan',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.receipt_long_outlined),
                activeIcon: Icon(Icons.receipt_long),
                label: 'Bill',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.person_outline),
                activeIcon: Icon(Icons.person),
                label: 'Profil',
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Sub-Widget khusus untuk memisahkan Konten Utama Dashboard agar kode tetap bersih
class _DashboardContent extends StatefulWidget {
  const _DashboardContent();

  @override
  State<_DashboardContent> createState() => _DashboardContentState();
}

class _DashboardContentState extends State<_DashboardContent> {
  final billService = BillService();
  final customerService = CustomerService();
  final storageService = StorageService();

  String? username;
  int _totalCustomers = 0;
  int _unpaidBills = 0;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final user = await storageService.getUsername();
    final token = await storageService.getToken();
    if (mounted) setState(() => username = user);

    if (token != null) {
      final customersResult = await customerService.getCustomers(token: token);
      final billsResult = await billService.getBills(token: token);

      if (customersResult['success'] == true && mounted) {
        final customers = customersResult['data'] as List<Customer>;
        setState(() => _totalCustomers = customers.length);
      }

      if (billsResult['success'] == true && mounted) {
        final bills = billsResult['data'] as List<Bill>;
        final unpaid = bills.where((b) {
          final s = b.status.toString().toLowerCase();
          return s == 'false' || s == '0' || s == 'belum_lunas' || s == 'unpaid';
        }).length;
        setState(() => _unpaidBills = unpaid);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: RefreshIndicator(
        onRefresh: _loadData,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // HEADER
                Row(
                  children: [
                    const CircleAvatar(
                      radius: 22,
                      backgroundColor: Color(0xFFE8F0FF),
                      child: Icon(Icons.person, color: Color(0xFF2563EB)),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            "Welcome Back!",
                            style: TextStyle(fontSize: 12, color: Colors.grey),
                          ),
                          Text(
                            username ?? "Admin",
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.notifications_none),
                  ],
                ),
                const SizedBox(height: 20),

                // CARD CUSTOMER
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFF),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.blue.shade100,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.people, color: Color(0xFF2563EB)),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text("Jumlah Customer", style: TextStyle(color: Colors.grey, fontSize: 12)),
                            Text("$_totalCustomers", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                // CARD VERIFIKASI
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF8EE),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.orange.shade100,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.hourglass_bottom, color: Colors.orange),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text("Pembayaran Belum Diverifikasi", style: TextStyle(color: Colors.grey, fontSize: 12)),
                            Text("$_unpaidBills", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                // CARD LAYANAN
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF0FFF7),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.green.shade100,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.water_drop, color: Colors.green),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: const [
                            Text("Jumlah Layanan", style: TextStyle(color: Colors.grey, fontSize: 12)),
                            Text("15", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 25),
                const Text("Aktivitas Terbaru", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 15),

                // LIST AKTIVITAS
                FutureBuilder<Map<String, dynamic>>(
                  future: _fetchRecentBills(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (snapshot.data?['success'] != true) {
                      return const Text("Gagal memuat data");
                    }
                    final bills = snapshot.data!['data'] as List<Bill>;
                    return ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: bills.length > 5 ? 5 : bills.length,
                      itemBuilder: (context, index) => _activityTile(bills[index]),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _activityTile(Bill bill) {
    final String s = bill.status.toString().toLowerCase();
    final bool isPaid = s == 'true' || s == '1' || s == 'lunas' || s == 'paid';
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 6),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade100),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Tagihan ${bill.month}", style: const TextStyle(fontWeight: FontWeight.bold)),
                Text("Rp ${_formatAmount(bill.price)}", style: const TextStyle(color: Colors.grey, fontSize: 12)),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: isPaid ? const Color(0xFFDEF7EC) : const Color(0xFFFFF7ED),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              isPaid ? 'Sudah Dibayar' : 'Menunggu Verifikasi',
              style: TextStyle(fontSize: 10, color: isPaid ? Colors.green : Colors.orange),
            ),
          ),
        ],
      ),
    );
  }

  Future<Map<String, dynamic>> _fetchRecentBills() async {
    final token = await storageService.getToken();
    return billService.getBills(token: token ?? "");
  }

  String _formatAmount(double amount) {
    return amount.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.');
  }
}