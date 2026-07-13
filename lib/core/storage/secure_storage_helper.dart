// lib/core/storage/secure_storage_helper.dart

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../config/app_config.dart';

class SecureStorageHelper {
  final FlutterSecureStorage _storage;

  SecureStorageHelper(this._storage);

  /// Lưu trữ Token
  Future<void> saveToken(String token) async {
    await _storage.write(key: AppConfig.tokenKey, value: token);
  }

  /// Đọc Token
  Future<String?> getToken() async {
    return await _storage.read(key: AppConfig.tokenKey);
  }

  /// Lưu trữ Refresh Token
  Future<void> saveRefreshToken(String token) async {
    await _storage.write(key: AppConfig.refreshTokenKey, value: token);
  }

  /// Đọc Refresh Token
  Future<String?> getRefreshToken() async {
    return await _storage.read(key: AppConfig.refreshTokenKey);
  }

  /// Lưu thông tin cấu hình key-value bất kỳ
  Future<void> write(String key, String value) async {
    await _storage.write(key: key, value: value);
  }

  /// Đọc thông tin cấu hình key-value bất kỳ
  Future<String?> read(String key) async {
    return await _storage.read(key: key);
  }

  /// Xóa một khóa cụ thể
  Future<void> delete(String key) async {
    await _storage.delete(key: key);
  }

  /// Xóa toàn bộ dữ liệu lưu trữ (khi logout)
  Future<void> clearAll() async {
    await _storage.deleteAll();
  }
}
