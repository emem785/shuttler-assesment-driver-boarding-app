import 'package:json_annotation/json_annotation.dart';

part 'stop_departure_model.g.dart';

@JsonSerializable()
class StopDepartureModel {
  const StopDepartureModel();

  factory StopDepartureModel.fromJson(Map<String, dynamic> json) {
    return _$StopDepartureModelFromJson(json);
  }

  Map<String, dynamic> toJson() {
    return _$StopDepartureModelToJson(this);
  }
}
