// lib/features/dashboard/data/repositories/dashboard_repository_impl.dart

import '../../domain/entities/overview_report_entity.dart';
import '../../domain/entities/revenue_report_entity.dart';
import '../../domain/repositories/dashboard_repository.dart';
import '../datasources/dashboard_remote_data_source.dart';

class DashboardRepositoryImpl implements DashboardRepository {
  final DashboardRemoteDataSource _remoteDataSource;

  DashboardRepositoryImpl(this._remoteDataSource);

  @override
  Future<OverviewReportEntity> getOverviewReport() async {
    final responseBody = await _remoteDataSource.getOverviewReport();
    return OverviewReportEntity.fromJson(responseBody);
  }

  @override
  Future<List<RevenueReportEntity>> getRevenueReport({String? startDate, String? endDate}) async {
    final responseBody = await _remoteDataSource.getRevenueReport(startDate: startDate, endDate: endDate);
    final list = responseBody['data'] as List<dynamic>? ?? [];
    return list.map((item) => RevenueReportEntity.fromJson(item as Map<String, dynamic>)).toList();
  }

  @override
  Future<List<RevenueReportEntity>> getMonthlyRevenueReport() async {
    final responseBody = await _remoteDataSource.getMonthlyRevenueReport();
    final list = responseBody['data'] as List<dynamic>? ?? [];
    return list.map((item) => RevenueReportEntity.fromJson(item as Map<String, dynamic>)).toList();
  }
}
