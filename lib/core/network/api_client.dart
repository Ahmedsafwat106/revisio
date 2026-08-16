import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';
import 'interceptors.dart';

@module
abstract class NetworkModule {
  @Named('refreshDio')
  @lazySingleton
  Dio get refreshDio {
    final dio = Dio();
    dio.options.baseUrl = 'http://revisio.runasp.net';
    dio.interceptors.add(PrettyDioLogger(requestHeader: true, requestBody: true, responseBody: true));
    return dio;
  }

  @lazySingleton
  Dio getApiClient(
    AuthInterceptor authInterceptor,
    TokenRefreshInterceptor tokenRefreshInterceptor,
    StatusCodeLoggerInterceptor statusCodeLoggerInterceptor,
  ) {
    final dio = Dio();
    dio.options.baseUrl = 'http://revisio.runasp.net';
    dio.interceptors.add(authInterceptor);
    dio.interceptors.add(tokenRefreshInterceptor);
    dio.interceptors.add(statusCodeLoggerInterceptor);
    dio.interceptors.add(PrettyDioLogger(requestHeader: true, requestBody: true, responseBody: true));
    return dio;
  }
}
