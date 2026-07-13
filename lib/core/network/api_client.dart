// lib/core/network/api_client.dart

import 'package:dio/dio.dart';
import '../config/app_config.dart';
import '../error/exceptions.dart';
import '../storage/secure_storage_helper.dart';

class ApiClient {
  final Dio _dio;
  final SecureStorageHelper _storageHelper;

  ApiClient(this._dio, this._storageHelper) {
    _dio.options
      ..baseUrl = AppConfig.baseUrl
      ..connectTimeout = const Duration(milliseconds: AppConfig.connectTimeout)
      ..receiveTimeout = const Duration(milliseconds: AppConfig.receiveTimeout)
      ..headers = {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'ngrok-skip-browser-warning': 'true',
      };

    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          // Tự động đính kèm Token vào Header nếu tồn tại
          final token = await _storageHelper.getToken();
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          return handler.next(options);
        },
        onError: (DioException e, handler) {
          // Xử lý và chuyển đổi DioException thành ServerException
          String errorMessage = 'Đã xảy ra lỗi không xác định từ máy chủ.';
          if (e.response != null) {
            final data = e.response?.data;
            if (data is Map && data.containsKey('message')) {
              errorMessage = data['message'];
            } else {
              errorMessage = 'Lỗi hệ thống (${e.response?.statusCode}).';
            }
          } else if (e.type == DioExceptionType.connectionTimeout) {
            errorMessage = 'Kết nối tới máy chủ quá hạn (Timeout).';
          } else if (e.type == DioExceptionType.connectionError) {
            errorMessage = 'Không có kết nối mạng. Vui lòng kiểm tra lại.';
          }
          
          return handler.next(
            DioException(
              requestOptions: e.requestOptions,
              response: e.response,
              type: e.type,
              error: ServerException(
                message: errorMessage,
                statusCode: e.response?.statusCode,
              ),
            ),
          );
        },
      ),
    );
  }

  // Các phương thức HTTP cơ bản
  Future<Response> get(String path, {Map<String, dynamic>? queryParameters}) async {
    try {
      return await _dio.get(path, queryParameters: queryParameters);
    } on DioException catch (e) {
      throw e.error ?? ServerException(message: e.message ?? 'Lỗi kết nối');
    }
  }

  Future<Response> post(String path, {dynamic data, Map<String, dynamic>? queryParameters}) async {
    try {
      return await _dio.post(path, data: data, queryParameters: queryParameters);
    } on DioException catch (e) {
      throw e.error ?? ServerException(message: e.message ?? 'Lỗi kết nối');
    }
  }

  Future<Response> put(String path, {dynamic data, Map<String, dynamic>? queryParameters}) async {
    try {
      return await _dio.put(path, data: data, queryParameters: queryParameters);
    } on DioException catch (e) {
      throw e.error ?? ServerException(message: e.message ?? 'Lỗi kết nối');
    }
  }

  Future<Response> delete(String path, {dynamic data, Map<String, dynamic>? queryParameters}) async {
    try {
      return await _dio.delete(path, data: data, queryParameters: queryParameters);
    } on DioException catch (e) {
      throw e.error ?? ServerException(message: e.message ?? 'Lỗi kết nối');
    }
  }
}
