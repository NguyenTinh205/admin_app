// lib/features/auth/domain/repositories/auth_repository.dart

import '../../domain/entities/user_entity.dart';

abstract class AuthRepository {
  /// Đăng nhập và lưu trữ Token bảo mật.
  Future<UserEntity> login(String email, String password);

  /// Kiểm tra xem người dùng hiện tại có phiên đăng nhập hợp lệ không.
  Future<UserEntity?> checkAuthStatus();

  /// Đăng xuất và xóa mọi thông tin phiên làm việc.
  Future<void> logout();
}
