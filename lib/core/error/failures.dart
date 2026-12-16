import 'package:dio/dio.dart';

sealed class Failure implements Exception {
  const Failure([this.message]);

  factory Failure.from(Object error) {
    return switch (error) {
      final Failure failure => failure,
      DioException(error: final Failure failure) => failure,
      DioException(:final message) => UnknownFailure(message),
      _ => const UnknownFailure(),
    };
  }

  final String? message;
}

final class NetworkFailure extends Failure {
  const NetworkFailure([super.message]);
}

final class TimeoutFailure extends Failure {
  const TimeoutFailure([super.message]);
}

final class ServerFailure extends Failure {
  const ServerFailure({this.statusCode, String? message}) : super(message);

  final int? statusCode;
}

final class UnauthorizedFailure extends Failure {
  const UnauthorizedFailure([super.message]);
}

final class UnknownFailure extends Failure {
  const UnknownFailure([super.message]);
}
