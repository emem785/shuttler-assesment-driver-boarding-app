import 'package:material_ui/material_ui.dart';

import '../../../../core/design_system/design_system.dart';
import '../../../../core/time/clock_label.dart';
import '../../domain/entities/sync_event_entity.dart';

class SyncSummaryCard extends StatelessWidget {
  const SyncSummaryCard({
    required this.snapshot,
    required this.online,
    required this.onTryNow,
    super.key,
  });

  final SyncSnapshot snapshot;
  final bool online;
  final VoidCallback onTryNow;

  @override
  Widget build(BuildContext context) {
    final pending = snapshot.pendingCount;
    final lastSync = snapshot.lastSyncAt;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: DesignColors.white,
        borderRadius: BorderRadius.circular(DesignRadii.cardLarge),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Waiting on this phone',
            style: DesignFonts.displayStyle(
              fontSize: 13,
              color: DesignColors.grey,
            ),
          ),
          Text(
            pending == 1 ? '1 event' : '$pending events',
            style: DesignFonts.displayStyle(
              fontSize: 38,
              fontWeight: FontWeight.w700,
              height: 1.1,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              if (!online && pending > 0) const ConnectionPill.retrying(),
              ConnectionPill.lastSync(
                time: lastSync == null ? 'never' : clockLabel(lastSync),
              ),
            ],
          ),
          const SizedBox(height: 12),
          CtaPill.primary(label: 'Try now', height: 50, onPressed: onTryNow),
        ],
      ),
    );
  }
}
