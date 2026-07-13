// lib/features/users/domain/entities/user_manage_entity.dart

class UserManageEntity {
  final String id;
  final String email;
  final String name;
  final String role; // 'ADMIN', 'STAFF', 'USER'
  final bool isActive;
  final String createdAt;

  UserManageEntity({
    required this.id,
    required this.email,
    required this.name,
    required this.role,
    required this.isActive,
    required this.createdAt,
  });

  UserManageEntity copyWith({
    String? id,
    String? email,
    String? name,
    String? role,
    bool? isActive,
    String? createdAt,
  }) {
    return UserManageEntity(
      id: id ?? this.id,
      email: email ?? this.email,
      name: name ?? this.name,
      role: role ?? this.role,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
