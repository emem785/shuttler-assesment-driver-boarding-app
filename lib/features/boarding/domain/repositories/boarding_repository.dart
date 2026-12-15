import '../entities/boarding_entity.dart';

abstract interface class BoardingRepository {
  Future<BoardingLookupResult> boardByCode({
    required String tripId,
    required String code,
  });
}
