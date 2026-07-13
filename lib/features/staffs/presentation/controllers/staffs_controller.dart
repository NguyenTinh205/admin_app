// lib/features/staffs/presentation/controllers/staffs_controller.dart

import 'package:flutter/material.dart';
import '../../domain/entities/staff_entity.dart';
import '../../data/repositories/staffs_repository_impl.dart';

class StaffsController extends ChangeNotifier {
  final StaffsRepository _repository;
  bool _isLoading = false;
  List<StaffEntity> _staffs = [];
  String _searchQuery = '';
  String _roleFilter = 'ALL';

  String? _errorMessage;

  StaffsController(this._repository);

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String get searchQuery => _searchQuery;
  String get roleFilter => _roleFilter;

  List<StaffEntity> get filteredStaffs {
    return _staffs.where((staff) {
      final matchesSearch = staff.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          staff.email.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          staff.phone.toLowerCase().contains(_searchQuery.toLowerCase());
      
      final matchesRole = _roleFilter == 'ALL' || staff.role == _roleFilter;

      return matchesSearch && matchesRole;
    }).toList();
  }

  String generateNextEmployeeCode() {
    int maxNum = 0;
    String prefix = 'NV';
    final regExp = RegExp(r'^([A-Za-z]+)(\d+)$');
    
    for (final staff in _staffs) {
      final match = regExp.firstMatch(staff.phone.trim());
      if (match != null) {
        prefix = match.group(1) ?? 'NV';
        final numStr = match.group(2) ?? '0';
        final num = int.tryParse(numStr) ?? 0;
        if (num > maxNum) {
          maxNum = num;
        }
      }
    }
    
    final nextNum = maxNum + 1;
    return '$prefix${nextNum.toString().padLeft(3, '0')}';
  }

  /// Tải danh sách nhân viên từ API thực tế
  Future<void> loadStaffs() async {
    _isLoading = true;
    notifyListeners();

    try {
      _staffs = await _repository.getEmployees();
    } catch (e) {
      _staffs = [];
    }

    _isLoading = false;
    notifyListeners();
  }

  void searchStaffs(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void filterByRole(String role) {
    _roleFilter = role;
    notifyListeners();
  }

  /// CRUD - Thêm nhân viên
  Future<bool> createStaff(String name, String email, String phone, String role) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final newStaff = await _repository.createEmployee(
        name: name,
        email: email,
        employeeCode: phone,
        role: role,
        password: 'Password123!', // Mật khẩu mặc định mạnh
        branchId: 1, // Chi nhánh mặc định
      );
      _staffs.insert(0, newStaff);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// CRUD - Sửa nhân viên
  Future<bool> updateStaff(String id, {String? name, String? email, String? phone, String? role, String? status}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final bool isActive = status != 'BLOCKED';
      final updatedStaff = await _repository.updateEmployee(
        id,
        name: name ?? '',
        email: email ?? '',
        role: role ?? 'STAFF',
        isActive: isActive,
      );

      final index = _staffs.indexWhere((s) => s.id == id);
      if (index != -1) {
        _staffs[index] = updatedStaff;
      }
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// CRUD - Xóa nhân viên (gọi DELETE /api/admin/employees/{id})
  Future<bool> deleteStaff(String id) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _repository.deleteEmployee(id);
      _staffs.removeWhere((s) => s.id == id);
      // Làm mới list lọc
      filterByRole(_roleFilter);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Khóa/Mở khóa tài khoản nhân viên
  Future<void> toggleStaffStatus(String id) async {
    final index = _staffs.indexWhere((s) => s.id == id);
    if (index != -1) {
      final currentStatus = _staffs[index].status;
      final newStatus = currentStatus == 'BLOCKED' ? 'ACTIVE' : 'BLOCKED';
      await updateStaff(id, status: newStatus);
    }
  }
}
