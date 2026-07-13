// lib/features/auth/data/repositories/auth_repository_impl.dart

import 'dart:convert';
import '../../../../core/config/app_config.dart';
import '../../../../core/storage/secure_storage_helper.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_data_source.dart';
import '../models/user_model.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource _remoteDataSource;
  final SecureStorageHelper _storageHelper;

  AuthRepositoryImpl(this._remoteDataSource, this._storageHelper);

  @override
  Future<UserEntity> login(String email, String password) async {
    try {
      final responseBody = await _remoteDataSource.login(email, password);
      
      // Trích xuất cấu trúc dữ liệu mới
      final apiData = responseBody['data'] as Map<String, dynamic>;
      final token = apiData['access_token'] as String;
      final employeeJson = apiData['employee'] as Map<String, dynamic>;
      
      final userModel = UserModel.fromJson(employeeJson);

      // Lưu Token và User Info vào Secure Storage
      await _storageHelper.saveToken(token);
      await _storageHelper.write(AppConfig.userKey, jsonEncode(userModel.toJson()));

      return userModel;
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<UserEntity?> checkAuthStatus() async {
    try {
      final token = await _storageHelper.getToken();
      final userJsonStr = await _storageHelper.read(AppConfig.userKey);

      if (token != null && token.isNotEmpty && userJsonStr != null) {
        final userMap = jsonDecode(userJsonStr) as Map<String, dynamic>;
        return UserModel.fromJson(userMap);
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> logout() async {
    try {
      await _remoteDataSource.logout();
    } catch (_) {}
    await _storageHelper.clearAll();
  }
}
