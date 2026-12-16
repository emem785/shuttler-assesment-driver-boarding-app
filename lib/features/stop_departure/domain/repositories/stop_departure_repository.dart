import '../entities/stop_departure_entity.dart';

abstract interface class StopDepartureRepository {
  Future<StopDepartureEntity?> loadDeparture(String tripId);

  Future<int> leaveStop({
    required String tripId,
    required String stopId,
    required Set<String> noShowBookingIds,
  });
}
