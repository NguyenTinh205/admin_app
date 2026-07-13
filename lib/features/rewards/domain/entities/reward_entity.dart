// lib/features/rewards/domain/entities/reward_entity.dart

class RewardEntity {
  final String id;
  final String title;
  final String description;
  final int pointsRequired;
  final int stock;
  final String status; // 'ACTIVE' (Đang áp dụng), 'OUT_OF_STOCK' (Hết quà), 'SUSPENDED' (Tạm ngưng)
  final String expiryDate;
  final String imageUrl;

  RewardEntity({
    required this.id,
    required this.title,
    required this.description,
    required this.pointsRequired,
    required this.stock,
    required this.status,
    required this.expiryDate,
    required this.imageUrl,
  });

  RewardEntity copyWith({
    String? id,
    String? title,
    String? description,
    int? pointsRequired,
    int? stock,
    String? status,
    String? expiryDate,
    String? imageUrl,
  }) {
    return RewardEntity(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      pointsRequired: pointsRequired ?? this.pointsRequired,
      stock: stock ?? this.stock,
      status: status ?? this.status,
      expiryDate: expiryDate ?? this.expiryDate,
      imageUrl: imageUrl ?? this.imageUrl,
    );
  }
}
