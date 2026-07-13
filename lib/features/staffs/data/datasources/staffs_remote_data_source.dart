// lib/features/staffs/data/datasources/staffs_remote_data_source.dart

import '../../../../core/network/api_client.dart';

abstract class StaffsRemoteDataSource {
  Future<Map<String, dynamic>> getEmployees();
  Future<Map<String, dynamic>> getEmployeeDetail(String id);
  Future<Map<String, dynamic>> updateEmployee(String id, Map<String, dynamic> data);
  Future<Map<String, dynamic>> createEmployee(Map<String, dynamic> data);
  Future<Map<String, dynamic>> deleteEmployee(String id);
}

class StaffsRemoteDataSourceImpl implements StaffsRemoteDataSource {
  final ApiClient _apiClient;

  StaffsRemoteDataSourceImpl(this._apiClient);

  @override
  Future<Map<String, dynamic>> getEmployees() async {
    try {
      final response = await _apiClient.get('/api/admin/employees');
      return response.data as Map<String, dynamic>;
    } catch (e) {
      throw Exception('Không thể tải danh sách nhân viên từ máy chủ!');
    }
  }

  @override
  Future<Map<String, dynamic>> getEmployeeDetail(String id) async {
    try {
      final response = await _apiClient.get('/api/admin/employees/$id');
      return response.data as Map<String, dynamic>;
    } catch (e) {
      throw Exception('Không thể tải thông tin chi tiết nhân viên!');
    }
  }

  @override
  Future<Map<String, dynamic>> updateEmployee(String id, Map<String, dynamic> data) async {
    try {
      final response = await _apiClient.put(
        '/api/admin/employees/$id',
        data: data,
      );
      return response.data as Map<String, dynamic>;
    } catch (e) {
      throw Exception('Không thể cập nhật tài khoản nhân viên!');
    }
  }

  @override
  Future<Map<String, dynamic>> createEmployee(Map<String, dynamic> data) async {
    try {
      final response = await _apiClient.post('/api/admin/employees', data: data);
      return response.data as Map<String, dynamic>;
    } catch (e) {
      throw Exception('Không thể tạo tài khoản nhân viên mới!');
    }
  }

  @override
  Future<Map<String, dynamic>> deleteEmployee(String id) async {
    try {
      final response = await _apiClient.delete('/api/admin/employees/$id');
      return response.data as Map<String, dynamic>;
    } catch (e) {
      throw Exception('Không thể xóa nhân viên!');
    }
  }
}
