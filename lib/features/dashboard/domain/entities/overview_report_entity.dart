// lib/features/dashboard/domain/entities/overview_report_entity.dart

class OverviewReportEntity {
  final int totalRevenue;
  final int totalOrders;
  final int totalMembers;
  final int totalVouchersRedeemed;

  OverviewReportEntity({
    required this.totalRevenue,
    required this.totalOrders,
    required this.totalMembers,
    required this.totalVouchersRedeemed,
  });

  factory OverviewReportEntity.fromJson(Map<String, dynamic> json) {
    final data = json['data'] as Map<String, dynamic>? ?? {};
    return OverviewReportEntity(
      totalRevenue: int.tryParse(data['total_revenue']?.toString() ?? '') ?? 0,
      totalOrders: int.tryParse(data['total_orders']?.toString() ?? '') ?? 0,
      totalMembers: int.tryParse(data['total_members']?.toString() ?? '') ?? 0,
      totalVouchersRedeemed: int.tryParse(data['total_vouchers_redeemed']?.toString() ?? '') ?? 0,
    );
  }
}
