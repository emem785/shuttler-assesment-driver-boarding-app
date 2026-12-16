import 'package:material_ui/material_ui.dart';

import '../../../../core/design_system/design_system.dart';
import '../../domain/entities/manifest_entity.dart';

class ManifestStopTimeline extends StatelessWidget {
  const ManifestStopTimeline({required this.stops, super.key});

  final List<ManifestStopEntity> stops;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(maxHeight: 150),
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 4),
      decoration: BoxDecoration(
        color: DesignColors.white,
        borderRadius: BorderRadius.circular(DesignRadii.card),
      ),
      child: SingleChildScrollView(
        child: Column(
          children: [for (final stop in stops) _node(stop)],
        ),
      ),
    );
  }

  Widget _node(ManifestStopEntity stop) {
    return switch (stop.state) {
      ManifestStopState.done => StopNode.done(
        number: '${stop.number}',
        name: stop.name,
        time: 'Departed',
      ),
      ManifestStopState.current => StopNode.current(
        number: '${stop.number}',
        name: stop.name,
        detail: '${stop.boardedCount} of ${stop.riderCount} boarded',
      ),
      ManifestStopState.upcoming when stop.isLast => StopNode.last(
        name: stop.name,
        eta: 'Final stop',
      ),
      ManifestStopState.upcoming => StopNode.next(
        name: stop.name,
        eta: '${stop.riderCount} riders',
      ),
    };
  }
}
