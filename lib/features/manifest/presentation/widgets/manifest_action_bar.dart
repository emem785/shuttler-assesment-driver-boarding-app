import 'package:material_ui/material_ui.dart';

import '../../../../core/design_system/design_system.dart';

class ManifestActionBar extends StatelessWidget {
  const ManifestActionBar({
    required this.onLeaveStop,
    required this.onScan,
    super.key,
  });

  final VoidCallback onLeaveStop;
  final VoidCallback onScan;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: CtaPill.secondary(label: 'Leave stop', onPressed: onLeaveStop),
        ),
        const SizedBox(width: 10),
        Expanded(
          flex: 2,
          child: CtaPill.primary(
            label: 'Scan to board',
            trailingIcon: Icons.qr_code_scanner,
            onPressed: onScan,
          ),
        ),
      ],
    );
  }
}
