import 'package:equatable/equatable.dart';

class DepartureRiderEntity extends Equatable {
  const DepartureRiderEntity({
    required this.bookingId,
    required this.firstName,
    required this.seat,
  });

  final String bookingId;
  final String firstName;
  final String seat;

  @override
  List<Object?> get props {
    return [bookingId, firstName, seat];
  }
}

class StopDepartureEntity extends Equatable {
  const StopDepartureEntity({
    required this.stopId,
    required this.stopName,
    required this.boardedCount,
    required this.totalCount,
    required this.unboarded,
  });

  final String stopId;
  final String stopName;
  final int boardedCount;
  final int totalCount;
  final List<DepartureRiderEntity> unboarded;

  double get boardedProgress {
    if (totalCount == 0) {
      return 0;
    }
    return boardedCount / totalCount;
  }

  @override
  List<Object?> get props {
    return [stopId, stopName, boardedCount, totalCount, unboarded];
  }
}
