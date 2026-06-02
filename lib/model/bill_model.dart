class Bill {
  final String id;
  final String customerId;
  final String month;
  final double amount;
  final String status;
  final String? dueDate;
  final String? createdAt;

  Bill({
    required this.id,
    required this.customerId,
    required this.month,
    required this.amount,
    required this.status,
    this.dueDate,
    this.createdAt,
  });

  factory Bill.fromJson(Map<String, dynamic> json) {
    return Bill(
      id: json['id'].toString(),
      customerId: json['customer_id']?.toString() ?? '',
      month: json['month'] ?? '',
      amount: double.tryParse(json['amount'].toString()) ?? 0,
      status: json['status'] ?? '',
      dueDate: json['due_date'],
      createdAt: json['created_at'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'customer_id': customerId,
      'month': month,
      'amount': amount,
      'status': status,
      'due_date': dueDate,
      'created_at': createdAt,
    };
  }
}