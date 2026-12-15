import 'package:dio/dio.dart';

import '../error/failures.dart';

class ErrorInterceptor extends Interceptor {
  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final failure = _mapException(err);
    handler.next(err.copyWith(error: failure));
  }

  Failure _mapException(DioException err) {
    return switch (err.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout ||
      DioExceptionType.transformTimeout => TimeoutFailure(err.message),
      DioExceptionType.connectionError => NetworkFailure(err.message),
      DioExceptionType.badResponse => _mapBadResponse(err),
      DioExceptionType.badCertificate ||
      DioExceptionType.cancel ||
      DioExceptionType.unknown => UnknownFailure(err.message),
    };
  }

  Failure _mapBadResponse(DioException err) {
    final statusCode = err.response?.statusCode;
    if (statusCode == 401 || statusCode == 403) {
      return UnauthorizedFailure(err.message);
    }
    return ServerFailure(statusCode: statusCode, message: err.message);
  }
}
