import '../../../../core/database/enums.dart';
import '../../domain/entities/boarding_entity.dart';

abstract interface class BoardingLocalDataSource {
  Future<void> recordStatus({
    required String bookingId,
    required PassengerStatus status,
    required DateTime currentTime,
  });

  Future<BoardingLookupResult> lookupAndBoard({
    required String tripId,
    required String code,
  });
}
