// lib/features/members/domain/entities/member_entity.dart

class MemberPointHistory {
  final String id;
  final String date;
  final String description; // Ví dụ: "Mua hàng tại quầy", "Đổi voucher"
  final int pointsChanged; // Ví dụ: +50 hoặc -200

  MemberPointHistory({
    required this.id,
    required this.date,
    required this.description,
    required this.pointsChanged,
  });
}

class MemberInvoice {
  final String id;
  final String invoiceCode;
  final int finalAmount;
  final String status;
  final String paidAt;
  final String createdAt;
  final String branchName;

  MemberInvoice({
    required this.id,
    required this.invoiceCode,
    required this.finalAmount,
    required this.status,
    required this.paidAt,
    required this.createdAt,
    required this.branchName,
  });

  factory MemberInvoice.fromJson(Map<String, dynamic> json) {
    return MemberInvoice(
      id: (json['id'] ?? '').toString(),
      invoiceCode: (json['invoice_code'] ?? '').toString(),
      finalAmount: int.tryParse(json['final_amount']?.toString() ?? '') ?? 0,
      status: (json['status'] ?? '').toString(),
      paidAt: (json['paid_at'] ?? '').toString(),
      createdAt: (json['created_at'] ?? '').toString(),
      branchName: (json['branch_name'] ?? '').toString(),
    );
  }
}

class MemberEntity {
  final String id;
  final String name; // full_name
  final String phone; // phone_number
  final String email;
  final String gender;
  final String dateOfBirth; // date_of_birth
  final int totalPoints; // current_points
  final int totalAccumulatedPoints; // total_accumulated_points
  final String barcode;
  final bool isActive; // is_active
  final String memberLevel; // tier_name
  final String colorCode; // color_code
  final List<MemberPointHistory> pointHistory;
  final List<MemberInvoice> invoices;

  MemberEntity({
    required this.id,
    required this.name,
    required this.phone,
    required this.email,
    required this.gender,
    required this.dateOfBirth,
    required this.totalPoints,
    required this.totalAccumulatedPoints,
    required this.barcode,
    required this.isActive,
    required this.memberLevel,
    required this.colorCode,
    required this.pointHistory,
    required this.invoices,
  });

  factory MemberEntity.fromJson(Map<String, dynamic> json) {
    final invoicesList = json['invoices'] as List<dynamic>? ?? [];
    return MemberEntity(
      id: (json['id'] ?? '').toString(),
      name: (json['full_name'] ?? '').toString(),
      phone: (json['phone_number'] ?? '').toString(),
      email: (json['email'] ?? '').toString(),
      gender: (json['gender'] ?? '').toString(),
      dateOfBirth: (json['date_of_birth'] ?? '').toString(),
      totalPoints: int.tryParse(json['current_points']?.toString() ?? '') ?? 0,
      totalAccumulatedPoints: int.tryParse(json['total_accumulated_points']?.toString() ?? '') ?? 0,
      barcode: (json['barcode'] ?? '').toString(),
      isActive: json['is_active'] as bool? ?? true,
      memberLevel: () {
        final rawTier = (json['tier_name'] ?? 'Bạc').toString().trim().toLowerCase();
        if (rawTier == 'silver' || rawTier == 'bạc') return 'Bạc';
        if (rawTier == 'gold' || rawTier == 'vàng') return 'Vàng';
        if (rawTier == 'diamond' || rawTier == 'kim cương') return 'Kim Cương';
        if (rawTier == 'platinum' || rawTier == 'bạch kim') return 'Bạch Kim';
        if (rawTier == 'bronze' || rawTier == 'đồng') return 'Đồng';
        return (json['tier_name'] ?? 'Bạc').toString(); // fallback
      }(),
      colorCode: (json['color_code'] ?? '#CCCCCC').toString(),
      pointHistory: const [], 
      invoices: invoicesList.map((item) => MemberInvoice.fromJson(item as Map<String, dynamic>)).toList(),
    );
  }

  MemberEntity copyWith({
    String? id,
    String? name,
    String? phone,
    String? email,
    String? gender,
    String? dateOfBirth,
    int? totalPoints,
    int? totalAccumulatedPoints,
    String? barcode,
    bool? isActive,
    String? memberLevel,
    String? colorCode,
    List<MemberPointHistory>? pointHistory,
    List<MemberInvoice>? invoices,
  }) {
    return MemberEntity(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      gender: gender ?? this.gender,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      totalPoints: totalPoints ?? this.totalPoints,
      totalAccumulatedPoints: totalAccumulatedPoints ?? this.totalAccumulatedPoints,
      barcode: barcode ?? this.barcode,
      isActive: isActive ?? this.isActive,
      memberLevel: memberLevel ?? this.memberLevel,
      colorCode: colorCode ?? this.colorCode,
      pointHistory: pointHistory ?? this.pointHistory,
      invoices: invoices ?? this.invoices,
    );
  }
}
