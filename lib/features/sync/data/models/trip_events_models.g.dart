// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'trip_events_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TripEventsRequest _$TripEventsRequestFromJson(Map<String, dynamic> json) =>
    TripEventsRequest(
      deviceId: json['device_id'] as String,
      events: (json['events'] as List<dynamic>)
          .map((e) => TripEventDto.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$TripEventsRequestToJson(TripEventsRequest instance) =>
    <String, dynamic>{
      'device_id': instance.deviceId,
      'events': instance.events.map((e) => e.toJson()).toList(),
    };

TripEventDto _$TripEventDtoFromJson(Map<String, dynamic> json) => TripEventDto(
  eventId: json['event_id'] as String,
  type: json['type'] as String,
  bookingId: json['booking_id'] as String,
  occurredAt: json['occurred_at'] as String,
);

Map<String, dynamic> _$TripEventDtoToJson(TripEventDto instance) =>
    <String, dynamic>{
      'event_id': instance.eventId,
      'type': instance.type,
      'booking_id': instance.bookingId,
      'occurred_at': instance.occurredAt,
    };

TripEventsResponse _$TripEventsResponseFromJson(Map<String, dynamic> json) =>
    TripEventsResponse(
      results: (json['results'] as List<dynamic>)
          .map((e) => EventResultDto.fromJson(e as Map<String, dynamic>))
          .toList(),
      manifestVersion: (json['manifest_version'] as num?)?.toInt(),
    );

Map<String, dynamic> _$TripEventsResponseToJson(TripEventsResponse instance) =>
    <String, dynamic>{
      'results': instance.results,
      'manifest_version': instance.manifestVersion,
    };

EventResultDto _$EventResultDtoFromJson(Map<String, dynamic> json) =>
    EventResultDto(
      eventId: json['event_id'] as String,
      outcome: $enumDecode(
        _$EventOutcomeDtoEnumMap,
        json['outcome'],
        unknownValue: EventOutcomeDto.unknown,
      ),
      reason: json['reason'] as String?,
    );

Map<String, dynamic> _$EventResultDtoToJson(EventResultDto instance) =>
    <String, dynamic>{
      'event_id': instance.eventId,
      'outcome': _$EventOutcomeDtoEnumMap[instance.outcome]!,
      'reason': instance.reason,
    };

const _$EventOutcomeDtoEnumMap = {
  EventOutcomeDto.accepted: 'accepted',
  EventOutcomeDto.duplicate: 'duplicate',
  EventOutcomeDto.rejected: 'rejected',
  EventOutcomeDto.unknown: 'unknown',
};
