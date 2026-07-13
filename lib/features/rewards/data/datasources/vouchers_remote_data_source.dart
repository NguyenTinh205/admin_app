// lib/features/rewards/data/datasources/vouchers_remote_data_source.dart

import '../../../../core/network/api_client.dart';

abstract class VouchersRemoteDataSource {
  Future<Map<String, dynamic>> getVouchers({int limit = 20, int offset = 0});
  Future<Map<String, dynamic>> createVoucher(Map<String, dynamic> data);
  Future<Map<String, dynamic>> getVoucherDetail(String id);
  Future<Map<String, dynamic>> updateVoucher(String id, Map<String, dynamic> data);
  Future<Map<String, dynamic>> deleteVoucher(String id);
}

class VouchersRemoteDataSourceImpl implements VouchersRemoteDataSource {
  final ApiClient _apiClient;

  VouchersRemoteDataSourceImpl(this._apiClient);

  @override
  Future<Map<String, dynamic>> getVouchers({int limit = 20, int offset = 0}) async {
    try {
      final response = await _apiClient.get(
        '/api/admin/vouchers',
        queryParameters: {
          'limit': limit,
          'offset': offset,
        },
      );
      return response.data as Map<String, dynamic>;
    } catch (e) {
      throw Exception('Không thể lấy danh sách voucher từ máy chủ! Chi tiết: $e');
    }
  }

  @override
  Future<Map<String, dynamic>> createVoucher(Map<String, dynamic> data) async {
    try {
      final response = await _apiClient.post(
        '/api/admin/vouchers',
        data: data,
      );
      return response.data as Map<String, dynamic>;
    } catch (e) {
      throw Exception('Không thể tạo chương trình ưu đãi voucher mới! Chi tiết: $e');
    }
  }

  @override
  Future<Map<String, dynamic>> getVoucherDetail(String id) async {
    try {
      final response = await _apiClient.get('/api/admin/vouchers/$id');
      return response.data as Map<String, dynamic>;
    } catch (e) {
      throw Exception('Không thể tải thông tin chi tiết Voucher! Chi tiết: $e');
    }
  }

  @override
  Future<Map<String, dynamic>> updateVoucher(String id, Map<String, dynamic> data) async {
    try {
      final response = await _apiClient.put(
        '/api/admin/vouchers/$id',
        data: data,
      );
      return response.data as Map<String, dynamic>;
    } catch (e) {
      throw Exception('Không thể cập nhật chương trình ưu đãi Voucher! Chi tiết: $e');
    }
  }

  @override
  Future<Map<String, dynamic>> deleteVoucher(String id) async {
    try {
      final response = await _apiClient.delete('/api/admin/vouchers/$id');
      return response.data as Map<String, dynamic>;
    } catch (e) {
      throw Exception('Không thể vô hiệu hóa ưu đãi Voucher! Chi tiết: $e');
    }
  }
}
