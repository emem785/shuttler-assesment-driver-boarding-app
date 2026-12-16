import '../../../../core/database/app_database.dart';

abstract interface class ManifestLocalDataSource {
  Future<void> replaceManifest({
    required String tripId,
    required int version,
    required String routeName,
    required List<RouteStop> stops,
    required List<Passenger> passengers,
  });

  Stream<List<Passenger>> watchPassengers(String tripId);
  Stream<List<RouteStop>> watchStops(String tripId);
  Future<int> manifestVersion(String tripId);

  Stream<void> watchChanges();
  Future<List<RouteStop>> stops(String tripId);
  Future<List<Passenger>> passengers(String tripId);
  Future<TripMetaData?> tripMeta(String tripId);
  Future<String?> currentStopId(String tripId);
  Future<int> openEventCount(String tripId);
  Future<int> cancelledAlertCount(String tripId);
  Future<int> serverVersion(String tripId);
}
