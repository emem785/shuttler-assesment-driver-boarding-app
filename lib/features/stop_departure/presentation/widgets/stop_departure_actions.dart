import 'package:material_ui/material_ui.dart';

import '../../../../core/design_system/design_system.dart';

class StopDepartureActions extends StatelessWidget {
  const StopDepartureActions({
    required this.waitingCount,
    required this.noShowCount,
    required this.isSubmitting,
    required this.errorMessage,
    required this.onConfirm,
    required this.onCancel,
    super.key,
  });

  final int waitingCount;
  final int noShowCount;
  final bool isSubmitting;
  final String? errorMessage;
  final VoidCallback onConfirm;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (errorMessage != null) ...[
          Text(
            errorMessage!,
            style: DesignFonts.displayStyle(
              fontSize: 13,
              color: DesignColors.rustDeep,
            ),
          ),
          const SizedBox(height: 8),
        ],
        const InfoStrip.saved(
          message: 'Saved on phone and synced like boardings.',
        ),
        const SizedBox(height: 14),
        _primary(),
        const SizedBox(height: 10),
        CtaPill.secondary(
          label: 'Not leaving yet',
          height: 48,
          onPressed: isSubmitting ? null : onCancel,
        ),
      ],
    );
  }

  Widget _primary() {
    if (isSubmitting) {
      return const CtaPill.disabled(label: 'Leaving…');
    }
    return CtaPill.primary(label: _label(), onPressed: onConfirm);
  }

  String _label() {
    if (waitingCount == 0) {
      return 'Leave stop';
    }
    if (noShowCount == 0) {
      return 'Leave without marking no-shows';
    }
    if (noShowCount == 1) {
      return 'Mark 1 no-show and leave';
    }
    return 'Mark $noShowCount no-shows and leave';
  }
}
