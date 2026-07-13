// lib/features/invoices/data/datasources/invoice_remote_data_source.dart

import '../../../../core/network/api_client.dart';

abstract class InvoiceRemoteDataSource {
  Future<Map<String, dynamic>> getInvoices({
    String? search,
    String? status,
    String? startDate,
    String? endDate,
    int page = 1,
    int limit = 10,
  });

  Future<Map<String, dynamic>> getInvoiceDetail(int id);
  Future<Map<String, dynamic>> updateInvoiceStatus(int id, String status);
}

class InvoiceRemoteDataSourceImpl implements InvoiceRemoteDataSource {
  final ApiClient _apiClient;

  InvoiceRemoteDataSourceImpl(this._apiClient);

  @override
  Future<Map<String, dynamic>> getInvoiceDetail(int id) async {
    try {
      final response = await _apiClient.get('/api/admin/invoices/$id');
      return response.data as Map<String, dynamic>;
    } catch (e) {
      throw Exception('Không thể lấy chi tiết hóa đơn từ máy chủ!');
    }
  }

  @override
  Future<Map<String, dynamic>> getInvoices({
    String? search,
    String? status,
    String? startDate,
    String? endDate,
    int page = 1,
    int limit = 10,
  }) async {
    try {
      final queryParams = <String, dynamic>{
        'page': page,
        'limit': limit,
      };

      if (search != null && search.isNotEmpty) {
        queryParams['search'] = search;
      }
      if (status != null && status.isNotEmpty) {
        queryParams['status'] = status;
      }
      if (startDate != null && startDate.isNotEmpty) {
        queryParams['start_date'] = startDate;
      }
      if (endDate != null && endDate.isNotEmpty) {
        queryParams['end_date'] = endDate;
      }

      final response = await _apiClient.get(
        '/api/admin/invoices',
        queryParameters: queryParams,
      );

      return response.data as Map<String, dynamic>;
    } catch (e) {
      throw Exception('Không thể lấy danh sách hóa đơn từ máy chủ!');
    }
  }

  @override
  Future<Map<String, dynamic>> updateInvoiceStatus(int id, String status) async {
    try {
      final response = await _apiClient.put(
        '/api/admin/invoices/$id/status',
        data: {'status': status},
      );
      return response.data as Map<String, dynamic>;
    } catch (e) {
      throw Exception('Không thể cập nhật trạng thái hóa đơn!');
    }
  }
}
