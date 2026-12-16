import '../../domain/entities/stop_departure_entity.dart';

abstract interface class StopDepartureLocalDataSource {
  Future<StopDepartureEntity?> currentDeparture(String tripId);

  Future<int> departStop({
    required String tripId,
    required String stopId,
    required Set<String> noShowBookingIds,
  });
}
