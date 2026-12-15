import 'package:json_annotation/json_annotation.dart';

part 'trip_events_models.g.dart';

@JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
class TripEventsRequest {
  const TripEventsRequest({required this.deviceId, required this.events});

  factory TripEventsRequest.fromJson(Map<String, dynamic> json) {
    return _$TripEventsRequestFromJson(json);
  }

  final String deviceId;
  final List<TripEventDto> events;

  Map<String, dynamic> toJson() {
    return _$TripEventsRequestToJson(this);
  }
}

@JsonSerializable(fieldRename: FieldRename.snake)
class TripEventDto {
  const TripEventDto({
    required this.eventId,
    required this.type,
    required this.bookingId,
    required this.occurredAt,
  });

  factory TripEventDto.fromJson(Map<String, dynamic> json) {
    return _$TripEventDtoFromJson(json);
  }

  final String eventId;

  final String type;
  final String bookingId;

  final String occurredAt;

  Map<String, dynamic> toJson() {
    return _$TripEventDtoToJson(this);
  }
}

@JsonSerializable(fieldRename: FieldRename.snake)
class TripEventsResponse {
  const TripEventsResponse({required this.results, this.manifestVersion});

  factory TripEventsResponse.fromJson(Map<String, dynamic> json) {
    return _$TripEventsResponseFromJson(json);
  }

  final List<EventResultDto> results;
  final int? manifestVersion;

  Map<String, dynamic> toJson() {
    return _$TripEventsResponseToJson(this);
  }
}

enum EventOutcomeDto {
  @JsonValue('accepted')
  accepted,
  @JsonValue('duplicate')
  duplicate,
  @JsonValue('rejected')
  rejected,

  unknown,
}

@JsonSerializable(fieldRename: FieldRename.snake)
class EventResultDto {
  const EventResultDto({
    required this.eventId,
    required this.outcome,
    this.reason,
  });

  factory EventResultDto.fromJson(Map<String, dynamic> json) {
    return _$EventResultDtoFromJson(json);
  }

  final String eventId;

  @JsonKey(unknownEnumValue: EventOutcomeDto.unknown)
  final EventOutcomeDto outcome;

  final String? reason;

  Map<String, dynamic> toJson() {
    return _$EventResultDtoToJson(this);
  }
}
