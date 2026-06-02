import 'package:flutter/material.dart';

class BillCard extends StatelessWidget {
  final String month;
  final String amount;
  final String status;

  const BillCard({
    super.key,
    required this.month,
    required this.amount,
    required this.status,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),

      child: ListTile(
        leading: const CircleAvatar(
          child: Icon(Icons.receipt_long),
        ),

        title: Text(month),

        subtitle: Text(amount),

        trailing: Chip(
          label: Text(status),
        ),
      ),
    );
  }
}