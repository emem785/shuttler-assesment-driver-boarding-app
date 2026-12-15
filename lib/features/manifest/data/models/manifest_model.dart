import 'package:json_annotation/json_annotation.dart';

part 'manifest_model.g.dart';

@JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
class ManifestModel {
  const ManifestModel({
    required this.tripId,
    required this.manifestVersion,
    required this.routeName,
    required this.stops,
    required this.bookings,
  });

  factory ManifestModel.fromJson(Map<String, dynamic> json) {
    return _$ManifestModelFromJson(json);
  }

  final String tripId;
  final int manifestVersion;
  final String routeName;
  final List<ManifestStopModel> stops;
  final List<ManifestBookingModel> bookings;

  Map<String, dynamic> toJson() {
    return _$ManifestModelToJson(this);
  }
}

@JsonSerializable(fieldRename: FieldRename.snake)
class ManifestStopModel {
  const ManifestStopModel({
    required this.stopId,
    required this.name,
    required this.order,
  });

  factory ManifestStopModel.fromJson(Map<String, dynamic> json) {
    return _$ManifestStopModelFromJson(json);
  }

  final String stopId;
  final String name;
  final int order;

  Map<String, dynamic> toJson() {
    return _$ManifestStopModelToJson(this);
  }
}

@JsonSerializable(fieldRename: FieldRename.snake)
class ManifestBookingModel {
  const ManifestBookingModel({
    required this.bookingId,
    required this.riderFirstName,
    required this.seat,
    required this.pickupStopId,
    required this.boardingCode,
    required this.status,
  });

  factory ManifestBookingModel.fromJson(Map<String, dynamic> json) {
    return _$ManifestBookingModelFromJson(json);
  }

  final String bookingId;
  final String riderFirstName;
  final String seat;
  final String pickupStopId;
  final String boardingCode;
  final String status;

  bool get isCancelled {
    return status == 'cancelled';
  }

  Map<String, dynamic> toJson() {
    return _$ManifestBookingModelToJson(this);
  }
}
