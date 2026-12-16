import 'package:material_ui/material_ui.dart';

import '../../../../core/design_system/design_system.dart';
import '../../domain/entities/manifest_entity.dart';

class ManifestRidersCard extends StatelessWidget {
  const ManifestRidersCard({
    required this.riders,
    required this.addedBookingIds,
    super.key,
  });

  final List<ManifestRiderEntity> riders;
  final Set<String> addedBookingIds;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: DesignColors.white,
        borderRadius: BorderRadius.circular(DesignRadii.cardLarge),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  'Riders at this stop',
                  style: DesignFonts.displayStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  'Seat · Status',
                  style: DesignFonts.displayStyle(
                    fontSize: 13,
                    color: DesignColors.grey,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: riders.isEmpty
                ? Center(
                    child: Text(
                      'No riders at this stop',
                      style: DesignFonts.displayStyle(
                        fontSize: 14,
                        color: DesignColors.grey,
                      ),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.only(bottom: 8),
                    itemCount: riders.length,
                    itemBuilder: (context, index) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8.0),
                        child: _row(riders[index]),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _row(ManifestRiderEntity rider) {
    if (rider.isCancelled) {
      return RiderRow.cancelled(name: rider.firstName, seat: rider.seat);
    }
    return RiderRow.standard(
      name: rider.firstName,
      seat: rider.seat,
      status: _status(rider),
    );
  }

  StatusPill _status(ManifestRiderEntity rider) {
    if (rider.isBoarded) {
      return const StatusPill.boarded();
    }
    if (addedBookingIds.contains(rider.bookingId)) {
      return const StatusPill.added();
    }
    return const StatusPill.expected();
  }
}
