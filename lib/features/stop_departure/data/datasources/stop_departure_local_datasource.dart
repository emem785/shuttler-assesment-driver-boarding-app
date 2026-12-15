abstract interface class StopDepartureLocalDataSource {

  Future<int> departStop({required String tripId, required String stopId});
}
