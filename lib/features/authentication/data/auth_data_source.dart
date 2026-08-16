import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import '../../../core/network/api_response.dart';

@lazySingleton
class AuthDataSource {
  final Dio _dio;

  AuthDataSource(this._dio);

  Future<ApiResponse<dynamic>> register({
    required String fullName,
    required String email,
    required String password,
    required String userRole,
  }) async {
    final response = await _dio.post('/api/auth/register', data: {
      "fullName": fullName,
      "Email": email,
      "password": password,
      "UserRole": userRole,
    });
    return ApiResponse.fromJson(response.data, (json) => json);
  }

  Future<ApiResponse<dynamic>> resendConfirmEmail(String email) async {
    final response = await _dio.get('/api/auth/resend-confirm-email', queryParameters: {'email': email});
    return ApiResponse.fromJson(response.data, (json) => json);
  }

  Future<ApiResponse<Map<String, dynamic>>> login(String email, String password) async {
    final response = await _dio.post('/api/auth/login', data: {
      "Email": email,
      "password": password,
    });
    return ApiResponse.fromJson(response.data, (json) {
      if (json is Map<String, dynamic> && json.containsKey('data')) {
        return json['data'] as Map<String, dynamic>;
      }
      return json as Map<String, dynamic>;
    });
  }

  Future<ApiResponse<dynamic>> forgetPassword(String email, String clientUrl) async {
    final response = await _dio.post('/api/auth/forget-password', data: {
      "email": email,
      "clientUrl": clientUrl,
    });
    return ApiResponse.fromJson(response.data, (json) => json);
  }

  Future<ApiResponse<dynamic>> resetPassword(String email, String token, String newpassword) async {
    final response = await _dio.post('/api/auth/reset-password', data: {
      "email": email,
      "token": token,
      "newpassword": newpassword,
    });
    return ApiResponse.fromJson(response.data, (json) => json);
  }

  Future<ApiResponse<Map<String, dynamic>>> generateAccessToken(String refreshToken) async {
    final response = await _dio.post('/api/auth/generate-access-token', data: {
      "token": refreshToken,
    });
    return ApiResponse.fromJson(response.data, (json) {
      if (json is Map<String, dynamic> && json.containsKey('data')) {
        return json['data'] as Map<String, dynamic>;
      }
      return json as Map<String, dynamic>;
    });
  }
}
