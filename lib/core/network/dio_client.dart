import 'package:dio/dio.dart';

class DioClient {
  DioClient({BaseOptions? options, required List<Interceptor> interceptors})
    : dio = Dio(options) {
    dio.interceptors.addAll(interceptors);
  }

  final Dio dio;
}
