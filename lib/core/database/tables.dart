import 'package:drift/drift.dart';

import 'enums.dart';

class RouteStops extends Table {
  TextColumn get id {
    return text()();
  }

  TextColumn get tripId {
    return text()();
  }

  TextColumn get name {
    return text()();
  }

  IntColumn get sequenceOrder {
    return integer()();
  }

  @override
  Set<Column<Object>> get primaryKey {
    return {id};
  }
}

class Passengers extends Table {
  TextColumn get bookingId {
    return text()();
  }

  TextColumn get tripId {
    return text()();
  }

  TextColumn get pickupStopId {
    return text()();
  }

  TextColumn get fullName {
    return text()();
  }

  TextColumn get seat {
    return text().withDefault(const Constant(''))();
  }

  TextColumn get boardingCode {
    return text().withDefault(const Constant(''))();
  }

  TextColumn get status {
    return textEnum<PassengerStatus>()();
  }

  TextColumn get syncStatus {
    return textEnum<PassengerSyncStatus>()
        .withDefault(Constant(PassengerSyncStatus.synced.name))();
  }

  TextColumn get rejectionReason {
    return text().nullable()();
  }

  DateTimeColumn get updatedAt {
    return dateTime()();
  }

  @override
  Set<Column<Object>> get primaryKey {
    return {bookingId};
  }
}

class TripMeta extends Table {
  TextColumn get tripId {
    return text()();
  }

  IntColumn get manifestVersion {
    return integer().withDefault(const Constant(0))();
  }

  TextColumn get routeName {
    return text().withDefault(const Constant(''))();
  }

  @override
  Set<Column<Object>> get primaryKey {
    return {tripId};
  }
}

class KeyValues extends Table {
  TextColumn get key {
    return text()();
  }

  TextColumn get value {
    return text()();
  }

  @override
  Set<Column<Object>> get primaryKey {
    return {key};
  }
}

@TableIndex(name: 'idx_outbox_status_retry', columns: {#status, #nextRetryAt})
@TableIndex(name: 'idx_outbox_entity', columns: {#entityId})
class SyncOutbox extends Table {
  IntColumn get id {
    return integer().autoIncrement()();
  }

  TextColumn get eventId {
    return text().unique()();
  }

  TextColumn get tripId {
    return text()();
  }

  TextColumn get entityId {
    return text()();
  }

  TextColumn get type {
    return textEnum<TripEventType>()();
  }

  TextColumn get payloadJson {
    return text()();
  }

  DateTimeColumn get occurredAt {
    return dateTime()();
  }

  TextColumn get status {
    return textEnum<OutboxStatus>()
        .withDefault(Constant(OutboxStatus.pending.name))();
  }

  IntColumn get attempts {
    return integer().withDefault(const Constant(0))();
  }

  DateTimeColumn get nextRetryAt {
    return dateTime().nullable()();
  }

  TextColumn get lastError {
    return text().nullable()();
  }

  DateTimeColumn get createdAt {
    return dateTime()();
  }
}
