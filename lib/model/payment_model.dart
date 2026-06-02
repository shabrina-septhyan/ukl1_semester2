class Payment {
  final String id;
  final String billId;
  final String proofImage;
  final String status;
  final String? paymentMethod;
  final String? paymentDate;
  final String? approvedAt;
  final String? approvedBy;

  Payment({
    required this.id,
    required this.billId,
    required this.proofImage,
    required this.status,
    this.paymentMethod,
    this.paymentDate,
    this.approvedAt,
    this.approvedBy,
  });

  factory Payment.fromJson(Map<String, dynamic> json) {
    return Payment(
      id: json['id'].toString(),
      billId: json['bill_id'].toString(),
      proofImage: json['proof_image'] ?? '',
      status: json['status'] ?? '',
      paymentMethod: json['payment_method'],
      paymentDate: json['payment_date'],
      approvedAt: json['approved_at'],
      approvedBy: json['approved_by'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'bill_id': billId,
      'proof_image': proofImage,
      'status': status,
      'payment_method': paymentMethod,
      'payment_date': paymentDate,
      'approved_at': approvedAt,
      'approved_by': approvedBy,
    };
  }
}