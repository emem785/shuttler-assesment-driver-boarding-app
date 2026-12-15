import '../models/trip_events_models.dart';

abstract interface class SyncRemoteDataSource {

  Future<TripEventsResponse> postTripEvents(
    String tripId,
    TripEventsRequest body,
  );
}
