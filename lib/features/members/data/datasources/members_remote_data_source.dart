// lib/features/members/data/datasources/members_remote_data_source.dart

import '../../../../core/network/api_client.dart';

abstract class MembersRemoteDataSource {
  Future<Map<String, dynamic>> getCustomers({
    String? search,
    int? tierId,
    String? isActive,
    int page = 1,
    int limit = 10,
  });
  Future<Map<String, dynamic>> getCustomerDetail(String id);
  Future<Map<String, dynamic>> updateCustomer(
    String id,
    Map<String, dynamic> data,
  );
  Future<Map<String, dynamic>> deleteCustomer(String id);
}

class MembersRemoteDataSourceImpl implements MembersRemoteDataSource {
  final ApiClient _apiClient;

  MembersRemoteDataSourceImpl(this._apiClient);

  @override
  Future<Map<String, dynamic>> getCustomers({
    String? search,
    int? tierId,
    String? isActive,
    int page = 1,
    int limit = 10,
  }) async {
    try {
      final queryParams = <String, dynamic>{'page': page, 'limit': limit};
      if (search != null && search.isNotEmpty) queryParams['search'] = search;
      if (tierId != null) queryParams['tierId'] = tierId;
      if (isActive != null) queryParams['isActive'] = isActive;

      final response = await _apiClient.get(
        '/api/admin/customers',
        queryParameters: queryParams,
      );
      return response.data as Map<String, dynamic>;
    } catch (e) {
      throw Exception('Không thể tải danh sách thành viên!');
    }
  }

  @override
  Future<Map<String, dynamic>> getCustomerDetail(String id) async {
    try {
      final response = await _apiClient.get('/api/admin/customers/$id');
      return response.data as Map<String, dynamic>;
    } catch (e) {
      throw Exception('Không thể tải thông tin chi tiết thành viên!');
    }
  }

  @override
  Future<Map<String, dynamic>> updateCustomer(
    String id,
    Map<String, dynamic> data,
  ) async {
    try {
      final response = await _apiClient.put(
        '/api/admin/customers/$id',
        data: data,
      );
      return response.data as Map<String, dynamic>;
    } catch (e) {
      throw Exception('Không thể cập nhật thông tin khách hàng!');
    }
  }

  @override
  Future<Map<String, dynamic>> deleteCustomer(String id) async {
    try {
      final response = await _apiClient.delete('/api/admin/customers/$id');
      return response.data as Map<String, dynamic>;
    } catch (e) {
      throw Exception('Không thể vô hiệu hóa khách hàng!');
    }
  }
}
