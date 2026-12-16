import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:driver_boarding_app/core/error/failures.dart';
import 'package:driver_boarding_app/core/network/error_interceptor.dart';
import 'package:driver_boarding_app/core/network/events_mock_interceptor.dart';
import 'package:driver_boarding_app/features/sync/data/models/trip_events_models.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeMockInterceptor extends Interceptor {
  _FakeMockInterceptor(this.body, {this.statusCode = 200});

  final Map<String, dynamic> body;
  final int statusCode;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final response = Response<dynamic>(
      requestOptions: options,
      statusCode: statusCode,
      data: body,
    );
    if (statusCode < 300) {
      handler.resolve(response);
      return;
    }
    handler.reject(
      DioException(
        requestOptions: options,
        response: response,
        type: DioExceptionType.badResponse,
      ),
    );
  }
}

Map<String, dynamic> _fixture(String path) {
  return jsonDecode(File('mock_response/$path').readAsStringSync())
      as Map<String, dynamic>;
}

Dio _dio(Map<String, dynamic> body, {int statusCode = 200}) {
  return Dio()
    ..interceptors.add(
      EventsMockInterceptor(
        _FakeMockInterceptor(body, statusCode: statusCode),
      ),
    )
    ..interceptors.add(ErrorInterceptor());
}

Future<Map<String, dynamic>> _post(
  Dio dio, {
  String path = '/v1/driver/trips/trip-1/events',
  List<String> eventIds = const ['event-a', 'event-b'],
}) async {
  final response = await dio.post<Map<String, dynamic>>(
    path,
    data: {
      'device_id': 'device-1',
      'events': [
        for (final id in eventIds) {'event_id': id},
      ],
    },
  );
  return response.data!;
}

void main() {
  test('answers every sent event with its own event_id', () async {
    final body = await _post(_dio(_fixture('events/accepted.json')));

    expect(body['results'], [
      {'event_id': 'event-a', 'outcome': 'accepted'},
      {'event_id': 'event-b', 'outcome': 'accepted'},
    ]);
    expect(body['manifest_version'], 8);
  });

  test('returns a body the response model can parse', () async {
    final body = await _post(_dio(_fixture('events/accepted.json')));

    final parsed = TripEventsResponse.fromJson(body);

    expect(parsed.results.map((r) => r.eventId), ['event-a', 'event-b']);
  });

  test('keeps the chosen outcome and reason for every event', () async {
    final body = await _post(
      _dio(_fixture('events/rejected_booking_cancelled.json')),
    );

    expect(body['results'], [
      {
        'event_id': 'event-a',
        'outcome': 'rejected',
        'reason': 'booking_cancelled',
      },
      {
        'event_id': 'event-b',
        'outcome': 'rejected',
        'reason': 'booking_cancelled',
      },
    ]);
  });

  test('leaves a body that already names a sent event untouched', () async {
    final edited = {
      'results': [
        {'event_id': 'event-b', 'outcome': 'duplicate'},
      ],
    };

    final body = await _post(_dio(edited));

    expect(body, edited);
  });

  test('leaves other endpoints untouched', () async {
    final fixture = _fixture('events/accepted.json');

    final body = await _post(
      _dio(fixture),
      path: '/v1/driver/trips/trip-1/manifest',
    );

    expect(body, fixture);
  });

  test('lets the error interceptor classify a mocked server error', () async {
    final dio = _dio(_fixture('_common/error_500.json'), statusCode: 500);

    await expectLater(
      _post(dio),
      throwsA(
        isA<DioException>().having(
          (e) => Failure.from(e),
          'failure',
          isA<ServerFailure>().having((f) => f.statusCode, 'statusCode', 500),
        ),
      ),
    );
  });
}
