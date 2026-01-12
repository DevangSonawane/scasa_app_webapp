import 'package:equatable/equatable.dart';

enum AlertType { fire, medical, security, other }
enum AlertStatus { active, resolved, falseAlarm }

class EmergencyAlertModel extends Equatable {
  final String id;
  final AlertType type;
  final String message;
  final String senderId;
  final String senderName;
  final String location; // e.g., "Block A - 101"
  final DateTime timestamp;
  final AlertStatus status;
  final String? resolvedBy;
  final DateTime? resolvedAt;

  const EmergencyAlertModel({
    required this.id,
    required this.type,
    required this.message,
    required this.senderId,
    required this.senderName,
    required this.location,
    required this.timestamp,
    required this.status,
    this.resolvedBy,
    this.resolvedAt,
  });

  @override
  List<Object?> get props => [
        id,
        type,
        message,
        senderId,
        senderName,
        location,
        timestamp,
        status,
        resolvedBy,
        resolvedAt,
      ];

  factory EmergencyAlertModel.fromJson(Map<String, dynamic> json) {
    return EmergencyAlertModel(
      id: json['id'] as String,
      type: AlertType.values.firstWhere(
        (e) => e.toString().split('.').last == json['type'],
        orElse: () => AlertType.other,
      ),
      message: json['message'] as String,
      senderId: json['sender_id'] as String,
      senderName: json['sender_name'] as String,
      location: json['location'] as String,
      timestamp: DateTime.parse(json['timestamp'] as String),
      status: AlertStatus.values.firstWhere(
        (e) => e.toString().split('.').last == json['status'],
        orElse: () => AlertStatus.active,
      ),
      resolvedBy: json['resolved_by'] as String?,
      resolvedAt: json['resolved_at'] != null
          ? DateTime.parse(json['resolved_at'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type.toString().split('.').last,
      'message': message,
      'sender_id': senderId,
      'sender_name': senderName,
      'location': location,
      'timestamp': timestamp.toIso8601String(),
      'status': status.toString().split('.').last,
      'resolved_by': resolvedBy,
      'resolved_at': resolvedAt?.toIso8601String(),
    };
  }
}
