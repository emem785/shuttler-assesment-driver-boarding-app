import '../../domain/repositories/debug_repository.dart';
import '../datasources/debug_local_datasource.dart';
import '../datasources/debug_remote_datasource.dart';

class DebugRepositoryImpl implements DebugRepository {
  const DebugRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
  });

  final DebugRemoteDataSource remoteDataSource;
  final DebugLocalDataSource localDataSource;

  @override
  bool get isOnline {
    return localDataSource.isOnline;
  }

  @override
  Future<void> setOnline(bool online) {
    return localDataSource.setOnline(online);
  }
}
