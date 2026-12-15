import '../models/manifest_model.dart';

abstract interface class ManifestRemoteDataSource {
  Future<ManifestModel> fetchManifest(String tripId);
}
