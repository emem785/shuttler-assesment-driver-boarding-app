import '../../../../core/database/enums.dart';

abstract interface class BoardingLocalDataSource {

  Future<void> recordStatus({
    required String bookingId,
    required PassengerStatus status,
  });
}
