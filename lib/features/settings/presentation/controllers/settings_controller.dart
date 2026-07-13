// lib/features/settings/presentation/controllers/settings_controller.dart

import 'package:flutter/material.dart';
import '../../../../core/services/storage_service.dart';

class SettingsController extends ChangeNotifier {
  final StorageService _storageService;

  SettingsController(this._storageService);

  bool _isDarkMode = false;
  String _language = 'vi'; // 'vi' hoặc 'en'
  bool _emailNotifications = true;

  bool get isDarkMode => _isDarkMode;
  String get language => _language;
  bool get emailNotifications => _emailNotifications;

  /// Khởi tạo các giá trị cài đặt đã lưu
  Future<void> loadSettings() async {
    _isDarkMode = await _storageService.getThemeMode();
    notifyListeners();
  }

  /// Thay đổi Theme Mode (Sáng/Tối)
  Future<void> toggleThemeMode(bool value) async {
    _isDarkMode = value;
    await _storageService.saveThemeMode(value);
    notifyListeners();
  }

  /// Thay đổi ngôn ngữ hệ thống
  void setLanguage(String lang) {
    _language = lang;
    notifyListeners();
  }

  /// Thay đổi trạng thái nhận thông báo email
  void toggleEmailNotifications(bool value) {
    _emailNotifications = value;
    notifyListeners();
  }
}

