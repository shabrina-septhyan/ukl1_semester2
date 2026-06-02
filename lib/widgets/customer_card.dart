import 'package:flutter/material.dart';

class CustomerCard extends StatelessWidget {
  final String name;
  final String id;
  final String address;

  const CustomerCard({
    super.key,
    required this.name,
    required this.id,
    required this.address,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: const CircleAvatar(
          child: Icon(Icons.person),
        ),
        title: Text(name),
        subtitle: Text(
          "ID: $id\n$address",
        ),
      ),
    );
  }
}