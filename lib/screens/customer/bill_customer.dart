import 'package:flutter/material.dart';
import '../../model/bill_model.dart';
import '../../services/bill_service.dart';
import '../../services/storage_service.dart';
import 'detail_bill_customer.dart';

class BillCustomerScreen extends StatefulWidget {
  const BillCustomerScreen({super.key});

  @override
  State<BillCustomerScreen> createState() => _BillCustomerScreenState();
}

class _BillCustomerScreenState extends State<BillCustomerScreen> {
  final billService = BillService();
  final storageService = StorageService();

  late Future<Map<String, dynamic>> billsFuture;
  final List<String> months = [
    'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni', 
    'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'
  ];

  @override
  void initState() {
    super.initState();
    billsFuture = _fetchBills();
  }

  Future<Map<String, dynamic>> _fetchBills() async {
    String? token = await storageService.getToken();
    String? userId = await storageService.getUserId();

    if (token == null || userId == null) {
      return {"success": false, "message": "Token atau User ID tidak ditemukan"};
    }

    return await billService.getBillsByCustomer(token: token, customerId: userId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9FAFB),
      appBar: AppBar(
        title: const Text("Tagihan", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black87)),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 0,
        centerTitle: true,
      ),
      body: FutureBuilder<Map<String, dynamic>>(
        future: billsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: Color(0xFF2563EB)));
          }

          if (!snapshot.hasData || snapshot.data!['success'] != true) {
            return Center(
              child: Text(snapshot.data?['message'] ?? 'Gagal memuat tagihan', style: const TextStyle(color: Colors.grey)),
            );
          }

          List<Bill> bills = snapshot.data!['data'] ?? [];
          final unpaidBills = bills.where((b) {
            final s = b.status.toString().toLowerCase();
            return s == 'false' || s == '0' || s == 'belum_lunas' || s == 'unpaid';
          }).toList();

          if (unpaidBills.isEmpty) {
            return const Center(
              child: Text('Hore! Tidak Ada Tagihan', style: TextStyle(fontWeight: FontWeight.bold)),
            );
          }

          return RefreshIndicator(
            onRefresh: () async {
              setState(() => billsFuture = _fetchBills());
            },
            child: ListView.builder(
              padding: const EdgeInsets.all(24),
              itemCount: unpaidBills.length,
              itemBuilder: (context, index) {
                return _billCard(unpaidBills[index]);
              },
            ),
          );
        },
      ),
    );
  }

  Widget _billCard(Bill bill) {
    final monthName = bill.month > 0 && bill.month <= 12 ? months[bill.month - 1] : bill.month.toString();
    
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(Icons.calendar_today, color: Colors.orange, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    '$monthName ${bill.year}',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFFEE2E2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text(
                  'Belum Dibayar',
                  style: TextStyle(color: Color(0xFFEF4444), fontSize: 10, fontWeight: FontWeight.bold),
                ),
              )
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Pemakaian', style: TextStyle(color: Colors.grey, fontSize: 12)),
              Text('Tagihan', style: const TextStyle(color: Colors.grey, fontSize: 12)),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('${bill.usageValue} m³', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
              Text('Rp ${_formatAmount(bill.price)}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.black87)),
            ],
          ),
          const SizedBox(height: 16),
          const Text('Batas Pembayaran', style: TextStyle(color: Colors.grey, fontSize: 12)),
          const SizedBox(height: 4),
          Text('20 $monthName ${bill.year}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            height: 44,
            child: ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => DetailBillCustomerScreen(bill: bill)),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2563EB),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                elevation: 0,
              ),
              child: const Text('Lihat Detail', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          )
        ],
      ),
    );
  }

  String _formatAmount(double amount) {
    return amount.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.');
  }
}