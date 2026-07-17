import 'package:flutter/material.dart';

import '../../model/bill_model.dart';
import '../../model/customer_model.dart';
import '../../services/bill_service.dart';
import '../../services/customer_service.dart';
import '../../services/storage_service.dart';
import 'verifikasi_pembayaran.dart';

class BillManagementScreen extends StatefulWidget {
  const BillManagementScreen({super.key});

  @override
  State<BillManagementScreen> createState() => _BillManagementScreenState();
}

class _BillManagementScreenState extends State<BillManagementScreen> {
  final billService = BillService();
  final customerService = CustomerService();
  final storageService = StorageService();

  late Future<Map<String, dynamic>> billsFuture;
  Map<String, Customer> customerCache = {};
  String? cachedToken;

  String _searchQuery = '';
  String _selectedFilter = 'Semua';

  @override
  void initState() {
    super.initState();
    billsFuture = _fetchBills();
  }

  Future<Map<String, dynamic>> _fetchBills() async {
    String? token = cachedToken ?? await storageService.getToken();
    if (token == null || token.isEmpty) {
      return {"success": false, "message": "Token tidak ditemukan"};
    }
    cachedToken = token;
    return await billService.getBills(token: token);
  }

  Future<String?> _getCustomerName(dynamic customerId) async {
    String? token = cachedToken ?? await storageService.getToken();
    if (token == null) return null;

    final String idStr = customerId.toString();
    if (customerCache.containsKey(idStr)) {
      return customerCache[idStr]?.name;
    }

    final result = await customerService.getCustomerById(
      token: token,
      customerId: idStr,
    );

    if (result['success'] == true && result['data'] != null) {
      final customerData = result['data'] is Customer 
          ? result['data'] as Customer 
          : Customer.fromJson(result['data']);
      
      customerCache[idStr] = customerData;
      return customerData.name;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.black87, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "Kelola Tagihan",
          style: TextStyle(
            color: Colors.black87,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_outline, color: Color(0xFF2563EB)),
            onPressed: () => _showBillDialog(null),
          ),
        ],
      ),
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
            child: Container(
              decoration: BoxDecoration(
                color: const Color(0xFFF9FAFB),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: TextField(
                onChanged: (val) {
                  setState(() {
                    _searchQuery = val.trim();
                  });
                },
                decoration: const InputDecoration(
                  hintText: 'Cari Customer atau ID Tagihan...',
                  hintStyle: TextStyle(color: Colors.grey, fontSize: 14),
                  prefixIcon: Icon(Icons.search, color: Colors.grey, size: 20),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ),
          ),
          
          // Filter Tabs
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
            child: Row(
              children: [
                _filterChip('Semua'),
                const SizedBox(width: 8),
                _filterChip('Belum Lunas'),
                const SizedBox(width: 8),
                _filterChip('Menunggu Verifikasi'),
                const SizedBox(width: 8),
                _filterChip('Lunas'),
              ],
            ),
          ),
          
          const SizedBox(height: 8),

          Expanded(
            child: FutureBuilder<Map<String, dynamic>>(
              future: billsFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator(color: Color(0xFF2563EB)));
                }

                if (!snapshot.hasData || snapshot.data!['success'] != true) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.error_outline, size: 64, color: Colors.grey.shade400),
                        const SizedBox(height: 16),
                        Text(
                          snapshot.data?['message'] ?? 'Gagal memuat data tagihan',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.grey.shade600),
                        ),
                      ],
                    ),
                  );
                }

                final rawBills = snapshot.data!['data'] as List? ?? [];
                List<Bill> bills = rawBills.map((e) => e is Bill ? e : Bill.fromJson(e)).toList();
                
                // Filter berdasarkan Pencarian
                if (_searchQuery.isNotEmpty) {
                  final query = _searchQuery.toLowerCase();
                  bills = bills.where((b) {
                    final idMatch = b.id.toString().toLowerCase().contains(query);
                    final monthMatch = b.month.toString().contains(query);
                    final customerIdMatch = b.customerId.toString().contains(query);
                    
                    final embeddedName = b.customer?.name?.toLowerCase() ?? '';
                    final nameMatch = embeddedName.contains(query);

                    final cachedName = customerCache[b.customerId.toString()]?.name?.toLowerCase() ?? '';
                    final cachedNameMatch = cachedName.contains(query);

                    return idMatch || monthMatch || customerIdMatch || nameMatch || cachedNameMatch;
                  }).toList();
                }
                
                // Filter berdasarkan Status Tab Pilihan
                if (_selectedFilter == 'Belum Lunas') {
                  bills = bills.where((b) {
                    final s = b.status.toString().toLowerCase();
                    final isPaid = s == 'true' || s == '1' || s == 'lunas' || s == 'paid';
                    
                    bool hasPendingPayment = b.verifiedPayment == false;
                    if (b.payments != null) {
                      if (b.payments is Map && (b.payments['verified'] == false || b.payments['verified'] == 0 || b.payments['verified'] == 'false')) {
                        hasPendingPayment = true;
                      } else if (b.payments is List && (b.payments as List).isNotEmpty) {
                        final lastPayment = (b.payments as List).last;
                        if (lastPayment['verified'] == false || lastPayment['verified'] == 0 || lastPayment['verified'] == 'false') {
                          hasPendingPayment = true;
                        }
                      }
                    }
                    return !isPaid && !hasPendingPayment;
                  }).toList();
                } else if (_selectedFilter == 'Lunas') {
                  bills = bills.where((b) {
                    final s = b.status.toString().toLowerCase();
                    return s == 'true' || s == '1' || s == 'lunas' || s == 'paid';
                  }).toList();
                } else if (_selectedFilter == 'Menunggu Verifikasi') {
                  bills = bills.where((b) {
                    bool hasPendingPayment = b.verifiedPayment == false;
                    if (b.payments != null) {
                      if (b.payments is Map) {
                        final v = b.payments['verified'];
                        hasPendingPayment = v == false || v == 0 || v == 'false';
                      } else if (b.payments is List && (b.payments as List).isNotEmpty) {
                        final lastPayment = (b.payments as List).last;
                        final v = lastPayment['verified'];
                        hasPendingPayment = v == false || v == 0 || v == 'false';
                      }
                    }
                    final s = b.status.toString().toLowerCase();
                    final isPaid = s == 'true' || s == '1' || s == 'lunas' || s == 'paid';
                    return hasPendingPayment && !isPaid;
                  }).toList();
                }

                if (bills.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.receipt_long, size: 64, color: Colors.grey.shade400),
                        const SizedBox(height: 16),
                        Text('Belum ada data tagihan', style: TextStyle(color: Colors.grey.shade600)),
                      ],
                    ),
                  );
                }

                return RefreshIndicator(
                  onRefresh: () async {
                    setState(() {
                      billsFuture = _fetchBills();
                    });
                  },
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                    itemCount: bills.length,
                    itemBuilder: (context, index) {
                      final bill = bills[index];
                      final embeddedName = bill.customer?.name;
                      
                      return FutureBuilder<String?>(
                        future: embeddedName != null ? Future.value(embeddedName) : _getCustomerName(bill.customerId),
                        builder: (context, customerSnapshot) {
                          final customerName = customerSnapshot.data ?? (embeddedName ?? 'Customer ID ${bill.customerId}');
                          return _billCard(bill, customerName);
                        },
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _filterChip(String label) {
    final isSelected = _selectedFilter == label;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedFilter = label;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF2563EB) : const Color(0xFFF9FAFB),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: isSelected ? const Color(0xFF2563EB) : Colors.grey.shade200),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.grey.shade600,
            fontSize: 13,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }

  Widget _billCard(Bill bill, String customerName) {
    final String s = bill.status.toString().toLowerCase();
    final isPaid = s == 'true' || s == '1' || s == 'lunas' || s == 'paid';
    final String billIdStr = bill.id.toString();
    
    bool hasPendingPayment = false;
    String? pendingPaymentId;
    
    // Mengecek struktur relasi payment baik Object Map maupun List Array
    if (bill.payments != null) {
      if (bill.payments is Map) {
        if (bill.payments['verified'] == false || bill.payments['verified'] == 0 || bill.payments['verified'] == 'false') {
          hasPendingPayment = true;
          pendingPaymentId = bill.payments['id']?.toString();
        }
      } else if (bill.payments is List && (bill.payments as List).isNotEmpty) {
        final lastPayment = (bill.payments as List).last;
        if (lastPayment['verified'] == false || lastPayment['verified'] == 0 || lastPayment['verified'] == 'false') {
          hasPendingPayment = true;
          pendingPaymentId = lastPayment['id']?.toString();
        }
      }
    }

    if (bill.verifiedPayment == false && pendingPaymentId == null) {
      hasPendingPayment = true;
      pendingPaymentId = billIdStr; // Fallback jika ID payment tidak terstruktur
    }
    
    return GestureDetector(
      onTap: () async {
        // Jika status Menunggu Verifikasi, langsung buka halaman detail bukti transfer
        if (hasPendingPayment && !isPaid) {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => VerifikasiPembayaranScreen(
                bill: bill,
                pendingPaymentId: pendingPaymentId ?? billIdStr,
                customerName: customerName,
              ),
            ),
          );
          // Jika admin menyetujui/menolak, segarkan halaman
          if (result == true) {
            setState(() => billsFuture = _fetchBills());
          }
        } else {
          _showBillDialog(bill);
        }
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: isPaid ? Colors.grey.shade200 : (hasPendingPayment ? Colors.orange.shade300 : Colors.grey.shade200)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.02),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          children: [
            // Header Card
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '#INV-${billIdStr.length > 5 ? billIdStr.substring(billIdStr.length - 5) : billIdStr.toUpperCase()}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                    color: Color(0xFF2563EB),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: isPaid ? const Color(0xFFDEF7EC) : (hasPendingPayment ? Colors.orange.shade100 : const Color(0xFFFEE2E2)),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    isPaid ? 'Lunas' : (hasPendingPayment ? 'Menunggu Verifikasi' : 'Belum Lunas'),
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: isPaid ? const Color(0xFF10B981) : (hasPendingPayment ? Colors.orange.shade800 : const Color(0xFFEF4444)),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            // Body Card
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF3F4F6),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.person_outline, color: Colors.grey, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        customerName,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Bulan: ${bill.month} / ${bill.year} | Pemakaian: ${bill.usageValue} m3',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Divider(height: 1, color: Color(0xFFF3F4F6)),
            const SizedBox(height: 12),
            
            // Footer Card
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Total Tagihan',
                      style: TextStyle(fontSize: 10, color: Colors.grey),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Rp ${bill.price.toStringAsFixed(0)}',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                        color: Colors.black87,
                      ),
                    ),
                  ],
                ),
                Row(
                  children: [
                    InkWell(
                      onTap: () => _showBillDialog(bill),
                      borderRadius: BorderRadius.circular(8),
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: const Color(0xFF2563EB).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(Icons.edit_outlined, size: 16, color: Color(0xFF2563EB)),
                      ),
                    ),
                    const SizedBox(width: 8),
                    InkWell(
                      onTap: () => _showDeleteConfirmation(context, billIdStr),
                      borderRadius: BorderRadius.circular(8),
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEF4444).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(Icons.delete_outline, size: 16, color: Color(0xFFEF4444)),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showDeleteConfirmation(BuildContext context, String billId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Hapus Tagihan', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        content: const Text('Apakah Anda yakin ingin menghapus tagihan ini?', style: TextStyle(color: Colors.black87)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              String? token = cachedToken ?? await storageService.getToken();
              if (token != null) {
                final result = await billService.deleteBill(
                  token: token,
                  billId: billId,
                );
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(result['message'] ?? (result['success'] ? 'Tagihan berhasil dihapus' : 'Gagal menghapus tagihan'))),
                  );
                  if (result['success'] == true) {
                    setState(() {
                      billsFuture = _fetchBills();
                    });
                  }
                }
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFEF4444),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              elevation: 0,
            ),
            child: const Text('Hapus', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
  
  void _showBillDialog(Bill? bill) {
    final isEdit = bill != null;
    
    String? selectedCustomerId = isEdit ? bill.customerId.toString() : null;
    int selectedMonth = isEdit ? bill.month : DateTime.now().month;
    final yearCtrl = TextEditingController(text: isEdit ? bill.year.toString() : DateTime.now().year.toString());
    final measureCtrl = TextEditingController(text: isEdit ? bill.measurementNumber : '');
    final usageCtrl = TextEditingController(text: isEdit ? bill.usageValue.toString() : '');

    final Future<Map<String, dynamic>> customersFuture = () async {
      final token = await storageService.getToken();
      return customerService.getCustomers(token: token ?? '');
    }();

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              title: Text(isEdit ? 'Edit Tagihan' : 'Tambah Tagihan'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (!isEdit)
                      FutureBuilder<Map<String, dynamic>>(
                        future: customersFuture,
                        builder: (context, snapshot) {
                          if (snapshot.connectionState == ConnectionState.waiting) {
                            return const Center(child: CircularProgressIndicator());
                          }
                          if (snapshot.hasError || snapshot.data?['success'] != true) {
                            return const Text('Gagal memuat pelanggan');
                          }
                          
                          final rawCustomers = snapshot.data!['data'] as List? ?? [];
                          final List<Customer> customers = rawCustomers.map((e) => e is Customer ? e : Customer.fromJson(e)).toList();

                          return DropdownButtonFormField<String>(
                            decoration: const InputDecoration(labelText: 'Pilih Pelanggan', border: OutlineInputBorder()),
                            value: selectedCustomerId,
                            items: customers.map((c) => DropdownMenuItem(value: c.id.toString(), child: Text('${c.name} (CUST-${c.id})'))).toList(),
                            onChanged: (val) {
                              setDialogState(() {
                                selectedCustomerId = val;
                              });
                            },
                          );
                        },
                      ),
                    if (!isEdit) const SizedBox(height: 12),
                    DropdownButtonFormField<int>(
                      decoration: const InputDecoration(labelText: 'Bulan', border: OutlineInputBorder()),
                      value: selectedMonth,
                      items: List.generate(12, (i) => i + 1)
                          .map((m) => DropdownMenuItem(value: m, child: Text('Bulan $m')))
                          .toList(),
                      onChanged: (val) {
                        setDialogState(() {
                          if (val != null) selectedMonth = val;
                        });
                      },
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: yearCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Tahun', border: OutlineInputBorder()),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: measureCtrl,
                      decoration: const InputDecoration(labelText: 'Nomor Meter / Pengukuran', border: OutlineInputBorder()),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: usageCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Pemakaian (m3)', border: OutlineInputBorder()),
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
                    if (!isEdit && selectedCustomerId == null) {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Pilih pelanggan terlebih dahulu')));
                      return;
                    }
                    if (yearCtrl.text.isEmpty || measureCtrl.text.isEmpty || usageCtrl.text.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Semua field wajib diisi')));
                      return;
                    }
                    
                    final year = int.tryParse(yearCtrl.text) ?? DateTime.now().year;
                    final usage = int.tryParse(usageCtrl.text) ?? 0;
                    final measure = measureCtrl.text.trim();
                    
                    Navigator.pop(context);
                    final token = await storageService.getToken();
                    if (token == null) return;
                    
                    Map<String, dynamic> result;
                    if (isEdit) {
                       result = await billService.updateBill(
                          token: token,
                          billId: bill.id.toString(), 
                          month: selectedMonth,
                          year: year,
                          measurementNumber: measure,
                          usageValue: usage,
                       );
                    } else {
                       result = await billService.createBill(
                          token: token,
                          customerId: selectedCustomerId!,
                          month: selectedMonth,
                          year: year,
                          measurementNumber: measure,
                          usageValue: usage,
                       );
                    }
                    
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(result['message'] ?? 'Berhasil disimpan'))
                      );
                      setState(() {
                        billsFuture = _fetchBills();
                      });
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