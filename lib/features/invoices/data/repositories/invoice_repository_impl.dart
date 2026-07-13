// lib/features/invoices/data/repositories/invoice_repository_impl.dart

import '../../domain/entities/invoice_entity.dart';
import '../../domain/repositories/invoice_repository.dart';
import '../datasources/invoice_remote_data_source.dart';

class InvoiceRepositoryImpl implements InvoiceRepository {
  final InvoiceRemoteDataSource _remoteDataSource;

  InvoiceRepositoryImpl(this._remoteDataSource);

  @override
  Future<InvoiceListResult> getInvoices({
    String? search,
    String? status,
    String? startDate,
    String? endDate,
    int page = 1,
    int limit = 10,
  }) async {
    final responseBody = await _remoteDataSource.getInvoices(
      search: search,
      status: status,
      startDate: startDate,
      endDate: endDate,
      page: page,
      limit: limit,
    );

    final dataJson = responseBody['data'] as Map<String, dynamic>? ?? {};
    final list = dataJson['invoices'] as List<dynamic>? ?? [];
    final invoices = list.map((item) => InvoiceEntity.fromJson(item as Map<String, dynamic>)).toList();
    
    final paginationJson = dataJson['pagination'] as Map<String, dynamic>? ?? {};
    final pagination = InvoicePagination.fromJson(paginationJson);

    return InvoiceListResult(invoices: invoices, pagination: pagination);
  }

  @override
  Future<InvoiceDetailEntity> getInvoiceDetail(int id) async {
    final responseBody = await _remoteDataSource.getInvoiceDetail(id);
    final dataJson = responseBody['data'] as Map<String, dynamic>? ?? {};
    return InvoiceDetailEntity.fromJson(dataJson);
  }

  @override
  Future<void> updateInvoiceStatus(int id, String status) async {
    await _remoteDataSource.updateInvoiceStatus(id, status);
  }
}
