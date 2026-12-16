
enum PassengerStatus { booked, boarded, noShow, droppedOff, cancelled }

enum OutboxStatus { pending, rejected }

enum TripEventType {
  boarded('boarded'),
  noShow('no_show');

  const TripEventType(this.wireName);

  final String wireName;
}

const bookingCancelledReason = 'booking_cancelled';
