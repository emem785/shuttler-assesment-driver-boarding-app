import 'package:material_ui/material_ui.dart';

import '../../../../core/design_system/design_system.dart';

class ManifestHeader extends StatelessWidget {
  const ManifestHeader({
    required this.tripId,
    required this.routeName,
    required this.pendingEvents,
    required this.onSyncTap,
    required this.onDebugLongPress,
    super.key,
  });

  final String tripId;
  final String routeName;
  final int pendingEvents;
  final VoidCallback onSyncTap;
  final VoidCallback onDebugLongPress;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Row(
            children: [
              GestureDetector(
                onLongPress: onDebugLongPress,
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: const BoxDecoration(
                    color: DesignColors.ink,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.directions_bus_outlined,
                    color: DesignColors.white,
                    size: 22,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Trip $tripId',
                      style: DesignFonts.displayStyle(
                        fontSize: 12,
                        color: DesignColors.grey,
                      ),
                    ),
                    Text(
                      routeName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: DesignFonts.displayStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        GestureDetector(
          onTap: onSyncTap,
          behavior: HitTestBehavior.opaque,
          child: pendingEvents > 0
              ? ConnectionPill.offlineQueued(count: pendingEvents)
              : const ConnectionPill.lastSync(time: 'up to date'),
        ),
      ],
    );
  }
}
