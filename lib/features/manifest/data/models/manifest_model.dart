import 'package:json_annotation/json_annotation.dart';

part 'manifest_model.g.dart';

@JsonSerializable()
class ManifestModel {
  const ManifestModel();

  factory ManifestModel.fromJson(Map<String, dynamic> json) {
    return _$ManifestModelFromJson(json);
  }

  Map<String, dynamic> toJson() {
    return _$ManifestModelToJson(this);
  }
}
