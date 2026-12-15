import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../time/event_time.dart';
import 'app_database.dart';

class OutboxDraft {
  const OutboxDraft({
    required this.tripId,
    required this.bookingId,
    required this.type,
    required this.occurredAt,
  });

  final String tripId;
  final String bookingId;
  final TripEventType type;
  final DateTime occurredAt;
}

extension OutboxWriter on AppDatabase {
  Future<void> enqueueEvents(
    List<OutboxDraft> drafts, {
    DateTime? now,
    Uuid uuid = const Uuid(),
  }) {
    if (drafts.isEmpty) return Future.value();
    final createdAt = (now ?? DateTime.now()).toUtc();

    return transaction(() async {
      for (final draft in drafts) {

        await (delete(syncOutbox)..where(
              (t) =>
                  t.entityId.equals(draft.bookingId) &
                  t.status.equalsValue(OutboxStatus.pending) &
                  t.attempts.equals(0),
            ))
            .go();

        final eventId = uuid.v4();
        await into(syncOutbox).insert(
          SyncOutboxCompanion.insert(
            eventId: eventId,
            tripId: draft.tripId,
            entityId: draft.bookingId,
            type: draft.type,
            payloadJson: jsonEncode({
              'event_id': eventId,
              'type': draft.type.wireName,
              'booking_id': draft.bookingId,
              'occurred_at': formatWithOffset(draft.occurredAt),
            }),
            occurredAt: draft.occurredAt.toUtc(),
            createdAt: createdAt,
          ),
        );
      }
    });
  }
}
