import 'package:material_ui/material_ui.dart';

import '../../../../core/design_system/design_system.dart';
import '../cubit/manifest_state.dart';
import 'manifest_action_bar.dart';
import 'manifest_header.dart';
import 'manifest_riders_card.dart';
import 'manifest_stat_row.dart';
import 'manifest_stop_timeline.dart';

class ManifestContent extends StatelessWidget {
  const ManifestContent({
    required this.state,
    required this.onSyncTap,
    required this.onDismissUpdate,
    required this.onLeaveStop,
    required this.onScan,
    required this.onDebugLongPress,
    super.key,
  });

  final ManifestLoaded state;
  final VoidCallback onSyncTap;
  final VoidCallback onDismissUpdate;
  final VoidCallback onLeaveStop;
  final VoidCallback onScan;
  final VoidCallback onDebugLongPress;

  @override
  Widget build(BuildContext context) {
    final manifest = state.manifest;
    final update = state.update;
    final current = manifest.currentStop;

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ManifestHeader(
            tripId: manifest.tripId,
            routeName: manifest.routeName,
            pendingEvents: manifest.pendingEvents,
            onSyncTap: onSyncTap,
            onDebugLongPress: onDebugLongPress,
          ),
          const SizedBox(height: 12),
          Text(
            current?.name ?? manifest.routeName,
            style: DesignFonts.displayStyle(
              fontSize: 32,
              fontWeight: FontWeight.w300,
              height: 1.1,
            ),
          ),
          Text(
            'Stop ${current?.number ?? 0} of ${manifest.stops.length}'
            ' · ${manifest.stillExpected} still expected',
            style: DesignFonts.displayStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: DesignColors.rustMid,
            ),
          ),
          const SizedBox(height: 12),
          ManifestStatRow(manifest: manifest),
          const SizedBox(height: 12),
          ManifestStopTimeline(stops: manifest.stops),
          if (update.hasChanges) ...[
            const SizedBox(height: 12),
            GestureDetector(
              onTap: onDismissUpdate,
              child: InfoStrip.update(
                message:
                    'Manifest updated: ${update.addedCount} added, '
                    '${update.cancelledCount} cancelled. Boardings kept.',
              ),
            ),
          ],
          if (manifest.cancelledAlertCount > 0) ...[
            const SizedBox(height: 12),
            GestureDetector(
              onTap: onSyncTap,
              child: InfoStrip.tip(
                message:
                    'Cancelled bookings to check: '
                    '${manifest.cancelledAlertCount}. Tap to review.',
              ),
            ),
          ],
          const SizedBox(height: 12),
          Expanded(
            child: ManifestRidersCard(
              riders: manifest.riders,
              addedBookingIds: update.addedBookingIds,
            ),
          ),
          const SizedBox(height: 12),
          ManifestActionBar(onLeaveStop: onLeaveStop, onScan: onScan),
        ],
      ),
    );
  }
}
