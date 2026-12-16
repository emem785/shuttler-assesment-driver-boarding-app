import 'package:equatable/equatable.dart';

import '../../../../core/database/enums.dart';

class SyncEventEntity extends Equatable {
  const SyncEventEntity({
    required this.id,
    required this.eventId,
    required this.tripId,
    required this.bookingId,
    required this.type,
    required this.status,
    required this.occurredAt,
    this.passengerName,
    this.seat,
    this.lastError,
  });

  final int id;
  final String eventId;
  final String tripId;
  final String bookingId;
  final TripEventType type;
  final OutboxStatus status;
  final DateTime occurredAt;
  final String? passengerName;
  final String? seat;
  final String? lastError;

  bool get isBookingCancelled {
    return lastError == bookingCancelledReason;
  }

  String get who {
    final name = passengerName;
    if (name == null || name.isEmpty) {
      return bookingId;
    }
    final seatLabel = seat;
    if (seatLabel == null || seatLabel.isEmpty) {
      return name;
    }
    return '$name · $seatLabel';
  }

  @override
  List<Object?> get props {
    return [
      id,
      eventId,
      tripId,
      bookingId,
      type,
      status,
      occurredAt,
      passengerName,
      seat,
      lastError,
    ];
  }
}

class SyncSnapshot extends Equatable {
  const SyncSnapshot({
    required this.queue,
    required this.failed,
    this.acceptedCount = 0,
    this.lastSyncAt,
  });

  static const empty = SyncSnapshot(queue: [], failed: []);

  final List<SyncEventEntity> queue;
  final List<SyncEventEntity> failed;
  final int acceptedCount;
  final DateTime? lastSyncAt;

  int get pendingCount {
    return queue.length;
  }

  int get rejectedCount {
    return failed.length;
  }

  @override
  List<Object?> get props {
    return [queue, failed, acceptedCount, lastSyncAt];
  }
}
