import '../../domain/repositories/manifest_repository.dart';
import '../datasources/manifest_local_datasource.dart';
import '../datasources/manifest_remote_datasource.dart';

class ManifestRepositoryImpl implements ManifestRepository {
  const ManifestRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
  });

  final ManifestRemoteDataSource remoteDataSource;
  final ManifestLocalDataSource localDataSource;
}
