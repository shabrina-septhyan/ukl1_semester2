import 'package:flutter/material.dart';

class PaymentHistoryScreen extends StatelessWidget {
  const PaymentHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F4FF),
      appBar: AppBar(
        title: const Text("Riwayat Transaksi", style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF1E3A8A),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _buildMonthHeader("Januari 2026"),
          const SizedBox(height: 12),
          _historyCard(
            title: 'Pembayaran Tagihan PDAM',
            date: '15 Jan 2026, 14:30',
            amount: '150.000',
            status: 'Lunas',
            isSuccess: true,
          ),
          
          const SizedBox(height: 24),
          _buildMonthHeader("Desember 2025"),
          const SizedBox(height: 12),
          _historyCard(
            title: 'Pembayaran Tagihan PDAM',
            date: '12 Des 2025, 09:15',
            amount: '142.500',
            status: 'Lunas',
            isSuccess: true,
          ),
          const SizedBox(height: 12),
          _historyCard(
            title: 'Pembayaran Tagihan PDAM',
            date: '10 Des 2025, 10:00',
            amount: '142.500',
            status: 'Gagal',
            isSuccess: false,
          ),
        ],
      ),
    );
  }

  Widget _buildMonthHeader(String text) {
    return Text(
      text,
      style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF374151), fontSize: 16),
    );
  }

  Widget _historyCard({
    required String title,
    required String date,
    required String amount,
    required String status,
    required bool isSuccess,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          )
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: isSuccess ? const Color(0xFFDEF7EC) : const Color(0xFFFEE2E2),
              shape: BoxShape.circle,
            ),
            child: Icon(
              isSuccess ? Icons.check_circle : Icons.cancel,
              color: isSuccess ? const Color(0xFF10B981) : const Color(0xFFEF4444),
              size: 24,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF1E293B))),
                const SizedBox(height: 4),
                Text(date, style: const TextStyle(color: Colors.grey, fontSize: 12)),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text('Rp $amount', style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF1E3A8A), fontSize: 14)),
              const SizedBox(height: 4),
              Text(status, style: TextStyle(color: isSuccess ? const Color(0xFF10B981) : const Color(0xFFEF4444), fontSize: 12, fontWeight: FontWeight.w600)),
            ],
          ),
        ],
      ),
    );
  }
}