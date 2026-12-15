import 'package:json_annotation/json_annotation.dart';

part 'debug_scenario_model.g.dart';

@JsonSerializable()
class DebugScenarioModel {
  const DebugScenarioModel();

  factory DebugScenarioModel.fromJson(Map<String, dynamic> json) {
    return _$DebugScenarioModelFromJson(json);
  }

  Map<String, dynamic> toJson() {
    return _$DebugScenarioModelToJson(this);
  }
}
