import 'package:equatable/equatable.dart';

enum GuardShift { morning, evening, night }
enum GuardStatus { active, offDuty, onLeave }

class SecurityGuardModel extends Equatable {
  final String id;
  final String name;
  final String phoneNumber;
  final GuardShift shift;
  final GuardStatus status;
  final String? photoUrl;
  final DateTime joinedDate;

  const SecurityGuardModel({
    required this.id,
    required this.name,
    required this.phoneNumber,
    required this.shift,
    required this.status,
    required this.joinedDate,
    this.photoUrl,
  });

  @override
  List<Object?> get props => [
        id,
        name,
        phoneNumber,
        shift,
        status,
        joinedDate,
        photoUrl,
      ];

  factory SecurityGuardModel.fromJson(Map<String, dynamic> json) {
    return SecurityGuardModel(
      id: json['id'] as String,
      name: json['name'] as String,
      phoneNumber: json['phone_number'] as String,
      shift: GuardShift.values.firstWhere(
        (e) => e.toString().split('.').last == json['shift'],
        orElse: () => GuardShift.morning,
      ),
      status: GuardStatus.values.firstWhere(
        (e) => e.toString().split('.').last == json['status'],
        orElse: () => GuardStatus.active,
      ),
      joinedDate: DateTime.parse(json['joined_date'] as String),
      photoUrl: json['photo_url'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'phone_number': phoneNumber,
      'shift': shift.toString().split('.').last,
      'status': status.toString().split('.').last,
      'joined_date': joinedDate.toIso8601String(),
      'photo_url': photoUrl,
    };
  }
}
