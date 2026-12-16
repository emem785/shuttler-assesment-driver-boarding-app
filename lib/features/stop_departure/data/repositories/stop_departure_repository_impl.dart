import '../../domain/entities/stop_departure_entity.dart';
import '../../domain/repositories/stop_departure_repository.dart';
import '../datasources/stop_departure_local_datasource.dart';
import '../datasources/stop_departure_remote_datasource.dart';

class StopDepartureRepositoryImpl implements StopDepartureRepository {
  const StopDepartureRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
  });

  final StopDepartureRemoteDataSource remoteDataSource;
  final StopDepartureLocalDataSource localDataSource;

  @override
  Future<StopDepartureEntity?> loadDeparture(String tripId) {
    return localDataSource.currentDeparture(tripId);
  }

  @override
  Future<int> leaveStop({
    required String tripId,
    required String stopId,
    required Set<String> noShowBookingIds,
  }) {
    return localDataSource.departStop(
      tripId: tripId,
      stopId: stopId,
      noShowBookingIds: noShowBookingIds,
    );
  }
}
