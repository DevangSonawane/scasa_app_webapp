import 'package:equatable/equatable.dart';

enum AmenityStatus { available, maintenance, closed }

class AmenityModel extends Equatable {
  final String id;
  final String name;
  final String description;
  final AmenityStatus status;
  final String location;
  final double bookingFee;
  final int maxOccupancy;
  final List<String> images;
  final String? rules;

  const AmenityModel({
    required this.id,
    required this.name,
    required this.description,
    required this.status,
    required this.location,
    required this.bookingFee,
    required this.maxOccupancy,
    this.images = const [],
    this.rules,
  });

  @override
  List<Object?> get props => [
        id,
        name,
        description,
        status,
        location,
        bookingFee,
        maxOccupancy,
        images,
        rules,
      ];

  factory AmenityModel.fromJson(Map<String, dynamic> json) {
    return AmenityModel(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String,
      status: AmenityStatus.values.firstWhere(
        (e) => e.toString().split('.').last == json['status'],
        orElse: () => AmenityStatus.available,
      ),
      location: json['location'] as String,
      bookingFee: (json['booking_fee'] as num).toDouble(),
      maxOccupancy: json['max_occupancy'] as int,
      images: (json['images'] as List<dynamic>?)?.map((e) => e as String).toList() ?? [],
      rules: json['rules'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'status': status.toString().split('.').last,
      'location': location,
      'booking_fee': bookingFee,
      'max_occupancy': maxOccupancy,
      'images': images,
      'rules': rules,
    };
  }
}
