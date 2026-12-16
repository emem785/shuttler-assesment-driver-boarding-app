import 'package:dio/dio.dart';
import 'package:driver_boarding_app/core/error/failures.dart';
import 'package:flutter_test/flutter_test.dart';

DioException _dioException({Object? error, String? message}) {
  return DioException(
    requestOptions: RequestOptions(path: '/manifest'),
    error: error,
    message: message,
  );
}

void main() {
  test('returns a failure unchanged', () {
    const failure = TimeoutFailure('slow');

    expect(Failure.from(failure), same(failure));
  });

  test('unwraps the failure attached to a DioException', () {
    const failure = ServerFailure(statusCode: 500);

    expect(Failure.from(_dioException(error: failure)), same(failure));
  });

  test('keeps the message of a DioException without a failure', () {
    final failure = Failure.from(_dioException(message: 'broken'));

    expect(failure, isA<UnknownFailure>());
    expect(failure.message, 'broken');
  });

  test('maps any other error to an unknown failure without a message', () {
    final failure = Failure.from(StateError('bad payload'));

    expect(failure, isA<UnknownFailure>());
    expect(failure.message, isNull);
  });
}
