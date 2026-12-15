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
}
