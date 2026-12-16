import 'package:material_ui/material_ui.dart';

import '../../../../core/design_system/design_system.dart';
import '../../domain/entities/stop_departure_entity.dart';

class StopDepartureHeader extends StatelessWidget {
  const StopDepartureHeader({
    required this.departure,
    required this.noShowCount,
    super.key,
  });

  final StopDepartureEntity departure;
  final int noShowCount;

  @override
  Widget build(BuildContext context) {
    final waiting = departure.unboarded.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${departure.stopName} · ${departure.boardedCount}/${departure.totalCount} boarded',
          style: DesignFonts.displayStyle(
            fontSize: 14,
            color: DesignColors.grey,
          ),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            ProgressRing.medium(
              count: noShowCount,
              progress: departure.boardedProgress,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text.rich(
                    TextSpan(
                      style: DesignFonts.displayStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w300,
                        color: DesignColors.ink,
                        height: 1.1,
                      ),
                      children: [
                        const TextSpan(text: 'Leaving '),
                        TextSpan(
                          text: departure.stopName,
                          style: DesignFonts.displayStyle(
                            fontWeight: FontWeight.w700,
                            color: DesignColors.rustMid,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    _subtitle(waiting),
                    style: DesignFonts.displayStyle(
                      fontSize: 15,
                      color: DesignColors.grey,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  String _subtitle(int waiting) {
    if (waiting == 0) {
      return 'Everyone has boarded';
    }
    if (waiting == 1) {
      return '1 rider hasn’t boarded';
    }
    return '$waiting riders haven’t boarded';
  }
}
