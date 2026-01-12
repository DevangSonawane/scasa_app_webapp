import 'package:equatable/equatable.dart';

enum VisitorStatus { checkedIn, checkedOut, pending }

class VisitorModel extends Equatable {
  final String id;
  final String name;
  final String phoneNumber;
  final String visitingFlat;
  final String purpose;
  final DateTime entryTime;
  final DateTime? exitTime;
  final VisitorStatus status;
  final String approvedBy;
  final String? parkingSlot;
  final String? photoUrl;

  const VisitorModel({
    required this.id,
    required this.name,
    required this.phoneNumber,
    required this.visitingFlat,
    required this.purpose,
    required this.entryTime,
    this.exitTime,
    required this.status,
    required this.approvedBy,
    this.parkingSlot,
    this.photoUrl,
  });

  @override
  List<Object?> get props => [
        id,
        name,
        phoneNumber,
        visitingFlat,
        purpose,
        entryTime,
        exitTime,
        status,
        approvedBy,
        parkingSlot,
        photoUrl,
      ];

  factory VisitorModel.fromJson(Map<String, dynamic> json) {
    return VisitorModel(
      id: json['id'] as String,
      name: json['name'] as String,
      phoneNumber: json['phone_number'] as String,
      visitingFlat: json['visiting_flat'] as String,
      purpose: json['purpose'] as String,
      entryTime: DateTime.parse(json['entry_time'] as String),
      exitTime: json['exit_time'] != null
          ? DateTime.parse(json['exit_time'] as String)
          : null,
      status: VisitorStatus.values.firstWhere(
        (e) => e.toString().split('.').last == json['status'],
        orElse: () => VisitorStatus.pending,
      ),
      approvedBy: json['approved_by'] as String,
      parkingSlot: json['parking_slot'] as String?,
      photoUrl: json['photo_url'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'phone_number': phoneNumber,
      'visiting_flat': visitingFlat,
      'purpose': purpose,
      'entry_time': entryTime.toIso8601String(),
      'exit_time': exitTime?.toIso8601String(),
      'status': status.toString().split('.').last,
      'approved_by': approvedBy,
      'parking_slot': parkingSlot,
      'photo_url': photoUrl,
    };
  }

  VisitorModel copyWith({
    String? id,
    String? name,
    String? phoneNumber,
    String? visitingFlat,
    String? purpose,
    DateTime? entryTime,
    DateTime? exitTime,
    VisitorStatus? status,
    String? approvedBy,
    String? parkingSlot,
    String? photoUrl,
  }) {
    return VisitorModel(
      id: id ?? this.id,
      name: name ?? this.name,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      visitingFlat: visitingFlat ?? this.visitingFlat,
      purpose: purpose ?? this.purpose,
      entryTime: entryTime ?? this.entryTime,
      exitTime: exitTime ?? this.exitTime,
      status: status ?? this.status,
      approvedBy: approvedBy ?? this.approvedBy,
      parkingSlot: parkingSlot ?? this.parkingSlot,
      photoUrl: photoUrl ?? this.photoUrl,
    );
  }
}
