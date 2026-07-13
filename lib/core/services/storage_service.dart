// lib/core/services/storage_service.dart

import '../config/app_config.dart';
import '../storage/secure_storage_helper.dart';

class StorageService {
  final SecureStorageHelper _secureStorageHelper;

  StorageService(this._secureStorageHelper);

  /// Lưu trữ trạng thái Theme Mode
  Future<void> saveThemeMode(bool isDarkMode) async {
    await _secureStorageHelper.write(AppConfig.themeKey, isDarkMode.toString());
  }

  /// Đọc trạng thái Theme Mode
  Future<bool> getThemeMode() async {
    final mode = await _secureStorageHelper.read(AppConfig.themeKey);
    return mode == 'true'; // Mặc định là false (Light Mode) nếu chưa cài đặt
  }

  /// Xóa toàn bộ dữ liệu đăng nhập và cấu hình cá nhân
  Future<void> clearSession() async {
    await _secureStorageHelper.clearAll();
  }
}
