import '../../domain/entities/boarding_code.dart';
import '../../domain/entities/boarding_entity.dart';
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

  @override
  Future<BoardingLookupResult> boardByCode({
    required String tripId,
    required String code,
  }) async {
    final scanned = BoardingCode.parse(code);
    if (scanned.isForAnotherTrip(tripId)) {
      return const WrongTripResult();
    }
    return localDataSource.lookupAndBoard(tripId: tripId, code: scanned.code);
  }
}
