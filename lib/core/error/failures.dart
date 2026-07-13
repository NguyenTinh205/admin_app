// lib/core/error/failures.dart

/// Lớp cơ sở đại diện cho các lỗi nghiệp vụ ở tầng Domain
abstract class Failure {
  final String message;

  const Failure(this.message);

  @override
  String toString() => message;
}

/// Lỗi xảy ra do Server API
class ServerFailure extends Failure {
  final int? statusCode;

  const ServerFailure(super.message, {this.statusCode});
}

/// Lỗi xảy ra do Local Cache / Database cục bộ
class CacheFailure extends Failure {
  const CacheFailure(super.message);
}

/// Lỗi mất kết nối internet hoặc không thể kết nối mạng
class NetworkFailure extends Failure {
  const NetworkFailure(super.message);
}

/// Lỗi xác thực hoặc không có quyền truy cập
class AuthFailure extends Failure {
  const AuthFailure(super.message);
}
