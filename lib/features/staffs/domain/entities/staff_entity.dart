// lib/features/staffs/domain/entities/staff_entity.dart

class StaffEntity {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String role; // 'CASHIER' (Thu ngân), 'WIDGET_MANAGER' (Quản lý kho), 'SUPPORT' (CSKH), 'MANAGER' (Quản lý)
  final String status; // 'ACTIVE' (Đang hoạt động), 'LEAVE' (Nghỉ phép), 'BLOCKED' (Đã khóa)
  final String joinedDate;

  StaffEntity({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.role,
    required this.status,
    required this.joinedDate,
  });

  StaffEntity copyWith({
    String? id,
    String? name,
    String? email,
    String? phone,
    String? role,
    String? status,
    String? joinedDate,
  }) {
    return StaffEntity(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      role: role ?? this.role,
      status: status ?? this.status,
      joinedDate: joinedDate ?? this.joinedDate,
    );
  }
}
