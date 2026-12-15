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
    required this.attempts,
    required this.occurredAt,
    this.nextRetryAt,
    this.lastError,
  });

  final int id;
  final String eventId;
  final String tripId;
  final String bookingId;
  final TripEventType type;
  final OutboxStatus status;
  final int attempts;
  final DateTime occurredAt;
  final DateTime? nextRetryAt;

  final String? lastError;

  @override
  List<Object?> get props {
    return [
      id,
      eventId,
      tripId,
      bookingId,
      type,
      status,
      attempts,
      occurredAt,
      nextRetryAt,
      lastError,
    ];
  }
}

class SyncSnapshot extends Equatable {
  const SyncSnapshot({required this.queue, required this.failed});

  static const empty = SyncSnapshot(queue: [], failed: []);

  final List<SyncEventEntity> queue;

  final List<SyncEventEntity> failed;

  int get pendingCount {
    return queue.where((e) => e.status == OutboxStatus.pending).length;
  }

  int get inFlightCount {
    return queue.where((e) => e.status == OutboxStatus.inFlight).length;
  }

  DateTime? get nextRetryAt {
    DateTime? earliest;
    for (final e in queue) {
      final at = e.nextRetryAt;
      if (at != null && (earliest == null || at.isBefore(earliest))) {
        earliest = at;
      }
    }
    return earliest;
  }

  @override
  List<Object?> get props {
    return [queue, failed];
  }
}
