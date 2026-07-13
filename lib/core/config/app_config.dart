// lib/core/config/app_config.dart

class AppConfig {
  AppConfig._();

  // URL API của hệ thống (Ví dụ kết nối tới backend Node.js/Spring Boot...)
  static const String baseUrl = 'https://nonoily-overinfluential-deegan.ngrok-free.dev';
//https://nonoily-overinfluential-deegan.ngrok-free.dev/
//https://api-datn-3a5s.onrender.com
  // Thiết lập thời gian timeout kết nối mạng (milliseconds)
  static const int connectTimeout = 15000;
  static const int receiveTimeout = 15000;

  // Khóa lưu trữ cục bộ bảo mật
  static const String tokenKey = 'admin_auth_token';
  static const String refreshTokenKey = 'admin_refresh_token';
  static const String userKey = 'admin_user_profile';
  static const String themeKey = 'admin_theme_mode';
}
