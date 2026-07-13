// lib/features/invoices/domain/repositories/invoice_repository.dart

import '../entities/invoice_entity.dart';

abstract class InvoiceRepository {
  Future<InvoiceListResult> getInvoices({
    String? search,
    String? status,
    String? startDate,
    String? endDate,
    int page = 1,
    int limit = 10,
  });

  Future<InvoiceDetailEntity> getInvoiceDetail(int id);
  Future<void> updateInvoiceStatus(int id, String status);
}
