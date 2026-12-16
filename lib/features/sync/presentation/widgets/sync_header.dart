import 'package:material_ui/material_ui.dart';

import '../../../../core/design_system/design_system.dart';

class SyncHeader extends StatelessWidget {
  const SyncHeader({required this.tripId, required this.onBack, super.key});

  final String tripId;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        RoundIconButton.light(
          icon: Icons.chevron_left_rounded,
          semanticLabel: 'Back to manifest',
          onPressed: onBack,
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Sync',
              style: DesignFonts.displayStyle(
                fontSize: 26,
                fontWeight: FontWeight.w300,
                height: 1.1,
              ),
            ),
            Text(
              'Trip $tripId',
              style: DesignFonts.displayStyle(
                fontSize: 12,
                color: DesignColors.grey,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
