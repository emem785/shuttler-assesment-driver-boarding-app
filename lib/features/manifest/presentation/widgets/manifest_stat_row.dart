import 'package:material_ui/material_ui.dart';

import '../../../../core/design_system/design_system.dart';
import '../../domain/entities/manifest_entity.dart';

class ManifestStatRow extends StatelessWidget {
  const ManifestStatRow({required this.manifest, super.key});

  final ManifestEntity manifest;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: StatTile.sage(
            value: '${manifest.stopBoarded}/${manifest.stopTotal}',
            label: 'This stop',
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: StatTile.butter(
            value: '${manifest.tripBoarded}/${manifest.tripTotal}',
            label: 'Whole trip',
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: StatTile.peach(
            value: '${manifest.pendingEvents}',
            label: 'Saved on phone',
          ),
        ),
      ],
    );
  }
}
