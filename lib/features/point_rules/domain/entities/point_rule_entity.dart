// lib/features/point_rules/domain/entities/point_rule_entity.dart

class PointRuleEntity {
  final int conversionAmount; // Số tiền tương ứng (ví dụ: 10000 VND)
  final int pointsEarned; // Số điểm nhận được tương ứng (ví dụ: 1 điểm)
  final int signUpBonus; // Điểm thưởng khi đăng ký mới
  final int birthdayBonus; // Điểm thưởng sinh nhật
  final int maxPointsPerOrder; // Điểm thưởng tối đa của 1 đơn hàng
  final bool enablePointsExpiry; // Có giới hạn hạn sử dụng điểm hay không

  PointRuleEntity({
    required this.conversionAmount,
    required this.pointsEarned,
    required this.signUpBonus,
    required this.birthdayBonus,
    required this.maxPointsPerOrder,
    required this.enablePointsExpiry,
  });

  PointRuleEntity copyWith({
    int? conversionAmount,
    int? pointsEarned,
    int? signUpBonus,
    int? birthdayBonus,
    int? maxPointsPerOrder,
    bool? enablePointsExpiry,
  }) {
    return PointRuleEntity(
      conversionAmount: conversionAmount ?? this.conversionAmount,
      pointsEarned: pointsEarned ?? this.pointsEarned,
      signUpBonus: signUpBonus ?? this.signUpBonus,
      birthdayBonus: birthdayBonus ?? this.birthdayBonus,
      maxPointsPerOrder: maxPointsPerOrder ?? this.maxPointsPerOrder,
      enablePointsExpiry: enablePointsExpiry ?? this.enablePointsExpiry,
    );
  }
}
