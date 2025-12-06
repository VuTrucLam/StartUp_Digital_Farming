// lib/models/plot_model.dart
class Plot {
  final String id;
  final String bedId;
  final String name;
  final String datePlanted;
  final int treeCount;
  final String variety;
  final String status;
  final String expectedHarvest;

  Plot({
    required this.id,
    required this.bedId,
    required this.name,
    required this.datePlanted,
    required this.treeCount,
    required this.variety,
    required this.status,
    required this.expectedHarvest,
  });

  factory Plot.fromJson(Map<String, dynamic> json) {
    return Plot(
      id: json['_id'] ?? '',
      bedId: json['bed_id'] ?? '',
      name: json['name'] ?? '',
      datePlanted: json['date_planted'] ?? '',
      treeCount: json['tree_count'] ?? 0,
      variety: json['variety'] ?? '',
      status: json['status'] ?? 'active',
      expectedHarvest: json['expected_harvest'] ?? '',
    );
  }
}
