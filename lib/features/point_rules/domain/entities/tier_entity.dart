// lib/features/point_rules/domain/entities/tier_entity.dart

class TierEntity {
  final String id;
  final String tierName;
  final int minPoints;
  final double pointMultiplier;
  final String colorCode;

  TierEntity({
    required this.id,
    required this.tierName,
    required this.minPoints,
    required this.pointMultiplier,
    required this.colorCode,
  });

  factory TierEntity.fromJson(Map<String, dynamic> json) {
    return TierEntity(
      id: (json['id'] ?? '').toString(),
      tierName: (json['tier_name'] ?? '').toString(),
      minPoints: int.tryParse(json['min_points']?.toString() ?? '') ?? 0,
      pointMultiplier: double.tryParse(json['point_multiplier']?.toString() ?? '') ?? 1.0,
      colorCode: (json['color_code'] ?? '#CCCCCC').toString(),
    );
  }
}
