import 'package:material_ui/material_ui.dart';

import '../../../../core/design_system/design_system.dart';

class DebugConnectionCard extends StatelessWidget {
  const DebugConnectionCard({
    required this.online,
    required this.onChanged,
    super.key,
  });

  final bool online;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: DesignColors.white,
        borderRadius: BorderRadius.circular(DesignRadii.cardLarge),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Connection',
                  style: DesignFonts.displayStyle(
                    fontSize: 13,
                    color: DesignColors.grey,
                  ),
                ),
                Text(
                  online ? 'Online' : 'Offline',
                  style: DesignFonts.displayStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w700,
                    height: 1.1,
                  ),
                ),
              ],
            ),
          ),
          Semantics(
            label: 'Connection',
            child: Switch(value: online, onChanged: onChanged),
          ),
        ],
      ),
    );
  }
}
