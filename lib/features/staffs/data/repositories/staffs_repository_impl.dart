// lib/features/staffs/data/repositories/staffs_repository_impl.dart

import '../../domain/entities/staff_entity.dart';
import '../datasources/staffs_remote_data_source.dart';

abstract class StaffsRepository {
  Future<List<StaffEntity>> getEmployees();
  Future<StaffEntity> getEmployeeDetail(String id);
  Future<StaffEntity> updateEmployee(String id, {
    required String name,
    required String email,
    required String role,
    required bool isActive,
    String? password,
    int? branchId,
  });
  Future<StaffEntity> createEmployee({
    required String name,
    required String email,
    required String employeeCode,
    required String role,
    required String password,
    required int branchId,
  });
  Future<void> deleteEmployee(String id);
}

class StaffsRepositoryImpl implements StaffsRepository {
  final StaffsRemoteDataSource _remoteDataSource;

  StaffsRepositoryImpl(this._remoteDataSource);

  @override
  Future<List<StaffEntity>> getEmployees() async {
    final responseBody = await _remoteDataSource.getEmployees();
    final listData = responseBody['data'] as List<dynamic>;
    
    return listData.map((json) {
      final map = json as Map<String, dynamic>;
      
      // Chuyển đổi trạng thái từ is_active sang chuỗi Status phù hợp với UI
      final bool isActive = map['is_active'] as bool? ?? true;
      final String status = isActive ? 'ACTIVE' : 'BLOCKED';

      // Chuyển đổi format ngày
      String joinedDate = 'Chưa rõ';
      if (map['created_at'] != null) {
        try {
          joinedDate = DateTime.parse(map['created_at'] as String).toString().split(' ')[0];
        } catch (_) {}
      }

      return StaffEntity(
        id: (map['id'] ?? '').toString(),
        name: (map['full_name'] ?? 'Không tên').toString(),
        email: (map['email'] ?? '').toString(),
        phone: (map['employee_code'] ?? '').toString(), // Gán mã nhân viên thay thế SĐT nếu trống
        role: (map['role'] ?? 'SUPPORT').toString(),
        status: status,
        joinedDate: joinedDate,
      );
    }).toList();
  }

  @override
  Future<StaffEntity> getEmployeeDetail(String id) async {
    final responseBody = await _remoteDataSource.getEmployeeDetail(id);
    final map = responseBody['data'] as Map<String, dynamic>;

    final bool isActive = map['is_active'] as bool? ?? true;
    final String status = isActive ? 'ACTIVE' : 'BLOCKED';

    String joinedDate = 'Chưa rõ';
    if (map['created_at'] != null) {
      try {
        joinedDate = DateTime.parse(map['created_at'] as String).toString().split(' ')[0];
      } catch (_) {}
    }

    return StaffEntity(
      id: (map['id'] ?? '').toString(),
      name: (map['full_name'] ?? 'Không tên').toString(),
      email: (map['email'] ?? '').toString(),
      phone: (map['employee_code'] ?? '').toString(),
      role: (map['role'] ?? 'SUPPORT').toString(),
      status: status,
      joinedDate: joinedDate,
    );
  }

  @override
  Future<StaffEntity> updateEmployee(String id, {
    required String name,
    required String email,
    required String role,
    required bool isActive,
    String? password,
    int? branchId,
  }) async {
    final Map<String, dynamic> requestData = {
      'full_name': name,
      'email': email,
      'role': role,
      'is_active': isActive,
    };

    if (password != null && password.isNotEmpty) {
      requestData['password'] = password;
    }
    if (branchId != null) {
      requestData['branch_id'] = branchId;
    }

    // Ép kiểu ID sang dạng int theo đặc tả API path parameter (id * integer)
    final int intId = int.tryParse(id) ?? 0;

    final responseBody = await _remoteDataSource.updateEmployee(intId.toString(), requestData);
    final map = responseBody['data'] as Map<String, dynamic>;

    final bool updatedIsActive = map['is_active'] as bool? ?? true;
    final String status = updatedIsActive ? 'ACTIVE' : 'BLOCKED';

    return StaffEntity(
      id: (map['id'] ?? '').toString(),
      name: (map['full_name'] ?? 'Không tên').toString(),
      email: (map['email'] ?? '').toString(),
      phone: (map['employee_code'] ?? '').toString(),
      role: (map['role'] ?? 'SUPPORT').toString(),
      status: status,
      joinedDate: DateTime.now().toString().split(' ')[0], // fallback hoặc dùng ngày hiện tại
    );
  }

  @override
  Future<StaffEntity> createEmployee({
    required String name,
    required String email,
    required String employeeCode,
    required String role,
    required String password,
    required int branchId,
  }) async {
    final Map<String, dynamic> requestData = {
      'employee_code': employeeCode,
      'full_name': name,
      'email': email,
      'role': role,
      'password': password,
      'branch_id': branchId,
    };

    final responseBody = await _remoteDataSource.createEmployee(requestData);
    final map = responseBody['data'] as Map<String, dynamic>;

    final bool isActive = map['is_active'] as bool? ?? true;
    final String status = isActive ? 'ACTIVE' : 'BLOCKED';

    return StaffEntity(
      id: (map['id'] ?? '').toString(),
      name: (map['full_name'] ?? 'Không tên').toString(),
      email: (map['email'] ?? '').toString(),
      phone: (map['employee_code'] ?? '').toString(),
      role: (map['role'] ?? 'SUPPORT').toString(),
      status: status,
      joinedDate: DateTime.now().toString().split(' ')[0],
    );
  }

  @override
  Future<void> deleteEmployee(String id) async {
    final int intId = int.tryParse(id) ?? 0;
    await _remoteDataSource.deleteEmployee(intId.toString());
  }
}
