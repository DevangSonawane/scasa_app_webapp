import 'package:equatable/equatable.dart';

enum BookingStatus { pending, confirmed, cancelled, completed }

class BookingModel extends Equatable {
  final String id;
  final String amenityId;
  final String residentId;
  final String residentName;
  final DateTime startTime;
  final DateTime endTime;
  final BookingStatus status;
  final double totalAmount;
  final String? purpose;

  const BookingModel({
    required this.id,
    required this.amenityId,
    required this.residentId,
    required this.residentName,
    required this.startTime,
    required this.endTime,
    required this.status,
    required this.totalAmount,
    this.purpose,
  });

  @override
  List<Object?> get props => [
        id,
        amenityId,
        residentId,
        residentName,
        startTime,
        endTime,
        status,
        totalAmount,
        purpose,
      ];

  factory BookingModel.fromJson(Map<String, dynamic> json) {
    return BookingModel(
      id: json['id'] as String,
      amenityId: json['amenity_id'] as String,
      residentId: json['resident_id'] as String,
      residentName: json['resident_name'] as String,
      startTime: DateTime.parse(json['start_time'] as String),
      endTime: DateTime.parse(json['end_time'] as String),
      status: BookingStatus.values.firstWhere(
        (e) => e.toString().split('.').last == json['status'],
        orElse: () => BookingStatus.pending,
      ),
      totalAmount: (json['total_amount'] as num).toDouble(),
      purpose: json['purpose'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'amenity_id': amenityId,
      'resident_id': residentId,
      'resident_name': residentName,
      'start_time': startTime.toIso8601String(),
      'end_time': endTime.toIso8601String(),
      'status': status.toString().split('.').last,
      'total_amount': totalAmount,
      'purpose': purpose,
    };
  }
}
