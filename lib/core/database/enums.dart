
enum PassengerStatus { booked, boarded, noShow, droppedOff, cancelled }

enum PassengerSyncStatus { synced, pending, failed }

enum OutboxStatus {
  pending,
  inFlight,
  rejected,
  dead;

  bool get isOpen {
    return this == pending || this == inFlight;
  }
}

enum TripEventType {
  boarded('boarded'),
  noShow('no_show');

  const TripEventType(this.wireName);

  final String wireName;
}
