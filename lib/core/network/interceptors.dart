import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import '../services/secure_storage_service.dart';

@injectable
class AuthInterceptor extends Interceptor {
  final SecureStorageService _secureStorage;

  AuthInterceptor(this._secureStorage);

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    final token = await _secureStorage.getAccessToken();
    if (token != null && !options.path.contains('/api/auth/')) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    super.onRequest(options, handler);
  }
}

@injectable
class TokenRefreshInterceptor extends Interceptor {
  final SecureStorageService _secureStorage;
  final Dio _dio;

  TokenRefreshInterceptor(this._secureStorage, @Named('refreshDio') this._dio);

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    if (err.response?.statusCode == 401 && !err.requestOptions.path.contains('/api/auth/')) {
      final refreshToken = await _secureStorage.getRefreshToken();
      if (refreshToken != null) {
        try {
          final response = await _dio.post(
            '/api/auth/generate-access-token',
            data: {'token': refreshToken},
          );
          if (response.statusCode == 200 && response.data != null && response.data['data'] != null) {
            final newAccessToken = response.data['data']['token'];
            final newRefreshToken = response.data['data']['refreshToken'];
            await _secureStorage.saveAccessToken(newAccessToken);
            await _secureStorage.saveRefreshToken(newRefreshToken);

            final options = err.requestOptions;
            options.headers['Authorization'] = 'Bearer $newAccessToken';
            
            final cloneReq = await _dio.request(
              options.path,
              options: Options(
                method: options.method,
                headers: options.headers,
              ),
              data: options.data,
              queryParameters: options.queryParameters,
            );
            return handler.resolve(cloneReq);
          }
        } catch (e) {
          await _secureStorage.deleteTokens();
          // Optionally broadcast logout
        }
      } else {
        await _secureStorage.deleteTokens();
      }
    }
    return super.onError(err, handler);
  }
}

@injectable
class StatusCodeLoggerInterceptor extends Interceptor {
  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    final method = response.requestOptions.method;
    final path = response.requestOptions.path;
    final statusCode = response.statusCode;
    
    if (statusCode != null && statusCode >= 200 && statusCode < 300) {
      debugPrint('✅ [$statusCode] $method $path');
    } else {
      debugPrint('⚠️ [$statusCode] $method $path');
    }
    super.onResponse(response, handler);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final method = err.requestOptions.method;
    final path = err.requestOptions.path;
    final statusCode = err.response?.statusCode;
    debugPrint('❌ [$statusCode] $method $path');
    super.onError(err, handler);
  }
}
