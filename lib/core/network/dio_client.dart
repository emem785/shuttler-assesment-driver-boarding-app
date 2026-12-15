import 'package:dio/dio.dart';

import 'error_interceptor.dart';

class DioClient {
  DioClient({BaseOptions? options, ErrorInterceptor? errorInterceptor})
    : dio = Dio(options) {
    dio.interceptors.add(errorInterceptor ?? ErrorInterceptor());
  }

  final Dio dio;
}
