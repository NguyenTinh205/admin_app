// lib/features/users/presentation/controllers/users_controller.dart

import 'package:flutter/material.dart';
import '../../domain/entities/user_manage_entity.dart';

class UsersController extends ChangeNotifier {
  bool _isLoading = false;
  List<UserManageEntity> _users = [];
  String _searchQuery = '';
  String _roleFilter = 'ALL';

  bool get isLoading => _isLoading;
  String get searchQuery => _searchQuery;
  String get roleFilter => _roleFilter;

  /// Lấy danh sách người dùng đã được lọc theo tìm kiếm và vai trò
  List<UserManageEntity> get filteredUsers {
    return _users.where((user) {
      final matchesSearch = user.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          user.email.toLowerCase().contains(_searchQuery.toLowerCase());
      
      final matchesRole = _roleFilter == 'ALL' || user.role == _roleFilter;

      return matchesSearch && matchesRole;
    }).toList();
  }

  /// Tải danh sách người dùng mẫu
  Future<void> loadUsers() async {
    _isLoading = true;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 600)); // Giả lập mạng

    _users = [
      UserManageEntity(id: '1', name: 'Nguyễn Văn A', email: 'vana@example.com', role: 'ADMIN', isActive: true, createdAt: '2026-01-15'),
      UserManageEntity(id: '2', name: 'Trần Thị B', email: 'thib@example.com', role: 'STAFF', isActive: true, createdAt: '2026-02-20'),
      UserManageEntity(id: '3', name: 'Phạm Văn C', email: 'vanc@example.com', role: 'USER', isActive: false, createdAt: '2026-03-05'),
      UserManageEntity(id: '4', name: 'Lê Hoàng D', email: 'hoangd@example.com', role: 'STAFF', isActive: true, createdAt: '2026-04-12'),
      UserManageEntity(id: '5', name: 'Đỗ Minh E', email: 'minhe@example.com', role: 'USER', isActive: true, createdAt: '2026-05-18'),
    ];

    _isLoading = false;
    notifyListeners();
  }

  /// Tìm kiếm người dùng
  void searchUsers(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  /// Lọc theo phân quyền
  void filterByRole(String role) {
    _roleFilter = role;
    notifyListeners();
  }

  /// Thêm người dùng mới
  Future<void> createUser(String name, String email, String role) async {
    _isLoading = true;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 500));

    final newUser = UserManageEntity(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: name,
      email: email,
      role: role,
      isActive: true,
      createdAt: DateTime.now().toString().split(' ')[0],
    );

    _users.insert(0, newUser);
    _isLoading = false;
    notifyListeners();
  }

  /// Cập nhật thông tin người dùng
  Future<void> updateUser(String id, {String? name, String? email, String? role, bool? isActive}) async {
    _isLoading = true;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 500));

    final index = _users.indexWhere((user) => user.id == id);
    if (index != -1) {
      _users[index] = _users[index].copyWith(
        name: name,
        email: email,
        role: role,
        isActive: isActive,
      );
    }

    _isLoading = false;
    notifyListeners();
  }

  /// Xóa người dùng
  Future<void> deleteUser(String id) async {
    _isLoading = true;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 500));

    _users.removeWhere((user) => user.id == id);
    _isLoading = false;
    notifyListeners();
  }
}
