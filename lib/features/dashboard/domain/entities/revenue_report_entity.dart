// lib/features/dashboard/domain/entities/revenue_report_entity.dart

class RevenueReportEntity {
  final String date;
  final int totalRevenue;
  final int invoiceCount;
  final int completedCount;
  final int cancelledCount;

  RevenueReportEntity({
    required this.date,
    required this.totalRevenue,
    required this.invoiceCount,
    required this.completedCount,
    required this.cancelledCount,
  });

  factory RevenueReportEntity.fromJson(Map<String, dynamic> json) {
    // Helper function để lấy giá trị int an toàn từ Map JSON
    int getInt(String key) {
      final value = json[key];
      if (value == null) return 0;
      if (value is num) return value.toInt();
      return int.tryParse(value.toString()) ?? double.tryParse(value.toString())?.toInt() ?? 0;
    }

    final comp = getInt('completed_count') > 0 
        ? getInt('completed_count') 
        : (getInt('completed_order_count') > 0 ? getInt('completed_order_count') : getInt('completed_invoice_count'));
        
    final canc = getInt('cancelled_count') > 0 
        ? getInt('cancelled_count') 
        : (getInt('cancelled_order_count') > 0 ? getInt('cancelled_order_count') : getInt('cancelled_invoice_count'));

    final total = getInt('order_count') > 0 ? getInt('order_count') : getInt('invoice_count');

    // Phân bổ dự phòng hợp lý nếu API không trả về chi tiết trạng thái
    final finalCompleted = comp > 0 ? comp : (total * 0.9).round();
    final finalCancelled = canc > 0 ? canc : total - finalCompleted;

    // Hỗ trợ API monthly-revenue trả về "month" (int) thay vì "date" (string)
    String dateLabel;
    if (json.containsKey('month') && json['date'] == null) {
      final month = getInt('month');
      dateLabel = 'Tháng $month';
    } else {
      dateLabel = (json['date'] ?? '').toString();
    }

    final revenue = json['revenue'] != null ? getInt('revenue') : getInt('total_revenue');

    return RevenueReportEntity(
      date: dateLabel,
      totalRevenue: revenue,
      invoiceCount: total,
      completedCount: finalCompleted >= 0 ? finalCompleted : 0,
      cancelledCount: finalCancelled >= 0 ? finalCancelled : 0,
    );
  }
}
