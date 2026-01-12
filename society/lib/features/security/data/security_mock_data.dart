import 'package:flutter/material.dart';

class EmergencyContact {
  final String id;
  final String name;
  final String role;
  final String phoneNumber;
  final String category; // medical, fire, police, security, maintenance

  const EmergencyContact({
    required this.id,
    required this.name,
    required this.role,
    required this.phoneNumber,
    required this.category,
  });
}

class SecurityAlertMock {
  final String id;
  final String type; // info, warning
  final String message;
  final String time;

  const SecurityAlertMock({
    required this.id,
    required this.type,
    required this.message,
    required this.time,
  });
}

class CameraFeedMock {
  final String id;
  final String name;
  final String location;
  final String status; // online, offline, maintenance
  final bool isRecording;
  final String lastActivity;
  final bool aiEnabled;

  const CameraFeedMock({
    required this.id,
    required this.name,
    required this.location,
    required this.status,
    required this.isRecording,
    required this.lastActivity,
    required this.aiEnabled,
  });
}

class SecurityStaffMock {
  final String name;
  final String status; // online, away
  final String location;

  const SecurityStaffMock({
    required this.name,
    required this.status,
    required this.location,
  });
}

class SecurityMockData {
  static const List<EmergencyContact> emergencyContacts = [
    EmergencyContact(
      id: '1',
      name: 'City Hospital',
      role: 'Emergency Room',
      phoneNumber: '102',
      category: 'medical',
    ),
    EmergencyContact(
      id: '2',
      name: 'Fire Station',
      role: 'Emergency Response',
      phoneNumber: '101',
      category: 'fire',
    ),
    EmergencyContact(
      id: '3',
      name: 'Police Station',
      role: 'Local Precinct',
      phoneNumber: '100',
      category: 'police',
    ),
    EmergencyContact(
      id: '4',
      name: 'Head Security',
      role: 'Rajesh Kumar',
      phoneNumber: '+91 98765 43210',
      category: 'security',
    ),
    EmergencyContact(
      id: '5',
      name: 'Maintenance Lead',
      role: 'Suresh Singh',
      phoneNumber: '+91 98765 43211',
      category: 'maintenance',
    ),
  ];

  static const List<SecurityAlertMock> securityAlerts = [
    SecurityAlertMock(
      id: '1',
      type: 'info',
      message: 'All security systems operational',
      time: '10 minutes ago',
    ),
    SecurityAlertMock(
      id: '2',
      type: 'warning',
      message: 'Gate B camera offline - maintenance required',
      time: '2 hours ago',
    ),
    SecurityAlertMock(
      id: '3',
      type: 'info',
      message: 'Night shift security guard checked in',
      time: '8 hours ago',
    ),
  ];

  static const List<CameraFeedMock> cameras = [
    CameraFeedMock(
      id: 'cam-01',
      name: 'Main Gate',
      location: 'Entrance',
      status: 'online',
      isRecording: true,
      lastActivity: '2 min ago',
      aiEnabled: true,
    ),
    CameraFeedMock(
      id: 'cam-02',
      name: 'Lobby',
      location: 'Ground Floor',
      status: 'online',
      isRecording: true,
      lastActivity: '1 min ago',
      aiEnabled: true,
    ),
    CameraFeedMock(
      id: 'cam-03',
      name: 'Block A Entrance',
      location: 'Block A',
      status: 'online',
      isRecording: false,
      lastActivity: '5 min ago',
      aiEnabled: true,
    ),
    CameraFeedMock(
      id: 'cam-04',
      name: 'Swimming Pool',
      location: 'Amenities',
      status: 'offline',
      isRecording: false,
      lastActivity: '2 hours ago',
      aiEnabled: false,
    ),
    CameraFeedMock(
      id: 'cam-05',
      name: 'Parking Area',
      location: 'Basement',
      status: 'online',
      isRecording: true,
      lastActivity: 'Live',
      aiEnabled: true,
    ),
    CameraFeedMock(
      id: 'cam-06',
      name: 'Garden Area',
      location: 'Outdoor',
      status: 'maintenance',
      isRecording: false,
      lastActivity: '1 day ago',
      aiEnabled: false,
    ),
  ];

  static const List<SecurityStaffMock> staff = [
    SecurityStaffMock(name: 'Security Guard', status: 'online', location: 'Main Gate'),
    SecurityStaffMock(name: 'Night Watchman', status: 'online', location: 'Patrol'),
    SecurityStaffMock(name: 'Admin', status: 'online', location: 'Office'),
    SecurityStaffMock(name: 'Maintenance', status: 'away', location: 'Block B'),
    SecurityStaffMock(name: 'AI System', status: 'online', location: 'Server Room'),
  ];
}
