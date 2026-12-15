import 'dart:convert';

import 'package:driver_boarding_app/core/time/event_time.dart';
import 'package:driver_boarding_app/features/sync/data/models/trip_events_models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('request matches the contract', () {
    const request = TripEventsRequest(
      deviceId: 'dev_3c91',
      events: [
        TripEventDto(
          eventId: '0f8e6c2a-4b1d-4c55-9a7e-2d3f1b6e8a90',
          type: 'boarded',
          bookingId: 'bkg_51QX',
          occurredAt: '2026-12-08T06:41:12+01:00',
        ),
      ],
    );
    expect(jsonDecode(jsonEncode(request.toJson())), {
      'device_id': 'dev_3c91',
      'events': [
        {
          'event_id': '0f8e6c2a-4b1d-4c55-9a7e-2d3f1b6e8a90',
          'type': 'boarded',
          'booking_id': 'bkg_51QX',
          'occurred_at': '2026-12-08T06:41:12+01:00',
        },
      ],
    });
  });

  test('response parses every outcome', () {
    final response = TripEventsResponse.fromJson({
      'results': [
        {'event_id': 'a', 'outcome': 'accepted'},
        {'event_id': 'b', 'outcome': 'duplicate'},
        {'event_id': 'c', 'outcome': 'rejected', 'reason': 'wrong_trip'},
        {'event_id': 'd', 'outcome': 'something_new'},
      ],
      'manifest_version': 8,
    });
    expect(response.manifestVersion, 8);
    expect(response.results.map((r) => r.outcome), [
      EventOutcomeDto.accepted,
      EventOutcomeDto.duplicate,
      EventOutcomeDto.rejected,
      EventOutcomeDto.unknown,
    ]);
    expect(response.results[2].reason, 'wrong_trip');
  });

  test('formatWithOffset includes the UTC offset', () {
    final formatted = formatWithOffset(DateTime(2026, 12, 8, 6, 41, 12));
    expect(
      formatted,
      matches(RegExp(r'^2026-12-08T06:41:12[+-]\d{2}:\d{2}$')),
    );
    expect(
      DateTime.parse(formatted).toUtc(),
      DateTime(2026, 12, 8, 6, 41, 12).toUtc(),
    );
  });
}
