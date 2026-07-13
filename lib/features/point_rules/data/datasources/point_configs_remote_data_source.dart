// lib/features/point_rules/data/datasources/point_configs_remote_data_source.dart

import '../../../../core/network/api_client.dart';

abstract class PointConfigsRemoteDataSource {
  Future<Map<String, dynamic>> getPointConfigs();
  Future<Map<String, dynamic>> updatePointConfig(int id, Map<String, dynamic> data);
  Future<Map<String, dynamic>> createPointConfig(Map<String, dynamic> data);
}

class PointConfigsRemoteDataSourceImpl implements PointConfigsRemoteDataSource {
  final ApiClient _apiClient;

  PointConfigsRemoteDataSourceImpl(this._apiClient);

  @override
  Future<Map<String, dynamic>> getPointConfigs() async {
    try {
      final response = await _apiClient.get('/api/admin/point-configs');
      return response.data as Map<String, dynamic>;
    } catch (e) {
      throw Exception('Không thể tải cấu hình điểm tích lũy!');
    }
  }

  @override
  Future<Map<String, dynamic>> updatePointConfig(int id, Map<String, dynamic> data) async {
    try {
      final response = await _apiClient.put('/api/admin/point-configs/$id', data: data);
      return response.data as Map<String, dynamic>;
    } catch (e) {
      throw Exception('Không thể cập nhật cấu hình điểm tích lũy!');
    }
  }

  @override
  Future<Map<String, dynamic>> createPointConfig(Map<String, dynamic> data) async {
    try {
      final response = await _apiClient.post('/api/admin/point-configs', data: data);
      return response.data as Map<String, dynamic>;
    } catch (e) {
      throw Exception('Không thể tạo cấu hình điểm tích lũy mới!');
    }
  }
}
