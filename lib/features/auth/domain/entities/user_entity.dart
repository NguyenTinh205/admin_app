// lib/features/auth/domain/entities/user_entity.dart

class UserEntity {
  final String id;
  final String email;
  final String name;
  final String role; // Ví dụ: 'SUPER_ADMIN', 'ADMIN', 'MODERATOR'
  final String? avatarUrl;

  const UserEntity({
    required this.id,
    required this.email,
    required this.name,
    required this.role,
    this.avatarUrl,
  });

  /// Kiểm tra xem người dùng có phải Super Admin không
  bool get isSuperAdmin => role == 'SUPER_ADMIN';

  /// Kiểm tra quyền ghi dữ liệu
  bool get hasWritePermission => role == 'SUPER_ADMIN' || role == 'ADMIN';
}
