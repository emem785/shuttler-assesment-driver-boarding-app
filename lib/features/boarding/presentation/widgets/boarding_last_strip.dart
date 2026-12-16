import 'package:material_ui/material_ui.dart';

import '../../../../core/design_system/design_system.dart';
import '../../domain/entities/boarding_entity.dart';

class BoardingLastStrip extends StatelessWidget {
  const BoardingLastStrip({required this.result, super.key});

  final BoardedResult result;

  @override
  Widget build(BuildContext context) {
    final timeLabel = _formatTime(result.boardedAt);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: DesignColors.white,
        borderRadius: BorderRadius.circular(DesignRadii.card),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: DesignColors.sage,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.check_rounded,
              size: 18,
              color: DesignColors.sageInk,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${result.firstName} · ${result.seat} boarded',
                  style: DesignFonts.displayStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Saved on phone · will sync',
                  style: DesignFonts.displayStyle(
                    fontSize: 12,
                    color: DesignColors.grey,
                  ),
                ),
              ],
            ),
          ),
          Text(
            timeLabel,
            style: DesignFonts.displayStyle(
              fontSize: 12,
              color: DesignColors.grey,
            ),
          ),
        ],
      ),
    );
  }

  String _formatTime(DateTime dt) {
    final h = dt.hour.toString().padLeft(2, '0');
    final m = dt.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }
}
