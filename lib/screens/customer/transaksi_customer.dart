import 'package:flutter/material.dart';
import 'bill_customer.dart';
import 'payment_history.dart';

class TransaksiCustomerScreen extends StatelessWidget {
  const TransaksiCustomerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: const Color(0xFFF0F4FF),
        appBar: AppBar(
          title: const Text("Transaksi", style: TextStyle(fontWeight: FontWeight.bold)),
          backgroundColor: const Color(0xFF1E3A8A),
          foregroundColor: Colors.white,
          elevation: 0,
          automaticallyImplyLeading: false, // Hide back button for navbar screens
          bottom: const TabBar(
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            indicatorColor: Colors.white,
            tabs: [
              Tab(text: "Pembayaran"),
              Tab(text: "Histori"),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            // Using a simple Scaffold wrapper to override internal AppBar if needed
            // But since both screens have Scaffolds with AppBars, we should ideally
            // hide their AppBars if they are used inside TabBarView. 
            // We will modify BillCustomerScreen & PaymentHistoryScreen to hide AppBar if possible, 
            // or just render them directly.
            _ScreenWithoutAppBar(child: BillCustomerScreen()),
            _ScreenWithoutAppBar(child: PaymentHistoryScreen()),
          ],
        ),
      ),
    );
  }
}

class _ScreenWithoutAppBar extends StatelessWidget {
  final Widget child;
  const _ScreenWithoutAppBar({required this.child});

  @override
  Widget build(BuildContext context) {
    // A quick hack to hide the nested AppBar from the wrapped screens
    return SizedBox.expand(
      child: MediaQuery.removePadding(
        context: context,
        removeTop: true,
        child: Theme(
          data: Theme.of(context).copyWith(
            appBarTheme: const AppBarTheme(
              toolbarHeight: 0,
              elevation: 0,
              backgroundColor: Colors.transparent,
            ),
          ),
          child: child,
        ),
      ),
    );
  }
}
