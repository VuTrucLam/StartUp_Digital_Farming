// lib/models/bed_model.dart
class Bed {
  final String id;
  final String name;
  final String area;
  final String createdAt;

  Bed({
    required this.id,
    required this.name,
    required this.area,
    required this.createdAt,
  });

  factory Bed.fromJson(Map<String, dynamic> json) {
    return Bed(
      id: json['_id'] ?? json['bed_id'] ?? '',
      name: json['name'] ?? '',
      area: (json['area'] ?? '').toString(),
      createdAt: json['created_at'] ?? '',
    );
  }
}
