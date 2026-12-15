import '../../../../core/database/enums.dart';

class InvalidStatusChange implements Exception {
  const InvalidStatusChange(this.message);

  final String message;

  @override
  String toString() {
    return 'InvalidStatusChange: $message';
  }
}

abstract final class PassengerStatusRules {
  static const _allowed = {
    PassengerStatus.booked: {PassengerStatus.boarded, PassengerStatus.noShow},
    PassengerStatus.noShow: {PassengerStatus.boarded},
    PassengerStatus.boarded: {PassengerStatus.droppedOff},
    PassengerStatus.droppedOff: <PassengerStatus>{},
    PassengerStatus.cancelled: <PassengerStatus>{},
  };

  static bool canChange(PassengerStatus from, PassengerStatus to) {
    return _allowed[from]!.contains(to);
  }

  static TripEventType? eventFor(PassengerStatus status) {
    return switch (status) {
      PassengerStatus.boarded => TripEventType.boarded,
      PassengerStatus.noShow => TripEventType.noShow,
      PassengerStatus.booked ||
      PassengerStatus.droppedOff ||
      PassengerStatus.cancelled => null,
    };
  }
}
