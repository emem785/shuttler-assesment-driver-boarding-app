import '../entities/manifest_entity.dart';

abstract interface class ManifestRepository {
  Stream<ManifestEntity> watchManifest(String tripId);

  Future<ManifestUpdateSummary> refreshManifest(String tripId);
}
