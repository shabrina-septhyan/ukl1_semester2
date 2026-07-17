import 'package:flutter/material.dart';
import 'package:ukl1_smster2/model/customer_model.dart';
import '../../model/bill_model.dart';
import 'upload_payment.dart';

class DetailBillCustomerScreen extends StatefulWidget {
  final Bill bill;
  const DetailBillCustomerScreen({super.key, required this.bill});

  @override
  State<DetailBillCustomerScreen> createState() => _DetailBillCustomerScreenState();
}

class _DetailBillCustomerScreenState extends State<DetailBillCustomerScreen> {
  final List<String> months = [
    'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni', 
    'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'
  ];
  
  String selectedMethod = 'Transfer Bank';
  bool isPaidSuccessScreen = false; // State untuk mengontrol tampilan halaman 3

  String _formatAmount(double amount) {
    return amount.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.');
  }

  @override
  Widget build(BuildContext context) {
    final monthName = widget.bill.month > 0 && widget.bill.month <= 12 ? months[widget.bill.month - 1] : widget.bill.month.toString();
    final customer = widget.bill.customer;

    // JIKA USER KLIK BAYAR SEKARANG, TAMPILKAN SEBAGAI HALAMAN 3 (PEMBAYARAN BERHASIL)
    if (isPaidSuccessScreen) {
      return Scaffold(
        backgroundColor: Colors.white,
        body: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 40.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Spacer(),
              const Icon(Icons.check_circle, size: 100, color: Color(0xFF10B981)),
              const SizedBox(height: 24),
              const Text("Pembayaran Berhasil!", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.black87)),
              const SizedBox(height: 8),
              const Text(
                "Pembayaran bill anda telah kami terima.\nMenunggu verifikasi dari admin.",
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey, height: 1.4),
              ),
              const SizedBox(height: 32),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: const Color(0xFFF9FAFB),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: Column(
                  children: [
                    _successRow("ID Tagihan", "#${widget.bill.id}"),
                    const SizedBox(height: 12),
                    _successRow("Metode Pembayaran", selectedMethod),
                    const SizedBox(height: 12),
                    _successRow("Total Nominal", "Rp ${_formatAmount(widget.bill.price)}"),
                    const SizedBox(height: 12),
                    _successRow("Status Verifikasi", "Pending", valueColor: Colors.orange),
                  ],
                ),
              ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2563EB),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    elevation: 0,
                  ),
                  onPressed: () {
                    // Berpindah ke Halaman 4 (Upload Bukti) dengan membawa data bill asli
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => UploadPaymentScreen(bill: widget.bill)),
                    );
                  },
                  child: const Text("Upload Bukti Pembayaran", style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                ),
              )
            ],
          ),
        ),
      );
    }

    // HALAMAN 2: TAMPILAN DETAIL AWAL
    return Scaffold(
      backgroundColor: const Color(0xFFF9FAFB),
      appBar: AppBar(
        title: const Text("Detail Bill", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black87, fontSize: 16)),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 0,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Card
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.grey.shade200),
                boxShadow: [
                  BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4))
                ]
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.calendar_today, color: Colors.orange, size: 20),
                          const SizedBox(width: 8),
                          Text(
                            '$monthName ${widget.bill.year}',
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                          ),
                        ],
                      ),
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: Color(0xFFFEE2E2),
                          borderRadius: BorderRadius.all(Radius.circular(12)),
                        ),
                        child: Text(
                          'Belum Dibayar',
                          style: TextStyle(color: Color(0xFFEF4444), fontSize: 11, fontWeight: FontWeight.bold),
                        ),
                      )
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Divider(height: 1),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Total Tagihan', style: TextStyle(color: Colors.grey, fontSize: 13)),
                      Text('Rp ${_formatAmount(widget.bill.price)}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF2563EB))),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Batas Pembayaran', style: TextStyle(color: Colors.grey, fontSize: 13)),
                      Text('20 $monthName ${widget.bill.year}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                    ],
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 24),
            const Text('Informasi Tagihan', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.black87)),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Column(
                children: [
                  _infoRow('ID Pelanggan', customer?.customerNumber ?? '-'),
                  const SizedBox(height: 12),
                  _infoRow('Nama', customer?.name ?? '-'),
                  const SizedBox(height: 12),
                  _infoRow('Nomor Meter', widget.bill.measurementNumber),
                  const SizedBox(height: 12),
                  _infoRow('Penggunaan', '${widget.bill.usageValue} m³'),
                ],
              ),
            ),

            const SizedBox(height: 24),
            const Text('Pilih Metode Pembayaran', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.black87)),
            const SizedBox(height: 12),
            _paymentMethod('Transfer Bank', Icons.account_balance),
            const SizedBox(height: 8),
            _paymentMethod('Virtual Account', Icons.credit_card),
            const SizedBox(height: 8),
            _paymentMethod('E-Wallet', Icons.account_balance_wallet),
            
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: () {
                  setState(() {
                    isPaidSuccessScreen = true; // Alihkan ke layar keberhasilan internal
                  });
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2563EB),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  elevation: 0,
                ),
                child: const Text('Bayar Sekarang', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(flex: 2, child: Text(label, style: const TextStyle(color: Colors.grey, fontSize: 13))),
        Expanded(flex: 3, child: Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13), textAlign: TextAlign.right)),
      ],
    );
  }

  Widget _successRow(String label, String value, {Color? valueColor}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 13)),
        Text(value, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: valueColor ?? Colors.black87)),
      ],
    );
  }

  Widget _paymentMethod(String name, IconData icon) {
    final isSelected = selectedMethod == name;
    return GestureDetector(
      onTap: () => setState(() => selectedMethod = name),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: isSelected ? const Color(0xFF2563EB) : Colors.grey.shade200, width: isSelected ? 1.5 : 1),
        ),
        child: Row(
          children: [
            Icon(icon, color: isSelected ? const Color(0xFF2563EB) : Colors.grey, size: 24),
            const SizedBox(width: 12),
            Expanded(
              child: Text(name, style: TextStyle(fontWeight: isSelected ? FontWeight.bold : FontWeight.normal, color: Colors.black87)),
            ),
            Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: isSelected ? const Color(0xFF2563EB) : Colors.grey, width: 2),
              ),
              child: isSelected ? Center(child: Container(width: 10, height: 10, decoration: const BoxDecoration(shape: BoxShape.circle, color: Color(0xFF2563EB)))) : null,
            )
          ],
        ),
      ),
    );
  }
}

extension on Customer? {
  void operator [](String other) {}
}