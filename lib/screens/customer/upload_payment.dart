import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import '../../model/bill_model.dart';
import '../../services/storage_service.dart';
import 'pembayaran_berhasil.dart';

class UploadPaymentScreen extends StatefulWidget {
  final Bill bill; // Menerima data bill objek dari halaman sebelumnya

  const UploadPaymentScreen({super.key, required this.bill});

  @override
  State<UploadPaymentScreen> createState() => _UploadPaymentScreenState();
}

class _UploadPaymentScreenState extends State<UploadPaymentScreen> {
  final StorageService _storageService = StorageService();
  final ImagePicker _picker = ImagePicker();
  final TextEditingController _noteController = TextEditingController();
  
  File? _selectedImage;
  bool _isLoading = false;

  final List<String> _months = [
    'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni', 
    'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'
  ];

  // Fungsi untuk mengambil gambar dari Galeri HP
  Future<void> _pickImage() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 70, // Kompres kualitas gambar agar hemat bandwidth
      );
      if (image != null) {
        setState(() {
          _selectedImage = File(image.path);
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Gagal mengambil gambar: $e")),
      );
    }
  }

  // Fungsi mengunggah ke backend sesuai skema Form-Data Postman: POST {{BASE-URL}}/payments
  Future<void> _submitPayment() async {
    if (_selectedImage == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Silahkan pilih/unggah foto bukti transfer terlebih dahulu!"),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      String? token = await _storageService.getToken();
      if (token == null) throw Exception("Sesi token kedaluwarsa, silahkan login kembali.");

      // Sesuai variabel di Collation Postman Anda: {{BASE-URL}}/payments
      // Silakan ganti URL string di bawah ini sesuai config IP local backend / API global Anda
      var uri = Uri.parse("http://10.0.2.2:8000/payments"); // 10.0.2.2 merupakan IP local host untuk Emulator Android
      
      var request = http.MultipartRequest('POST', uri);

      // 1. Menambahkan Authorization headers bearer token & app-key
      request.headers['Authorization'] = 'Bearer $token';
      request.headers['app-key'] = '{{APP-KEY}}'; // Sesuaikan jika API-Key wajib di backend Anda
      request.headers['Accept'] = 'application/json';

      // 2. Menambahkan field text sesuai relasi database backend
      request.fields['bill_id'] = widget.bill.id.toString();
      request.fields['notes'] = _noteController.text;

      // 3. Menambahkan file fisik gambar/resi transfer
      var stream = http.ByteStream(_selectedImage!.openRead());
      var length = await _selectedImage!.length();
      var multipartFile = http.MultipartFile(
        'file', // Mencocokkan Key penampung berkas file pada parameter form-data backend
        stream,
        length,
        filename: _selectedImage!.path.split('/').last,
      );
      request.files.add(multipartFile);

      // Mengirimkan request multipart ke server
      var response = await request.send();

      if (response.statusCode == 200 || response.statusCode == 201) {
        // Jika sukses menyimpan ke backend, arahkan ke halaman PembayaranBerhasilScreen
        if (mounted) {
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (_) => const PembayaranBerhasilScreen()),
            (route) => false,
          );
        }
      } else {
        throw Exception("Server merespon dengan kode status: ${response.statusCode}");
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Gagal upload bukti: ${e.toString()}"),
          backgroundColor: Colors.redAccent,
        ),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  String _formatAmount(double amount) {
    return amount.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.');
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final monthName = widget.bill.month > 0 && widget.bill.month <= 12 
        ? _months[widget.bill.month - 1] 
        : widget.bill.month.toString();

    return Scaffold(
      backgroundColor: const Color(0xFFF0F4FF),
      appBar: AppBar(
        title: const Text("Upload Bukti", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        backgroundColor: const Color(0xFF1E3A8A),
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Konfirmasi Pembayaran",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1E293B),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              "Silahkan unggah bukti transfer pembayaran tagihan PDAM Anda.",
              style: TextStyle(color: Colors.grey, fontSize: 14, height: 1.5),
            ),
            const SizedBox(height: 24),

            // Upload Box (Interaktif & responsif terhadap file gambar)
            GestureDetector(
              onTap: _isLoading ? null : _pickImage,
              child: Container(
                width: double.infinity,
                height: 200,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: _selectedImage != null ? const Color(0xFF10B981) : const Color(0xFF2563EB).withOpacity(0.3), 
                    width: 2, 
                    style: BorderStyle.solid
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    )
                  ],
                ),
                child: _selectedImage != null
                    ? Stack(
                        alignment: Alignment.center,
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(18),
                            child: Image.file(_selectedImage!, width: double.infinity, height: double.infinity, fit: BoxFit.cover),
                          ),
                          Container(
                            color: Colors.black.withOpacity(0.3),
                            child: const Center(
                              child: Text(
                                "Ubah Gambar",
                                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, shadows: [Shadow(blurRadius: 4, color: Colors.black)]),
                              ),
                            ),
                          )
                        ],
                      )
                    : Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: const Color(0xFF2563EB).withOpacity(0.1),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.cloud_upload_outlined, size: 40, color: Color(0xFF2563EB)),
                          ),
                          const SizedBox(height: 16),
                          const Text("Ketuk untuk memilih foto", style: TextStyle(fontWeight: FontWeight.w500, color: Color(0xFF374151))),
                          const SizedBox(height: 4),
                          const Text("JPG, PNG (Maks. 5MB)", style: TextStyle(fontSize: 12, color: Colors.grey)),
                        ],
                      ),
              ),
            ),

            const SizedBox(height: 24),
            const Text("Detail Pembayaran", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF1E293B))),
            const SizedBox(height: 12),
            
            // Details Card (Membaca data riil object model bill)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Column(
                children: [
                  _detailRow('Tagihan Bulan', '$monthName ${widget.bill.year}', isSelectable: false),
                  const Divider(height: 24),
                  _detailRow('Total Bayar', 'Rp ${_formatAmount(widget.bill.price)}', isBold: true, color: const Color(0xFF1E3A8A)),
                ],
              ),
            ),
            
            const SizedBox(height: 24),
            const Text("Catatan Tambahan (Opsional)", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Color(0xFF1E293B))),
            const SizedBox(height: 10),
            TextField(
              controller: _noteController,
              enabled: !_isLoading,
              maxLines: 2,
              decoration: InputDecoration(
                hintText: "Contoh: Atas nama pengirim Mandiri Ahmad",
                hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 13),
                fillColor: Colors.white,
                filled: true,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Colors.grey),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Colors.white),
                ),
              ),
            ),

            const SizedBox(height: 36),

            // Submit Button dengan loading state terintegrasi
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _submitPayment,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2563EB),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  elevation: 2,
                ),
                child: _isLoading
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
                      )
                    : const Text(
                        "Kirim Bukti Pembayaran",
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _detailRow(String label, String value, {bool isSelectable = false, bool isBold = false, Color? color}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 14)),
        Row(
          children: [
            Text(
              value,
              style: TextStyle(
                fontWeight: isBold ? FontWeight.bold : FontWeight.w500,
                fontSize: isBold ? 16 : 14,
                color: color ?? const Color(0xFF1E293B),
              ),
            ),
            if (isSelectable) const Icon(Icons.chevron_right, color: Colors.grey, size: 20),
          ],
        ),
      ],
    );
  }
}