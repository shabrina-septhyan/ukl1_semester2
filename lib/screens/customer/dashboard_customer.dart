import 'package:flutter/material.dart';
import '../../services/bill_service.dart';
import '../../services/storage_service.dart';
import '../../model/bill_model.dart';
import '../customer/bill_customer.dart';
import '../customer/upload_payment.dart';
import '../customer/profile_customer.dart';
import '../customer/transaksi_customer.dart';
import '../../widgets/bottom_navbar.dart';


class DashboardCustomerScreen extends StatefulWidget {
  const DashboardCustomerScreen({super.key});

  @override
  State<DashboardCustomerScreen> createState() => _DashboardCustomerScreenState();
}

class _DashboardCustomerScreenState extends State<DashboardCustomerScreen> {
  final billService = BillService();
  final storageService = StorageService();

  int _selectedIndex = 0;
  String? username;
  String? userId;
  double _currentBillAmount = 0;
  bool _hasUnpaidBill = false;
  Bill? _currentBill;
  List<Bill> _allBills = [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final user = await storageService.getUsername();
    final uid = await storageService.getUserId();
    final token = await storageService.getToken();

    setState(() {
      username = user;
      userId = uid;
    });

    if (token != null && uid != null) {
      final billsResult = await billService.getBillsByCustomer(token: token, customerId: uid);
      if (billsResult['success'] == true) {
        final bills = billsResult['data'] as List<Bill>;
        final unpaidBills = bills.where((b) {
          final s = b.status.toString().toLowerCase();
          return s == 'false' || s == '0' || s == 'belum_lunas' || s == 'unpaid';
        }).toList();

        if (unpaidBills.isNotEmpty) {
          unpaidBills.sort((a, b) => b.month.compareTo(a.month)); // Latest unpaid
          setState(() {
            _allBills = bills;
            _currentBillAmount = unpaidBills.fold(0, (sum, item) => sum + item.price);
            _hasUnpaidBill = true;
            _currentBill = unpaidBills.first;
          });
        } else {
          setState(() {
            _allBills = bills;
            _currentBillAmount = 0;
            _hasUnpaidBill = false;
            _currentBill = null;
          });
        }
      }
    }
  }

  void _onNavTap(int index) {
    setState(() => _selectedIndex = index);
    switch (index) {
      case 0: break;
      case 1: Navigator.push(context, MaterialPageRoute(builder: (_) => const TransaksiCustomerScreen())); break;
      case 2: Navigator.push(context, MaterialPageRoute(builder: (_) => const ProfileCustomerScreen())); break;
    }
    if (index != 0) setState(() => _selectedIndex = 0);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9FAFB),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _loadData,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header with light blue background
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.only(left: 24, right: 24, top: 24, bottom: 48),
                  decoration: const BoxDecoration(
                    color: Color(0xFFEBF3FF), // Light blue background
                    borderRadius: BorderRadius.only(
                      bottomLeft: Radius.circular(32),
                      bottomRight: Radius.circular(32),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              CircleAvatar(
                                radius: 24,
                                backgroundColor: const Color(0xFF2563EB).withOpacity(0.2),
                                child: const Icon(Icons.person, color: Color(0xFF2563EB)),
                              ),
                            ],
                          ),
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(Icons.notifications_none, color: Colors.black54),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      const Text(
                        'Welcome Back!',
                        style: TextStyle(
                          color: Colors.black54,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        username ?? 'William Arthur',
                        style: const TextStyle(
                          color: Colors.black87,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),

                // White overlapping Stats Container
                Transform.translate(
                  offset: const Offset(0, -30),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.all(8),
                                        decoration: BoxDecoration(
                                          color: _hasUnpaidBill ? const Color(0xFFFEE2E2) : const Color(0xFFDEF7EC),
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                        child: Icon(
                                          _hasUnpaidBill ? Icons.close : Icons.check,
                                          color: _hasUnpaidBill ? const Color(0xFFEF4444) : const Color(0xFF10B981),
                                          size: 16,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      const Text(
                                        'Bulan Ini',
                                        style: TextStyle(
                                          color: Colors.grey,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    'Total Tagihan Air',
                                    style: TextStyle(
                                      color: Colors.black87.withOpacity(0.6),
                                      fontSize: 13,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Rp ${_formatAmount(_currentBillAmount)}',
                                    style: const TextStyle(
                                      color: Colors.black87,
                                      fontSize: 24,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: 24),
                          const Text(
                            'Grafik Penggunaan Air',
                            style: TextStyle(
                              color: Colors.black87,
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          // Real Chart Representation using CustomPaint
                          Container(
                            height: 120,
                            width: double.infinity,
                            padding: const EdgeInsets.only(top: 20, bottom: 10),
                            child: _allBills.isEmpty
                                ? const Center(child: Text('Belum ada data', style: TextStyle(color: Colors.grey)))
                                : CustomPaint(
                                    painter: _ChartPainter(_allBills),
                                  ),
                          ),
                          const SizedBox(height: 16),
                          if (_hasUnpaidBill)
                            SizedBox(
                              width: double.infinity,
                              height: 48,
                              child: ElevatedButton(
                                onPressed: () {
                                  Navigator.push(context, MaterialPageRoute(builder: (_) => UploadPaymentScreen(bill: _currentBill!)));
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF2563EB),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  elevation: 0,
                                ),
                                child: const Text(
                                  'Bayar Sekarang',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),

                // Tagihan Terbaru
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Tagihan Terbaru',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.black87,
                            ),
                          ),
                          GestureDetector(
                            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const TransaksiCustomerScreen())),
                            child: const Text(
                              'Lihat Semua',
                              style: TextStyle(
                                color: Color(0xFF2563EB),
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          )
                        ],
                      ),
                      const SizedBox(height: 16),
                      FutureBuilder<Map<String, dynamic>>(
                        future: _fetchRecentBills(),
                        builder: (context, snapshot) {
                          if (snapshot.connectionState == ConnectionState.waiting) {
                            return const Center(
                              child: Padding(
                                padding: EdgeInsets.all(20),
                                child: CircularProgressIndicator(color: Color(0xFF2563EB)),
                              ),
                            );
                          }
                          if (snapshot.data?['success'] != true) {
                            return const Center(child: Text('Gagal memuat', style: TextStyle(color: Colors.grey)));
                          }
                          
                          final bills = snapshot.data!['data'] as List<Bill>;
                          if (bills.isEmpty) {
                            return const Center(
                              child: Padding(
                                padding: EdgeInsets.all(20),
                                child: Text('Belum ada tagihan', style: TextStyle(color: Colors.grey)),
                              ),
                            );
                          }
                          
                          return ListView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: bills.length > 3 ? 3 : bills.length,
                            itemBuilder: (ctx, i) => _billTile(bills[i]),
                          );
                        }
                      ),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.1),
              blurRadius: 20,
              offset: const Offset(0, -4),
            )
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _selectedIndex,
          onTap: _onNavTap,
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.white,
          selectedItemColor: const Color(0xFF2563EB),
          unselectedItemColor: Colors.grey,
          showSelectedLabels: false,
          showUnselectedLabels: false,
          elevation: 0,
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.home_filled), label: 'Beranda'),
            BottomNavigationBarItem(icon: Icon(Icons.receipt_long), label: 'Transaksi'),
            BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profil'),
          ],
        ),
      ),
    );
  }

  Widget _billTile(Bill bill) {
    final String s = bill.status.toString().toLowerCase();
    final bool isPaid = s == 'true' || s == '1' || s == 'lunas' || s == 'paid';
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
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
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFF3F4F6),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.water_drop, color: Colors.grey, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Tagihan ${bill.month}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Rp ${_formatAmount(bill.price)}',
                  style: const TextStyle(color: Colors.grey, fontSize: 13),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: isPaid ? const Color(0xFFDEF7EC) : const Color(0xFFFEE2E2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              isPaid ? 'Lunas' : 'Belum',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: isPaid ? const Color(0xFF10B981) : const Color(0xFFEF4444),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<Map<String, dynamic>> _fetchRecentBills() async {
    final token = await storageService.getToken();
    final uid = await storageService.getUserId();
    if (token == null || uid == null) return {'success': false};
    return billService.getBillsByCustomer(token: token, customerId: uid);
  }

  String _formatAmount(double amount) {
    final str = amount.toStringAsFixed(0);
    final buffer = StringBuffer();
    int count = 0;
    for (int i = str.length - 1; i >= 0; i--) {
      if (count > 0 && count % 3 == 0) buffer.write('.');
      buffer.write(str[i]);
      count++;
    }
    return buffer.toString().split('').reversed.join();
  }
}

class _ChartPainter extends CustomPainter {
  final List<Bill> bills;
  _ChartPainter(this.bills);

  @override
  void paint(Canvas canvas, Size size) {
    if (bills.isEmpty) return;
    
    // Sort bills by year then month to get chronological order
    final sortedBills = List<Bill>.from(bills)
      ..sort((a, b) {
        int yearCompare = a.year.compareTo(b.year);
        if (yearCompare != 0) return yearCompare;
        return a.month.compareTo(b.month);
      });
      
    // Take up to last 6 months
    final recentBills = sortedBills.length > 6 ? sortedBills.sublist(sortedBills.length - 6) : sortedBills;
    
    final maxUsage = recentBills.map((e) => e.usageValue).reduce((a, b) => a > b ? a : b).toDouble();
    final effectiveMax = maxUsage < 10 ? 10.0 : maxUsage * 1.2;
    
    final paintLine = Paint()
      ..color = const Color(0xFF2563EB)
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;
      
    final paintDot = Paint()
      ..color = const Color(0xFF2563EB)
      ..style = PaintingStyle.fill;
      
    final path = Path();
    final fillPath = Path();
    
    final stepX = size.width / (recentBills.length > 1 ? recentBills.length - 1 : 1);
    
    List<Offset> points = [];
    
    for (int i = 0; i < recentBills.length; i++) {
      final bill = recentBills[i];
      final x = recentBills.length == 1 ? size.width / 2 : i * stepX;
      final y = size.height - (bill.usageValue / effectiveMax) * size.height;
      
      points.add(Offset(x, y));
      
      if (i == 0) {
        path.moveTo(x, y);
        fillPath.moveTo(x, size.height);
        fillPath.lineTo(x, y);
      } else {
        path.lineTo(x, y);
        fillPath.lineTo(x, y);
      }
      
      // Draw text label for month
      final textSpan = TextSpan(
        text: _getMonthAbbr(bill.month),
        style: const TextStyle(color: Colors.grey, fontSize: 10),
      );
      final textPainter = TextPainter(
        text: textSpan,
        textDirection: TextDirection.ltr,
      );
      textPainter.layout();
      textPainter.paint(canvas, Offset(x - (textPainter.width / 2), size.height + 5));
      
      // Draw text label for value
      final valueSpan = TextSpan(
        text: '${bill.usageValue}',
        style: const TextStyle(color: Color(0xFF2563EB), fontSize: 10, fontWeight: FontWeight.bold),
      );
      final valuePainter = TextPainter(
        text: valueSpan,
        textDirection: TextDirection.ltr,
      );
      valuePainter.layout();
      valuePainter.paint(canvas, Offset(x - (valuePainter.width / 2), y - 18));
    }
    
    if (points.length > 1) {
      fillPath.lineTo(points.last.dx, size.height);
      fillPath.close();
      
      final gradient = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          const Color(0xFF2563EB).withOpacity(0.3),
          const Color(0xFF2563EB).withOpacity(0.0),
        ],
      );
      
      final paintFill = Paint()
        ..shader = gradient.createShader(Rect.fromLTWH(0, 0, size.width, size.height))
        ..style = PaintingStyle.fill;
        
      canvas.drawPath(fillPath, paintFill);
      canvas.drawPath(path, paintLine);
    }
    
    for (var point in points) {
      canvas.drawCircle(point, 4, paintDot);
      canvas.drawCircle(point, 2, Paint()..color = Colors.white);
    }
  }

  String _getMonthAbbr(int month) {
    const abbrs = ['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'];
    if (month >= 1 && month <= 12) return abbrs[month - 1];
    return month.toString();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
