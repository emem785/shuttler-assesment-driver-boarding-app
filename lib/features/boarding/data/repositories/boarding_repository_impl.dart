import '../../domain/repositories/boarding_repository.dart';
import '../datasources/boarding_local_datasource.dart';
import '../datasources/boarding_remote_datasource.dart';

class BoardingRepositoryImpl implements BoardingRepository {
  const BoardingRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
  });

  final BoardingRemoteDataSource remoteDataSource;
  final BoardingLocalDataSource localDataSource;
}
