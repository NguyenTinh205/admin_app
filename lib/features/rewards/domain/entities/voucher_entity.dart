// lib/features/rewards/domain/entities/voucher_entity.dart

class VoucherEntity {
  final String id;
  final String code;
  final String title;
  final String discountType; 
  final int discountValue;
  final int maxDiscount;
  final int pointCost;
  final int stockQuantity;
  final List<int> applicableTiers;
  final String validFrom;
  final String validTo;
  final int expiryDays;
  final bool isActive;

  VoucherEntity({
    required this.id,
    required this.code,
    required this.title,
    required this.discountType,
    required this.discountValue,
    required this.maxDiscount,
    required this.pointCost,
    required this.stockQuantity,
    required this.applicableTiers,
    required this.validFrom,
    required this.validTo,
    required this.expiryDays,
    required this.isActive,
  });

  factory VoucherEntity.fromJson(Map<String, dynamic> json) {
    return VoucherEntity(
      id: (json['id'] ?? '').toString(),
      code: (json['code'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      discountType: (json['discount_type'] ?? 'FIXED').toString(),
      discountValue: int.tryParse(json['discount_value']?.toString() ?? '') ?? 0,
      maxDiscount: int.tryParse(json['max_discount']?.toString() ?? '') ?? 0,
      pointCost: int.tryParse(json['point_cost']?.toString() ?? '') ?? 0,
      stockQuantity: int.tryParse(json['stock_quantity']?.toString() ?? '') ?? 0,
      applicableTiers: List<int>.from(json['applicable_tiers'] ?? []),
      validFrom: (json['valid_from'] ?? '').toString(),
      validTo: (json['valid_to'] ?? '').toString(),
      expiryDays: int.tryParse(json['expiry_days']?.toString() ?? '') ?? 0,
      isActive: json['is_active'] as bool? ?? true,
    );
  }

  VoucherEntity copyWith({
    String? id,
    String? code,
    String? title,
    String? discountType,
    int? discountValue,
    int? maxDiscount,
    int? pointCost,
    int? stockQuantity,
    List<int>? applicableTiers,
    String? validFrom,
    String? validTo,
    int? expiryDays,
    bool? isActive,
  }) {
    return VoucherEntity(
      id: id ?? this.id,
      code: code ?? this.code,
      title: title ?? this.title,
      discountType: discountType ?? this.discountType,
      discountValue: discountValue ?? this.discountValue,
      maxDiscount: maxDiscount ?? this.maxDiscount,
      pointCost: pointCost ?? this.pointCost,
      stockQuantity: stockQuantity ?? this.stockQuantity,
      applicableTiers: applicableTiers ?? this.applicableTiers,
      validFrom: validFrom ?? this.validFrom,
      validTo: validTo ?? this.validTo,
      expiryDays: expiryDays ?? this.expiryDays,
      isActive: isActive ?? this.isActive,
    );
  }
}
