import 'package:material_ui/material_ui.dart';

import '../../../../core/design_system/design_system.dart';
import '../../domain/entities/sync_event_entity.dart';

class SyncStatRow extends StatelessWidget {
  const SyncStatRow({required this.snapshot, super.key});

  final SyncSnapshot snapshot;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: StatTile.sage(
            value: '${snapshot.acceptedCount}',
            label: 'Accepted',
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: StatTile.butter(
            value: '${snapshot.pendingCount}',
            label: 'Waiting',
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: StatTile.peach(
            value: '${snapshot.rejectedCount}',
            label: 'Rejected',
          ),
        ),
      ],
    );
  }
}
