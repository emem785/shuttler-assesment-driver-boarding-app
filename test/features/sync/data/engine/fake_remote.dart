import 'dart:async';

import 'package:dio/dio.dart';
import 'package:driver_boarding_app/core/error/failures.dart';
import 'package:driver_boarding_app/features/sync/data/datasources/sync_remote_datasource.dart';
import 'package:driver_boarding_app/features/sync/data/models/trip_events_models.dart';

typedef Responder =
    FutureOr<TripEventsResponse> Function(String tripId, TripEventsRequest body);

class FakeRemote implements SyncRemoteDataSource {
  FakeRemote([Responder? responder]) : responder = responder ?? acceptAll;

  Responder responder;
  final calls = <(String, TripEventsRequest)>[];

  static TripEventsResponse acceptAll(String _, TripEventsRequest body) =>
      TripEventsResponse(
        results: [
          for (final e in body.events)
            EventResultDto(eventId: e.eventId, outcome: EventOutcomeDto.accepted),
        ],
        manifestVersion: 1,
      );

  @override
  Future<TripEventsResponse> postTripEvents(
    String tripId,
    TripEventsRequest body,
  ) async {
    calls.add((tripId, body));
    return responder(tripId, body);
  }
}

DioException httpError(int status, {Map<String, List<String>>? headers}) {
  final options = RequestOptions(path: '/v1/driver/trips/t/events');
  return DioException(
    requestOptions: options,
    type: DioExceptionType.badResponse,
    response: Response(
      requestOptions: options,
      statusCode: status,
      headers: Headers.fromMap(headers ?? {}),
    ),
    error: status == 401 || status == 403
        ? const UnauthorizedFailure()
        : ServerFailure(statusCode: status),
  );
}

DioException networkError() {
  final options = RequestOptions(path: '/v1/driver/trips/t/events');
  return DioException(
    requestOptions: options,
    type: DioExceptionType.connectionError,
    error: const NetworkFailure(),
  );
}
