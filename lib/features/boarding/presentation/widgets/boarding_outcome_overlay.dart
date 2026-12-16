import 'package:material_ui/material_ui.dart';

import '../../../../core/design_system/design_system.dart';
import '../../domain/entities/boarding_entity.dart';

class BoardingOutcomeOverlay extends StatelessWidget {
  const BoardingOutcomeOverlay({
    required this.result,
    required this.onDismiss,
    super.key,
  });

  final BoardingLookupResult result;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final config = _OutcomeConfig.from(result);
    return AnimatedSlide(
      offset: Offset.zero,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
      child: Container(
        color: config.background,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Spacer(),
                Container(
                  width: 96,
                  height: 96,
                  decoration: BoxDecoration(
                    color: config.chipColor,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    config.icon,
                    size: 48,
                    color: config.foreground,
                  ),
                ),
                const SizedBox(height: 28),
                Text(
                  config.title,
                  style: DesignFonts.displayStyle(
                    fontSize: 40,
                    fontWeight: FontWeight.w700,
                    height: 1.05,
                    color: config.foreground,
                  ),
                ),
                if (config.subtitle != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    config.subtitle!,
                    style: DesignFonts.displayStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: config.foreground,
                    ),
                  ),
                ],
                const SizedBox(height: 14),
                Text(
                  config.detail,
                  style: DesignFonts.displayStyle(
                    fontSize: 16,
                    height: 1.4,
                    color: config.foreground.withAlpha(235),
                  ),
                ),
                const Spacer(),
                if (config.showButton)
                  GestureDetector(
                    onTap: onDismiss,
                    child: Container(
                      height: 56,
                      decoration: BoxDecoration(
                        color: config.foreground.withAlpha(30),
                        borderRadius:
                            BorderRadius.circular(DesignRadii.button),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        'Done',
                        style: DesignFonts.displayStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: config.foreground,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _OutcomeConfig {
  const _OutcomeConfig({
    required this.background,
    required this.foreground,
    required this.chipColor,
    required this.icon,
    required this.title,
    this.subtitle,
    required this.detail,
    required this.showButton,
  });

  final Color background;
  final Color foreground;
  final Color chipColor;
  final IconData icon;
  final String title;
  final String? subtitle;
  final String detail;
  final bool showButton;

  static _OutcomeConfig from(BoardingLookupResult result) {
    return switch (result) {
      BoardedResult() => _OutcomeConfig(
          background: const Color(0xFF2F5E4B),
          foreground: Colors.white,
          chipColor: Colors.white.withAlpha(41),
          icon: Icons.check_rounded,
          title: 'Boarded',
          subtitle: '${result.firstName} · ${result.seat}',
          detail: 'Saved on this phone. Wave them on.',
          showButton: false,
        ),
      AlreadyBoardedResult() => _OutcomeConfig(
          background: const Color(0xFFE3C86A),
          foreground: DesignColors.ink,
          chipColor: Colors.white.withAlpha(115),
          icon: Icons.sync_rounded,
          title: 'Already boarded',
          subtitle: '${result.firstName} · ${result.seat}',
          detail:
              'Same code shown twice. Check the rider\'s seat.',
          showButton: true,
        ),
      WrongTripResult() => _OutcomeConfig(
          background: const Color(0xFF34425E),
          foreground: Colors.white,
          chipColor: Colors.white.withAlpha(41),
          icon: Icons.directions_bus_rounded,
          title: 'Wrong trip',
          detail:
              'This rider is not on this trip. Do not board. Point them to the correct bus.',
          showButton: true,
        ),
      CancelledResult() => _OutcomeConfig(
          background: DesignColors.rust,
          foreground: Colors.white,
          chipColor: Colors.white.withAlpha(46),
          icon: Icons.cancel_outlined,
          title: 'Booking cancelled',
          subtitle: '${result.firstName} · ${result.seat}',
          detail:
              'Booking cancelled. Do not board. The rider can rebook in their app.',
          showButton: true,
        ),
      NotFoundResult() => _OutcomeConfig(
          background: DesignColors.ink,
          foreground: Colors.white,
          chipColor: Colors.white.withAlpha(36),
          icon: Icons.help_outline_rounded,
          title: 'Code not found',
          subtitle: result.code,
          detail:
              'Not on this trip\'s manifest. Scan again or type the code. Still failing? It may be a new booking — sync when you have signal.',
          showButton: true,
        ),
    };
  }
}
