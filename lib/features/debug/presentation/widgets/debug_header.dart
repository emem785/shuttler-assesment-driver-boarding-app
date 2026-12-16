import 'package:material_ui/material_ui.dart';

import '../../../../core/design_system/design_system.dart';

class DebugHeader extends StatelessWidget {
  const DebugHeader({required this.onBack, super.key});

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
        Text(
          'Debug',
          style: DesignFonts.displayStyle(
            fontSize: 26,
            fontWeight: FontWeight.w300,
            height: 1.1,
          ),
        ),
      ],
    );
  }
}
