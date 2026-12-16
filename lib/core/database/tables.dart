import 'package:drift/drift.dart';

import 'enums.dart';

class RouteStops extends Table {
  TextColumn get id => text()();

  TextColumn get tripId => text()();

  TextColumn get name => text()();

  IntColumn get sequenceOrder => integer()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class Passengers extends Table {
  TextColumn get bookingId => text()();

  TextColumn get tripId => text()();

  TextColumn get pickupStopId => text()();

  TextColumn get fullName => text()();

  TextColumn get seat => text().withDefault(const Constant(''))();

  TextColumn get boardingCode => text().withDefault(const Constant(''))();

  TextColumn get status => textEnum<PassengerStatus>()();

  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {bookingId};
}

class TripMeta extends Table {
  TextColumn get tripId => text()();

  IntColumn get manifestVersion => integer().withDefault(const Constant(0))();

  TextColumn get routeName => text().withDefault(const Constant(''))();

  @override
  Set<Column<Object>> get primaryKey => {tripId};
}

class KeyValues extends Table {
  TextColumn get key => text()();

  TextColumn get value => text()();

  @override
  Set<Column<Object>> get primaryKey => {key};
}

@TableIndex(name: 'idx_outbox_entity', columns: {#entityId})
class SyncOutbox extends Table {
  IntColumn get id => integer().autoIncrement()();

  TextColumn get eventId => text().unique()();

  TextColumn get tripId => text()();

  TextColumn get entityId => text()();

  TextColumn get type => textEnum<TripEventType>()();

  TextColumn get payloadJson => text()();

  DateTimeColumn get occurredAt => dateTime()();

  TextColumn get status => textEnum<OutboxStatus>().withDefault(
    Constant(OutboxStatus.pending.name),
  )();

  TextColumn get lastError => text().nullable()();

  DateTimeColumn get createdAt => dateTime()();
}
