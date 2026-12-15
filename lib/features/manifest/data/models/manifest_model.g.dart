// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'manifest_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ManifestModel _$ManifestModelFromJson(Map<String, dynamic> json) =>
    ManifestModel(
      tripId: json['trip_id'] as String,
      manifestVersion: (json['manifest_version'] as num).toInt(),
      routeName: json['route_name'] as String,
      stops: (json['stops'] as List<dynamic>)
          .map((e) => ManifestStopModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      bookings: (json['bookings'] as List<dynamic>)
          .map((e) => ManifestBookingModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$ManifestModelToJson(ManifestModel instance) =>
    <String, dynamic>{
      'trip_id': instance.tripId,
      'manifest_version': instance.manifestVersion,
      'route_name': instance.routeName,
      'stops': instance.stops.map((e) => e.toJson()).toList(),
      'bookings': instance.bookings.map((e) => e.toJson()).toList(),
    };

ManifestStopModel _$ManifestStopModelFromJson(Map<String, dynamic> json) =>
    ManifestStopModel(
      stopId: json['stop_id'] as String,
      name: json['name'] as String,
      order: (json['order'] as num).toInt(),
    );

Map<String, dynamic> _$ManifestStopModelToJson(ManifestStopModel instance) =>
    <String, dynamic>{
      'stop_id': instance.stopId,
      'name': instance.name,
      'order': instance.order,
    };

ManifestBookingModel _$ManifestBookingModelFromJson(
  Map<String, dynamic> json,
) => ManifestBookingModel(
  bookingId: json['booking_id'] as String,
  riderFirstName: json['rider_first_name'] as String,
  seat: json['seat'] as String,
  pickupStopId: json['pickup_stop_id'] as String,
  boardingCode: json['boarding_code'] as String,
  status: json['status'] as String,
);

Map<String, dynamic> _$ManifestBookingModelToJson(
  ManifestBookingModel instance,
) => <String, dynamic>{
  'booking_id': instance.bookingId,
  'rider_first_name': instance.riderFirstName,
  'seat': instance.seat,
  'pickup_stop_id': instance.pickupStopId,
  'boarding_code': instance.boardingCode,
  'status': instance.status,
};
