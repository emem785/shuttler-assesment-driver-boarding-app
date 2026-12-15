import '../../../../core/database/app_database.dart';

abstract interface class ManifestLocalDataSource {

  Future<void> replaceManifest({
    required String tripId,
    required int version,
    required List<RouteStop> stops,
    required List<Passenger> passengers,
  });

  Stream<List<Passenger>> watchPassengers(String tripId);
  Stream<List<RouteStop>> watchStops(String tripId);
  Future<int> manifestVersion(String tripId);
}
