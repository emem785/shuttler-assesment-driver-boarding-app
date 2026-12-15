import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

import '../../models/trip_events_models.dart';
import '../sync_remote_datasource.dart';

part 'sync_remote_datasource_impl.g.dart';

@RestApi()
abstract class SyncRemoteDataSourceImpl implements SyncRemoteDataSource {
  factory SyncRemoteDataSourceImpl(Dio dio, {String? baseUrl}) =
      _SyncRemoteDataSourceImpl;

  @override
  @POST('/v1/driver/trips/{tripId}/events')
  Future<TripEventsResponse> postTripEvents(
    @Path('tripId') String tripId,
    @Body() TripEventsRequest body,
  );
}
