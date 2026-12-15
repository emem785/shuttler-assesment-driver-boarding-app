
sealed class Failure implements Exception {
  const Failure([this.message]);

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
