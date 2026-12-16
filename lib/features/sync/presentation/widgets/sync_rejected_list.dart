import 'package:material_ui/material_ui.dart';

import '../../../../core/design_system/design_system.dart';
import '../../../../core/time/clock_label.dart';
import '../../domain/entities/sync_event_entity.dart';

class SyncRejectedList extends StatelessWidget {
  const SyncRejectedList({
    required this.failed,
    required this.onRetry,
    required this.onDiscard,
    super.key,
  });

  final List<SyncEventEntity> failed;
  final ValueChanged<int> onRetry;
  final ValueChanged<int> onDiscard;

  @override
  Widget build(BuildContext context) {
    if (failed.isEmpty) {
      return const _AllCaughtUp();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Needs your attention',
          style: DesignFonts.displayStyle(
            fontSize: 17,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 12),
        for (final event in failed) ...[
          _RejectedItem(
            event: event,
            onRetry: () {
              onRetry(event.id);
            },
            onDiscard: () {
              onDiscard(event.id);
            },
          ),
          const SizedBox(height: 12),
        ],
      ],
    );
  }
}

class _RejectedItem extends StatelessWidget {
  const _RejectedItem({
    required this.event,
    required this.onRetry,
    required this.onDiscard,
  });

  final SyncEventEntity event;
  final VoidCallback onRetry;
  final VoidCallback onDiscard;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AlertCard.rejection(
          who: event.who,
          when: clockLabel(event.occurredAt),
          code: event.isBookingCancelled ? 'Booking cancelled.' : 'Rejected.',
          detail: event.isBookingCancelled
              ? 'Check with the rider.'
              : event.lastError ?? 'The server did not accept this event.',
          action: event.isBookingCancelled
              ? 'Acknowledge once you have spoken to them.'
              : 'Retry it, or discard it if it no longer applies.',
        ),
        Padding(
          padding: const EdgeInsets.only(left: 14),
          child: Row(
            children: [
              if (!event.isBookingCancelled)
                TextButton(onPressed: onRetry, child: const Text('Retry')),
              TextButton(
                onPressed: onDiscard,
                child: Text(
                  event.isBookingCancelled ? 'Acknowledge' : 'Discard',
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _AllCaughtUp extends StatelessWidget {
  const _AllCaughtUp();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Center(
        child: Text(
          'Nothing needs your attention',
          style: DesignFonts.displayStyle(
            fontSize: 14,
            color: DesignColors.grey,
          ),
        ),
      ),
    );
  }
}
