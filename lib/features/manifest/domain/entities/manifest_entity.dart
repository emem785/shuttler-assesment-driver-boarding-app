import 'package:equatable/equatable.dart';

import '../../../../core/database/enums.dart';

enum ManifestStopState { done, current, upcoming }

class ManifestStopEntity extends Equatable {
  const ManifestStopEntity({
    required this.id,
    required this.name,
    required this.number,
    required this.state,
    required this.isLast,
    required this.boardedCount,
    required this.riderCount,
  });

  final String id;
  final String name;
  final int number;
  final ManifestStopState state;
  final bool isLast;
  final int boardedCount;
  final int riderCount;

  @override
  List<Object?> get props {
    return [id, name, number, state, isLast, boardedCount, riderCount];
  }
}

class ManifestRiderEntity extends Equatable {
  const ManifestRiderEntity({
    required this.bookingId,
    required this.firstName,
    required this.seat,
    required this.status,
  });

  final String bookingId;
  final String firstName;
  final String seat;
  final PassengerStatus status;

  bool get isCancelled {
    return status == PassengerStatus.cancelled;
  }

  bool get isBoarded {
    return status == PassengerStatus.boarded;
  }

  bool get isExpected {
    return status == PassengerStatus.booked;
  }

  @override
  List<Object?> get props {
    return [bookingId, firstName, seat, status];
  }
}

class ManifestEntity extends Equatable {
  const ManifestEntity({
    required this.tripId,
    required this.routeName,
    required this.version,
    required this.stops,
    required this.riders,
    required this.tripBoarded,
    required this.tripTotal,
    required this.pendingEvents,
    required this.cancelledAlertCount,
    required this.serverVersion,
  });

  final String tripId;
  final String routeName;
  final int version;
  final List<ManifestStopEntity> stops;
  final List<ManifestRiderEntity> riders;
  final int tripBoarded;
  final int tripTotal;
  final int pendingEvents;
  final int cancelledAlertCount;
  final int serverVersion;

  ManifestStopEntity? get currentStop {
    for (final stop in stops) {
      if (stop.state == ManifestStopState.current) {
        return stop;
      }
    }
    return null;
  }

  int get stopBoarded {
    return riders.where((r) => r.isBoarded).length;
  }

  int get stopTotal {
    return riders.where((r) => !r.isCancelled).length;
  }

  int get stillExpected {
    return riders.where((r) => r.isExpected).length;
  }

  @override
  List<Object?> get props {
    return [
      tripId,
      routeName,
      version,
      stops,
      riders,
      tripBoarded,
      tripTotal,
      pendingEvents,
      cancelledAlertCount,
      serverVersion,
    ];
  }
}

class ManifestUpdateSummary extends Equatable {
  const ManifestUpdateSummary({
    this.addedBookingIds = const {},
    this.cancelledCount = 0,
  });

  static const none = ManifestUpdateSummary();

  final Set<String> addedBookingIds;
  final int cancelledCount;

  ManifestUpdateSummary merge(ManifestUpdateSummary other) {
    return ManifestUpdateSummary(
      addedBookingIds: {...addedBookingIds, ...other.addedBookingIds},
      cancelledCount: cancelledCount + other.cancelledCount,
    );
  }

  int get addedCount {
    return addedBookingIds.length;
  }

  bool get hasChanges {
    return addedCount > 0 || cancelledCount > 0;
  }

  @override
  List<Object?> get props {
    return [addedBookingIds, cancelledCount];
  }
}
