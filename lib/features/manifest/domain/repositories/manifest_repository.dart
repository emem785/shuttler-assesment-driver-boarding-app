import 'package:flowx/flowx.dart';

import '../entities/manifest_entity.dart';

abstract interface class ManifestRepository {
  Stream<ManifestEntity> watchManifest(String tripId);

  Flow<ManifestUpdateSummary> refreshManifest(String tripId);
}
