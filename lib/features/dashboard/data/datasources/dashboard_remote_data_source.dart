// lib/features/dashboard/data/datasources/dashboard_remote_data_source.dart

import '../../../../core/network/api_client.dart';

abstract class DashboardRemoteDataSource {
  Future<Map<String, dynamic>> getOverviewReport();
  Future<Map<String, dynamic>> getRevenueReport({String? startDate, String? endDate});
  Future<Map<String, dynamic>> getMonthlyRevenueReport();
}

class DashboardRemoteDataSourceImpl implements DashboardRemoteDataSource {
  final ApiClient _apiClient;

  DashboardRemoteDataSourceImpl(this._apiClient);

  @override
  Future<Map<String, dynamic>> getOverviewReport() async {
    try {
      final response = await _apiClient.get('/api/admin/reports/overview');
      return response.data as Map<String, dynamic>;
    } catch (e) {
      throw Exception('Không thể tải báo cáo tổng quan Dashboard! Chi tiết: $e');
    }
  }

  @override
  Future<Map<String, dynamic>> getRevenueReport({String? startDate, String? endDate}) async {
    try {
      final queryParams = <String, dynamic>{};
      if (startDate != null) queryParams['start_date'] = startDate;
      if (endDate != null) queryParams['end_date'] = endDate;

      final response = await _apiClient.get(
        '/api/admin/reports/revenue',
        queryParameters: queryParams,
      );
      return response.data as Map<String, dynamic>;
    } catch (e) {
      throw Exception('Không thể tải báo cáo doanh thu Dashboard! Chi tiết: $e');
    }
  }

  @override
  Future<Map<String, dynamic>> getMonthlyRevenueReport() async {
    try {
      final response = await _apiClient.get('/api/admin/reports/monthly-revenue');
      return response.data as Map<String, dynamic>;
    } catch (e) {
      throw Exception('Không thể tải báo cáo doanh thu 12 tháng! Chi tiết: $e');
    }
  }
}
