enum PaymentStatus {
  paid,
  unpaid,
  overdue,
  partial,
}

class MaintenancePaymentModel {
  final String id;
  final String flatNumber;
  final String residentName;
  final int month;
  final int year;
  final double amount;
  final PaymentStatus status;
  final DateTime dueDate;
  final DateTime? paidDate;
  final String? paymentMethod;
  final String? receiptNumber;
  final double? lateFee;
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String? residentId;

  MaintenancePaymentModel({
    required this.id,
    required this.flatNumber,
    required this.residentName,
    required this.month,
    required this.year,
    required this.amount,
    required this.status,
    required this.dueDate,
    this.paidDate,
    this.paymentMethod,
    this.receiptNumber,
    this.lateFee,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
    this.residentId,
  });

  factory MaintenancePaymentModel.fromJson(Map<String, dynamic> json) {
    return MaintenancePaymentModel(
      id: json['id'] ?? json['payment_id'] ?? '',
      flatNumber: json['flat_number'] ?? json['flatNumber'] ?? '',
      residentName: json['resident_name'] ?? json['residentName'] ?? '',
      month: json['month'] ?? 1,
      year: json['year'] ?? DateTime.now().year,
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      status: _parseStatus(json['status'] ?? 'unpaid'),
      dueDate: json['due_date'] != null
          ? DateTime.parse(json['due_date'])
          : json['dueDate'] != null
              ? DateTime.parse(json['dueDate'])
              : DateTime.now(),
      paidDate: json['paid_date'] != null
          ? DateTime.parse(json['paid_date'])
          : json['paidDate'] != null
              ? DateTime.parse(json['paidDate'])
              : null,
      paymentMethod: json['payment_method'] ?? json['paymentMethod'],
      receiptNumber: json['receipt_number'] ?? json['receiptNumber'],
      lateFee: (json['late_fee'] as num?)?.toDouble() ?? json['lateFee'] as double?,
      notes: json['notes'],
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : json['createdAt'] != null
              ? DateTime.parse(json['createdAt'])
              : DateTime.now(),
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'])
          : json['updatedAt'] != null
              ? DateTime.parse(json['updatedAt'])
              : DateTime.now(),
      residentId: json['resident_id'] ?? json['residentId'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'flat_number': flatNumber,
      'resident_name': residentName,
      'month': month,
      'year': year,
      'amount': amount,
      'status': status.name,
      'due_date': dueDate.toIso8601String(),
      'paid_date': paidDate?.toIso8601String(),
      'payment_method': paymentMethod,
      'receipt_number': receiptNumber,
      'late_fee': lateFee,
      'notes': notes,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'resident_id': residentId,
    };
  }

  static PaymentStatus _parseStatus(String status) {
    switch (status.toLowerCase()) {
      case 'paid':
        return PaymentStatus.paid;
      case 'overdue':
        return PaymentStatus.overdue;
      case 'partial':
        return PaymentStatus.partial;
      case 'unpaid':
      default:
        return PaymentStatus.unpaid;
    }
  }
}

