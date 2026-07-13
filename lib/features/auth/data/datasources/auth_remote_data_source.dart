// lib/features/auth/data/datasources/auth_remote_data_source.dart

import '../../../../core/network/api_client.dart';



abstract class AuthRemoteDataSource {
  /// Đăng nhập bằng email và mật khẩu. Trả về Map chứa 'token' và thông tin 'user'.
  Future<Map<String, dynamic>> login(String email, String password);
  
  /// Đăng xuất tài khoản
  Future<void> logout();
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final ApiClient _apiClient;

  AuthRemoteDataSourceImpl(this._apiClient);

  @override
  Future<Map<String, dynamic>> login(String email, String password) async {
    // Gọi API thực tế
    try {
      final response = await _apiClient.post(
        '/api/employee/login',
        data: {
          'identifier': email,
          'password': password,
        },
      );
      return response.data as Map<String, dynamic>;
    } catch (e) {
      throw Exception('Sai tài khoản hoặc mật khẩu đăng nhập!');
    }
  }

  @override
  Future<void> logout() async {
    try {
      await _apiClient.post('/api/employee/logout');
    } catch (_) {
      
    }
  }
}
