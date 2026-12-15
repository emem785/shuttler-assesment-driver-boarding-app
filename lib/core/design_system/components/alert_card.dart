import 'package:material_ui/material_ui.dart';

import '../tokens/colors.dart';
import '../tokens/fonts.dart';
import '../tokens/radii.dart';

sealed class AlertCard extends StatelessWidget {
  const AlertCard({super.key});

  const factory AlertCard.rejection({
    required String who,
    required String when,
    required String code,
    required String detail,
    required String action,
    Key? key,
  }) = _AlertCardRejection;
}

class _AlertCardRejection extends AlertCard {
  final String who;
  final String when;
  final String code;
  final String detail;
  final String action;
  const _AlertCardRejection({
    required this.who,
    required this.when,
    required this.code,
    required this.detail,
    required this.action,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      decoration: BoxDecoration(
        color: DesignColors.white,
        borderRadius: BorderRadius.circular(DesignRadii.card),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: DesignColors.peach,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.warning_amber_rounded,
              size: 18,
              color: DesignColors.rustDark,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Text(
                        who,
                        style: DesignFonts.displayStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: DesignColors.ink,
                        ),
                      ),
                    ),
                    Text(
                      when,
                      style: DesignFonts.displayStyle(
                        fontSize: 12,
                        color: DesignColors.grey,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                RichText(
                  text: TextSpan(
                    style: DesignFonts.displayStyle(
                      fontSize: 14,
                      height: 1.35,
                      color: DesignColors.ink,
                    ),
                    children: [
                      TextSpan(
                        text: code,
                        style: DesignFonts.displayStyle(
                          fontWeight: FontWeight.w700,
                          color: DesignColors.rustDark,
                        ),
                      ),
                      const TextSpan(text: ' '),
                      TextSpan(text: detail),
                    ],
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  action,
                  style: DesignFonts.displayStyle(
                    fontSize: 13,
                    color: DesignColors.grey,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
