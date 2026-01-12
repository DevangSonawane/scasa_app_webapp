import 'package:equatable/equatable.dart';

enum ParkingType { car, bike }
enum ParkingStatus { available, occupied, reserved }

class ParkingSlotModel extends Equatable {
  final String id;
  final String slotNumber;
  final String floor;
  final ParkingType type;
  final ParkingStatus status;
  final String? residentId;
  final String? residentName;
  final String? vehicleNumber;

  const ParkingSlotModel({
    required this.id,
    required this.slotNumber,
    required this.floor,
    required this.type,
    required this.status,
    this.residentId,
    this.residentName,
    this.vehicleNumber,
  });

  @override
  List<Object?> get props => [
        id,
        slotNumber,
        floor,
        type,
        status,
        residentId,
        residentName,
        vehicleNumber,
      ];

  factory ParkingSlotModel.fromJson(Map<String, dynamic> json) {
    return ParkingSlotModel(
      id: json['id'] as String,
      slotNumber: json['slot_number'] as String,
      floor: json['floor'] as String,
      type: ParkingType.values.firstWhere(
        (e) => e.toString().split('.').last == json['type'],
        orElse: () => ParkingType.car,
      ),
      status: ParkingStatus.values.firstWhere(
        (e) => e.toString().split('.').last == json['status'],
        orElse: () => ParkingStatus.available,
      ),
      residentId: json['resident_id'] as String?,
      residentName: json['resident_name'] as String?,
      vehicleNumber: json['vehicle_number'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'slot_number': slotNumber,
      'floor': floor,
      'type': type.toString().split('.').last,
      'status': status.toString().split('.').last,
      'resident_id': residentId,
      'resident_name': residentName,
      'vehicle_number': vehicleNumber,
    };
  }

  ParkingSlotModel copyWith({
    String? id,
    String? slotNumber,
    String? floor,
    ParkingType? type,
    ParkingStatus? status,
    String? residentId,
    String? residentName,
    String? vehicleNumber,
  }) {
    return ParkingSlotModel(
      id: id ?? this.id,
      slotNumber: slotNumber ?? this.slotNumber,
      floor: floor ?? this.floor,
      type: type ?? this.type,
      status: status ?? this.status,
      residentId: residentId ?? this.residentId,
      residentName: residentName ?? this.residentName,
      vehicleNumber: vehicleNumber ?? this.vehicleNumber,
    );
  }
}
