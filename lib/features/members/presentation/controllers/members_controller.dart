// lib/features/members/presentation/controllers/members_controller.dart

import 'package:flutter/material.dart';
import '../../domain/entities/member_entity.dart';
import '../../domain/repositories/members_repository.dart';

class MembersController extends ChangeNotifier {
  final MembersRepository _membersRepository;

  MembersController(this._membersRepository);

  bool _isLoading = false;
  String? _errorMessage;
  List<MemberEntity> _members = [];
  String _searchQuery = '';
  String _levelFilter = 'ALL';
  String _statusFilter = 'ALL'; // 'ALL', 'ACTIVE', 'INACTIVE'

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String get searchQuery => _searchQuery;
  String get levelFilter => _levelFilter;
  String get statusFilter => _statusFilter;

  List<MemberEntity> get filteredMembers {
    return _members.where((member) {
      final matchesSearch =
          member.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          member.email.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          member.phone.contains(_searchQuery);

      final matchesLevel =
          _levelFilter == 'ALL' || member.memberLevel == _levelFilter;

      final matchesStatus = _statusFilter == 'ALL' ||
          (_statusFilter == 'ACTIVE' && member.isActive) ||
          (_statusFilter == 'INACTIVE' && !member.isActive);

      return matchesSearch && matchesLevel && matchesStatus;
    }).toList();
  }

  /// Tải danh sách thành viên từ API
  Future<void> loadMembers() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // Gọi API lấy danh sách tối đa 100 khách hàng để thực hiện tìm kiếm/lọc cục bộ mượt mà
      _members = await _membersRepository.getCustomers(limit: 100);
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void searchMembers(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void filterByLevel(String level) {
    _levelFilter = level;
    notifyListeners();
  }

  void filterByStatus(String status) {
    _statusFilter = status;
    notifyListeners();
  }

  /// Tải thông tin chi tiết một khách hàng bao gồm hóa đơn
  Future<MemberEntity?> loadCustomerDetail(String id) async {
    try {
      return await _membersRepository.getCustomerDetail(id);
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      notifyListeners();
      return null;
    }
  }

  int _getTierId(String level) {
    switch (level.trim().toLowerCase()) {
      case 'gold':
      case 'vàng':
        return 2;
      case 'platinum':
      case 'bạch kim':
        return 3;
      case 'diamond':
      case 'kim cương':
        return 4;
      case 'silver':
      case 'bạc':
      default:
        return 1;
    }
  }

  /// CRUD - Cập nhật thông tin thành viên qua API PUT
  Future<bool> updateMember(
    String id, {
    String? name,
    String? email,
    String? phone,
    bool? isActive,
    String? level,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final index = _members.indexWhere((m) => m.id == id);
      if (index == -1) {
        throw Exception("Thành viên không tồn tại trong danh sách cục bộ!");
      }
      final existing = _members[index];

      // Đảm bảo định dạng ngày sinh chuẩn YYYY-MM-DD
      String dob = existing.dateOfBirth;
      if (dob.contains('/')) {
        final parts = dob.split('/');
        if (parts.length == 3) {
          dob = '${parts[2]}-${parts[1].padLeft(2, '0')}-${parts[0].padLeft(2, '0')}';
        }
      }
      if (dob.isEmpty) {
        dob = "2000-05-20";
      }

      final payload = {
        "phone_number": phone ?? existing.phone,
        "full_name": name ?? existing.name,
        "email": email ?? existing.email,
        "gender": existing.gender.isEmpty ? "MALE" : existing.gender,
        "date_of_birth": dob,
        "tier_id": _getTierId(level ?? existing.memberLevel),
        "current_points": existing.totalPoints,
        "total_accumulated_points": existing.totalAccumulatedPoints,
        "is_active": isActive ?? existing.isActive,
      };

      await _membersRepository.updateCustomer(id, payload);
      await loadMembers(); // Tải lại danh sách mới nhất
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// CRUD - Xóa/Vô hiệu hóa thành viên qua API DELETE
  Future<bool> deleteMember(String id) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _membersRepository.deleteCustomer(id);
      await loadMembers(); // Tải lại danh sách mới nhất
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Giao dịch điểm - Cộng hoặc trừ điểm thưởng (Cập nhật tạm local)
  Future<void> adjustPoints(String id, int amount, String description) async {
    _isLoading = true;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 300));

    final index = _members.indexWhere((m) => m.id == id);
    if (index != -1) {
      final currentMember = _members[index];
      final newPoints = currentMember.totalPoints + amount;

      // Tự động phân cấp hạng thành viên dựa trên điểm tích lũy
      String newLevel = 'Bạc';
      if (newPoints >= 2000) {
        newLevel = 'Kim Cương';
      } else if (newPoints >= 1000) {
        newLevel = 'Vàng';
      }

      final updatedHistory =
          List<MemberPointHistory>.from(currentMember.pointHistory)..insert(
            0,
            MemberPointHistory(
              id: 'h-${DateTime.now().millisecondsSinceEpoch}',
              date: DateTime.now().toString().split(' ')[0],
              description: description,
              pointsChanged: amount,
            ),
          );

      _members[index] = currentMember.copyWith(
        totalPoints: newPoints < 0 ? 0 : newPoints,
        memberLevel: newLevel,
        pointHistory: updatedHistory,
      );
    }

    _isLoading = false;
    notifyListeners();
  }
}
