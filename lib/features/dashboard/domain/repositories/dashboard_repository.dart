// lib/features/dashboard/domain/repositories/dashboard_repository.dart

import '../entities/overview_report_entity.dart';
import '../entities/revenue_report_entity.dart';

abstract class DashboardRepository {
  Future<OverviewReportEntity> getOverviewReport();
  Future<List<RevenueReportEntity>> getRevenueReport({String? startDate, String? endDate});
  Future<List<RevenueReportEntity>> getMonthlyRevenueReport();
}
