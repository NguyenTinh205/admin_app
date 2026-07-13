// lib/features/point_rules/data/datasources/tiers_remote_data_source.dart

import '../../../../core/network/api_client.dart';

abstract class TiersRemoteDataSource {
  Future<Map<String, dynamic>> getTiers();
  Future<Map<String, dynamic>> updateTier(String id, Map<String, dynamic> data);
}

class TiersRemoteDataSourceImpl implements TiersRemoteDataSource {
  final ApiClient _apiClient;

  TiersRemoteDataSourceImpl(this._apiClient);

  @override
  Future<Map<String, dynamic>> getTiers() async {
    try {
      final response = await _apiClient.get('/api/admin/tiers');
      return response.data as Map<String, dynamic>;
    } catch (e) {
      throw Exception('Không thể tải danh sách hạng thành viên!');
    }
  }

  @override
  Future<Map<String, dynamic>> updateTier(String id, Map<String, dynamic> data) async {
    try {
      final response = await _apiClient.put('/api/admin/tiers/$id', data: data);
      return response.data as Map<String, dynamic>;
    } catch (e) {
      throw Exception('Không thể cập nhật thông tin hạng thành viên!');
    }
  }
}
