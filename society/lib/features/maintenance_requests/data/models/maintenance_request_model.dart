import 'package:equatable/equatable.dart';

enum MaintenanceCategory {
  plumbing,
  electrical,
  cleaning,
  security,
  other,
}

enum MaintenancePriority {
  low,
  medium,
  high,
}

enum MaintenanceStatus {
  pending,
  inProgress,
  completed,
  cancelled,
}

extension MaintenanceCategoryExtension on MaintenanceCategory {
  String get value {
    switch (this) {
      case MaintenanceCategory.plumbing:
        return 'plumbing';
      case MaintenanceCategory.electrical:
        return 'electrical';
      case MaintenanceCategory.cleaning:
        return 'cleaning';
      case MaintenanceCategory.security:
        return 'security';
      case MaintenanceCategory.other:
        return 'other';
    }
  }

  static MaintenanceCategory fromString(String value) {
    switch (value.toLowerCase()) {
      case 'plumbing':
        return MaintenanceCategory.plumbing;
      case 'electrical':
        return MaintenanceCategory.electrical;
      case 'cleaning':
        return MaintenanceCategory.cleaning;
      case 'security':
        return MaintenanceCategory.security;
      case 'other':
        return MaintenanceCategory.other;
      default:
        return MaintenanceCategory.other;
    }
  }
}

extension MaintenancePriorityExtension on MaintenancePriority {
  String get value {
    switch (this) {
      case MaintenancePriority.low:
        return 'low';
      case MaintenancePriority.medium:
        return 'medium';
      case MaintenancePriority.high:
        return 'high';
    }
  }

  static MaintenancePriority fromString(String value) {
    switch (value.toLowerCase()) {
      case 'low':
        return MaintenancePriority.low;
      case 'medium':
        return MaintenancePriority.medium;
      case 'high':
        return MaintenancePriority.high;
      default:
        return MaintenancePriority.medium;
    }
  }
}

extension MaintenanceStatusExtension on MaintenanceStatus {
  String get value {
    switch (this) {
      case MaintenanceStatus.pending:
        return 'pending';
      case MaintenanceStatus.inProgress:
        return 'in-progress';
      case MaintenanceStatus.completed:
        return 'completed';
      case MaintenanceStatus.cancelled:
        return 'cancelled';
    }
  }

  static MaintenanceStatus fromString(String value) {
    switch (value.toLowerCase()) {
      case 'pending':
        return MaintenanceStatus.pending;
      case 'in-progress':
      case 'in_progress':
        return MaintenanceStatus.inProgress;
      case 'completed':
        return MaintenanceStatus.completed;
      case 'cancelled':
        return MaintenanceStatus.cancelled;
      default:
        return MaintenanceStatus.pending;
    }
  }
}

class MaintenanceRequestModel extends Equatable {
  final String id;
  final String title;
  final String description;
  final MaintenanceCategory category;
  final MaintenancePriority priority;
  final MaintenanceStatus status;
  final String requestedBy;
  final String flatNumber;
  final DateTime dateRequested;
  final String? assignedTo;
  final DateTime createdAt;
  final DateTime? updatedAt;

  const MaintenanceRequestModel({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.priority,
    required this.status,
    required this.requestedBy,
    required this.flatNumber,
    required this.dateRequested,
    this.assignedTo,
    required this.createdAt,
    this.updatedAt,
  });

  @override
  List<Object?> get props => [
        id,
        title,
        description,
        category,
        priority,
        status,
        requestedBy,
        flatNumber,
        dateRequested,
        assignedTo,
        createdAt,
        updatedAt,
      ];

  factory MaintenanceRequestModel.fromJson(Map<String, dynamic> json) {
    return MaintenanceRequestModel(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      category: MaintenanceCategoryExtension.fromString(
        json['category'] as String? ?? 'other',
      ),
      priority: MaintenancePriorityExtension.fromString(
        json['priority'] as String? ?? 'medium',
      ),
      status: MaintenanceStatusExtension.fromString(
        json['status'] as String? ?? 'pending',
      ),
      requestedBy: json['requested_by'] as String,
      flatNumber: json['flat_number'] as String,
      dateRequested: json['date_requested'] != null
          ? DateTime.parse(json['date_requested'] as String)
          : DateTime.now(),
      assignedTo: json['assigned_to'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'category': category.value,
      'priority': priority.value,
      'status': status.value,
      'requested_by': requestedBy,
      'flat_number': flatNumber,
      'date_requested': dateRequested.toIso8601String(),
      'assigned_to': assignedTo,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  MaintenanceRequestModel copyWith({
    String? id,
    String? title,
    String? description,
    MaintenanceCategory? category,
    MaintenancePriority? priority,
    MaintenanceStatus? status,
    String? requestedBy,
    String? flatNumber,
    DateTime? dateRequested,
    String? assignedTo,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return MaintenanceRequestModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      priority: priority ?? this.priority,
      status: status ?? this.status,
      requestedBy: requestedBy ?? this.requestedBy,
      flatNumber: flatNumber ?? this.flatNumber,
      dateRequested: dateRequested ?? this.dateRequested,
      assignedTo: assignedTo ?? this.assignedTo,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

