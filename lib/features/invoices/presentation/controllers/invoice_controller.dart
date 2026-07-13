// lib/features/invoices/presentation/controllers/invoice_controller.dart

import 'package:flutter/material.dart';
import '../../domain/entities/invoice_entity.dart';
import '../../domain/repositories/invoice_repository.dart';

class InvoiceController extends ChangeNotifier {
  final InvoiceRepository _invoiceRepository;

  InvoiceController(this._invoiceRepository);

  bool _isLoading = false;
  String? _errorMessage;
  List<InvoiceEntity> _invoices = [];
  InvoicePagination _pagination = InvoicePagination.empty();

  // Filters state
  String _searchQuery = '';
  String? _selectedStatus;
  DateTime? _startDate;
  DateTime? _endDate;
  int _currentPage = 1;
  final int _limit = 10;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<InvoiceEntity> get invoices => _invoices;
  InvoicePagination get pagination => _pagination;

  String get searchQuery => _searchQuery;
  String? get selectedStatus => _selectedStatus;
  DateTime? get startDate => _startDate;
  DateTime? get endDate => _endDate;
  int get currentPage => _currentPage;

  void setSearchQuery(String query) {
    _searchQuery = query;
  }

  void setStatus(String? status) {
    _selectedStatus = status;
  }

  void setDateRange(DateTime? start, DateTime? end) {
    _startDate = start;
    _endDate = end;
  }

  void resetFilters() {
    _searchQuery = '';
    _selectedStatus = null;
    _startDate = null;
    _endDate = null;
    _currentPage = 1;
  }

  /// Tải danh sách hóa đơn theo bộ lọc hiện tại
  Future<void> loadInvoices({int page = 1}) async {
    _currentPage = page;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      String? startIso;
      String? endIso;

      if (_startDate != null) {
        startIso = "${_startDate!.year}-${_startDate!.month.toString().padLeft(2, '0')}-${_startDate!.day.toString().padLeft(2, '0')}";
      }
      if (_endDate != null) {
        endIso = "${_endDate!.year}-${_endDate!.month.toString().padLeft(2, '0')}-${_endDate!.day.toString().padLeft(2, '0')}";
      }

      final result = await _invoiceRepository.getInvoices(
        search: _searchQuery,
        status: _selectedStatus,
        startDate: startIso,
        endDate: endIso,
        page: _currentPage,
        limit: _limit,
      );

      _invoices = result.invoices;
      _pagination = result.pagination;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void nextPage() {
    if (_currentPage < _pagination.pages) {
      loadInvoices(page: _currentPage + 1);
    }
  }

  void prevPage() {
    if (_currentPage > 1) {
      loadInvoices(page: _currentPage - 1);
    }
  }

  // Detail invoice state
  InvoiceDetailEntity? _selectedInvoice;
  bool _isLoadingDetail = false;

  InvoiceDetailEntity? get selectedInvoice => _selectedInvoice;
  bool get isLoadingDetail => _isLoadingDetail;

  /// Tải chi tiết hóa đơn theo ID
  Future<void> loadInvoiceDetail(int id) async {
    _isLoadingDetail = true;
    _selectedInvoice = null;
    _errorMessage = null;
    notifyListeners();

    try {
      _selectedInvoice = await _invoiceRepository.getInvoiceDetail(id);
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
    } finally {
      _isLoadingDetail = false;
      notifyListeners();
    }
  }

  /// Cập nhật trạng thái hóa đơn
  Future<bool> updateInvoiceStatus(int id, String status) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _invoiceRepository.updateInvoiceStatus(id, status);
      // Load lại dữ liệu sau khi cập nhật thành công
      await loadInvoices(page: _currentPage);
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }
}
