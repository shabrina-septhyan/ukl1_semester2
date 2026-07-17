import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../../model/bill_model.dart';
import '../../services/storage_service.dart';

class VerifikasiPembayaranScreen extends StatefulWidget {
  final Bill bill;
  final String pendingPaymentId;
  final String customerName;

  const VerifikasiPembayaranScreen({
    super.key,
    required this.bill,
    required this.pendingPaymentId,
    required this.customerName,
  });

  @override
  State<VerifikasiPembayaranScreen> createState() => _VerifikasiPembayaranScreenState();
}

class _VerifikasiPembayaranScreenState extends State<VerifikasiPembayaranScreen> {
  final StorageService _storageService = StorageService();
  bool _isLoading = false;
  String? cachedToken;

  @override
  void initState() {
    super.initState();
    _storageService.getToken().then((value) {
      if (mounted) {
        setState(() {
          cachedToken = value;
        });
      }
    });
  }

  // Fungsi mendapatkan URL Gambar bukti transfer (tetap dipertahankan dengan null-safety)
  String _getPaymentProofUrl() {
    String fileData = '';
    
    if (widget.bill.payments != null) {
      if (widget.bill.payments is Map && widget.bill.payments['file'] != null) {
        fileData = widget.bill.payments['file'].toString();
      } else if (widget.bill.payments is List && (widget.bill.payments as List).isNotEmpty) {
        final lastPayment = (widget.bill.payments as List).last;
        if (lastPayment != null && lastPayment['file'] != null) {
          fileData = lastPayment['file'].toString();
        }
      }
    }
    
    if (fileData.isEmpty) {
      return "https://via.placeholder.com/350x500.png?text=Bukti+Transfer+Kosong";
    }

    if (fileData.contains('http://') || fileData.contains('https://')) {
      fileData = fileData.replaceAll('localhost', '10.0.2.2');
      fileData = fileData.replaceAll('127.0.0.1', '10.0.2.2');
      return fileData;
    }
    
    return "https://learn.smktelkom-mlg.sch.id/payment-proof/$fileData"; 
  }

  // 🔴 FOKUS PERBAIKAN: Menyesuaikan request PUT ke endpoint /pdam/:id secara presisi
  Future<void> _updateStatusPembayaran(bool approve) async {
    setState(() => _isLoading = true);
    try {
      final token = cachedToken ?? await _storageService.getToken();
      if (token == null) throw Exception("Sesi masuk habis, silahkan login kembali.");

      // Mengambil ID Bill (1204) langsung dari data item list yang aktif
      final billId = widget.bill.id.toString(); 
      final url = Uri.parse('https://learn.smktelkom-mlg.sch.id/pdam/$billId');
      
      late http.Response response;

      if (approve) {
        // Menggunakan PUT sesuai dengan arsitektur default controller AdonisJS
        response = await http.put(
          url,
          headers: {
            'Authorization': 'Bearer $token',
            'Content-Type': 'application/json',
            'Accept': 'application/json',
          },
          // Mengirim body payload data perubahan sesuai dengan parameter field JSON Anda
          body: jsonEncode({
            'paid': true,
            'verified_payment': true,
          }),
        );
      } else {
        // Aksi DELETE jika admin menolak verifikasi tagihan
        response = await http.delete(
          url,
          headers: {
            'Authorization': 'Bearer $token',
            'Accept': 'application/json',
          },
        );
      }

      if (response.statusCode == 200 || response.statusCode == 201) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(approve ? "Pembayaran Berhasil Disetujui!" : "Pembayaran Telah Ditolak"),
              backgroundColor: approve ? Colors.green : Colors.redAccent,
            ),
          );
          Navigator.pop(context, true); // Kembali ke halaman list bill dan memicu refresh data
        }
      } else {
        // Membongkar pesan kegagalan struktural langsung dari response body backend
        try {
          final responseData = jsonDecode(response.body);
          throw Exception(responseData['message'] ?? 'Gagal memperbarui status. Code: ${response.statusCode}');
        } catch (_) {
          throw Exception('Gagal memproses aksi ke server. Code: ${response.statusCode}');
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Error: ${e.toString()}"), 
            backgroundColor: Colors.redAccent,
            duration: const Duration(seconds: 5),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // Dialog konfirmasi pop-up sebelum mengeksekusi fungsi API
  void _showConfirmationDialog({required bool isApprove}) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Text(
            isApprove ? 'Konfirmasi Pembayaran' : 'Tolak Pembayaran',
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
          ),
          content: Text(
            isApprove 
                ? 'Apakah anda yakin ingin menyetujui pembayaran ini?' 
                : 'Apakah anda yakin ingin menolak pembayaran ini?',
            style: const TextStyle(color: Colors.black87, fontSize: 14),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal', style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold)),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context); 
                _updateStatusPembayaran(isApprove); 
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: isApprove ? const Color(0xFF2563EB) : const Color(0xFFEF4444),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                elevation: 0,
              ),
              child: Text(
                isApprove ? 'Setuju' : 'Tolak',
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final billIdStr = widget.bill.id.toString();
    final String displayInvoice = '#INV-$billIdStr';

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
          "Verifikasi Pembayaran",
          style: TextStyle(color: Colors.black87, fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Info Tagihan Box
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF9FAFB),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey.shade200),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(displayInvoice, style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF2563EB))),
                          const Text("Menunggu Verifikasi", style: TextStyle(color: Colors.orange, fontWeight: FontWeight.bold, fontSize: 12)),
                        ],
                      ),
                      const Divider(height: 24),
                      Row(
                        children: [
                          const Icon(Icons.person_outline, color: Colors.grey),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(widget.customerName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                                const SizedBox(height: 2),
                                Text("Bulan: ${widget.bill.month} / ${widget.bill.year}", style: const TextStyle(color: Colors.grey, fontSize: 13)),
                              ],
                            ),
                          )
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text("Total Tagihan:", style: TextStyle(color: Colors.grey, fontSize: 13)),
                          Text(
                            'Rp ${widget.bill.price.toStringAsFixed(0)}',
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.black87),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                
                const Text(
                  "Bukti Transfer Customer",
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.black87),
                ),
                const SizedBox(height: 12),

                // Frame Gambar Bukti Transfer
                Container(
                  width: double.infinity,
                  height: 320,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF3F4F6),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Image.network(
                      _getPaymentProofUrl(), 
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return const Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.image_not_supported_outlined, size: 48, color: Colors.grey),
                              SizedBox(height: 8),
                              Text("Gagal memuat gambar bukti", style: TextStyle(color: Colors.grey, fontSize: 12)),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 100), 
              ],
            ),
          ),

          // Tombol Sticky (Tolak & Setuju)
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, -4)),
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _isLoading ? null : () => _showConfirmationDialog(isApprove: false),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Color(0xFFEF4444)),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Text("Tolak", style: TextStyle(color: Color(0xFFEF4444), fontWeight: FontWeight.bold)),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : () => _showConfirmationDialog(isApprove: true),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF2563EB),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        elevation: 0,
                      ),
                      child: const Text("Setuju", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
            ),
          ),
          
          if (_isLoading)
            Container(
              color: Colors.black.withOpacity(0.2),
              child: const Center(
                child: CircularProgressIndicator(color: Color(0xFF2563EB)),
              ),
            ),
        ],
      ),
    );
  }
}