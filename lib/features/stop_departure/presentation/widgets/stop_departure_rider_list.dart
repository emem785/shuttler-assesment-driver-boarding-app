import 'package:material_ui/material_ui.dart';

import '../../../../core/design_system/design_system.dart';
import '../../domain/entities/stop_departure_entity.dart';

class StopDepartureRiderList extends StatelessWidget {
  const StopDepartureRiderList({
    required this.riders,
    required this.isSelected,
    required this.onToggle,
    super.key,
  });

  final List<DepartureRiderEntity> riders;
  final bool Function(String bookingId) isSelected;
  final ValueChanged<String>? onToggle;

  @override
  Widget build(BuildContext context) {
    if (riders.isEmpty) {
      return const SizedBox.shrink();
    }
    return ListView.separated(
      padding: EdgeInsets.zero,
      itemCount: riders.length,
      separatorBuilder: (_, _) {
        return const SizedBox(height: 8);
      },
      itemBuilder: (context, index) {
        final rider = riders[index];
        return RiderRow.checkbox(
          key: ValueKey(rider.bookingId),
          name: rider.firstName,
          seat: rider.seat,
          checked: isSelected(rider.bookingId),
          onChanged: onToggle == null
              ? null
              : (_) {
                  onToggle!(rider.bookingId);
                },
        );
      },
    );
  }
}
