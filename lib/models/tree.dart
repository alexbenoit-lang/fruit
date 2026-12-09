import 'package:latlong2/latlong.dart';

enum TreeStatus { private, public, wild }

extension TreeStatusX on TreeStatus {
  String get label {
    switch (this) {
      case TreeStatus.private:
        return 'Privé';
      case TreeStatus.public:
        return 'Public';
      case TreeStatus.wild:
        return 'Sauvage';
    }
  }

  String get emoji {
    switch (this) {
      case TreeStatus.private:
        return '🏡';
      case TreeStatus.public:
        return '🏛️';
      case TreeStatus.wild:
        return '🌿';
    }
  }

  static TreeStatus fromString(String value) => TreeStatus.values
      .firstWhere((s) => s.name == value, orElse: () => TreeStatus.private);
}

class Tree {
  final String id;
  final String createdBy;
  final TreeStatus status;
  final String fruitType;
  final String? description;
  final String? harvestPeriod;
  final LatLng position;
  final DateTime createdAt;

  const Tree({
    required this.id,
    required this.createdBy,
    required this.status,
    required this.fruitType,
    this.description,
    this.harvestPeriod,
    required this.position,
    required this.createdAt,
  });

  factory Tree.fromJson(Map<String, dynamic> json) => Tree(
        id: json['id'] as String,
        createdBy: json['created_by'] as String,
        status: TreeStatusX.fromString(json['status'] as String),
        fruitType: json['fruit_type'] as String,
        description: json['description'] as String?,
        harvestPeriod: json['harvest_period'] as String?,
        position: LatLng(
          (json['latitude'] as num).toDouble(),
          (json['longitude'] as num).toDouble(),
        ),
        createdAt: DateTime.parse(json['created_at'] as String),
      );
}
