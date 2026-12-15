import 'package:json_annotation/json_annotation.dart';

part 'boarding_model.g.dart';

@JsonSerializable()
class BoardingModel {
  const BoardingModel();

  factory BoardingModel.fromJson(Map<String, dynamic> json) {
    return _$BoardingModelFromJson(json);
  }

  Map<String, dynamic> toJson() {
    return _$BoardingModelToJson(this);
  }
}
