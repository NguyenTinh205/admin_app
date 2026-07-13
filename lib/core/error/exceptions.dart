// lib/core/error/exceptions.dart

/// Ngoại lệ xảy ra khi có lỗi từ phía Server API
class ServerException implements Exception {
  final String message;
  final int? statusCode;

  ServerException({required this.message, this.statusCode});

  @override
  String toString() => 'ServerException: $message (Status Code: $statusCode)';
}

/// Ngoại lệ xảy ra khi truy cập hoặc lưu trữ Local Cache gặp lỗi
class CacheException implements Exception {
  final String message;

  CacheException({required this.message});

  @override
  String toString() => 'CacheException: $message';
}

/// Ngoại lệ liên quan đến xác thực người dùng (hết hạn token, sai thông tin đăng nhập)
class AuthException implements Exception {
  final String message;

  AuthException({required this.message});

  @override
  String toString() => 'AuthException: $message';
}
