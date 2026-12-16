import 'package:material_ui/material_ui.dart';

import '../tokens/colors.dart';
import '../tokens/fonts.dart';
import '../tokens/radii.dart';
import 'status_pill.dart';

sealed class RiderRow extends StatelessWidget {
  final String name;
  final String seat;
  const RiderRow({required this.name, required this.seat, super.key});

  const factory RiderRow.standard({
    required String name,
    required String seat,
    required StatusPill status,
    Color avatarBg,
    Key? key,
  }) = _RiderRowStandard;

  const factory RiderRow.cancelled({
    required String name,
    required String seat,
    Key? key,
  }) = _RiderRowCancelled;

  const factory RiderRow.checkbox({
    required String name,
    required String seat,
    String? note,
    bool checked,
    ValueChanged<bool?>? onChanged,
    Key? key,
  }) = _RiderRowCheckbox;
}

class _RiderRowStandard extends RiderRow {
  final StatusPill status;
  final Color avatarBg;
  const _RiderRowStandard({
    required super.name,
    required super.seat,
    required this.status,
    this.avatarBg = DesignColors.ground,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return _CompactRow(
      name: name,
      seat: seat,
      initial: name.isNotEmpty ? name[0] : '?',
      avatarBg: avatarBg,
      trailing: status,
      strikethrough: false,
      nameColor: DesignColors.ink,
    );
  }
}

class _RiderRowCancelled extends RiderRow {
  const _RiderRowCancelled({
    required super.name,
    required super.seat,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return _CompactRow(
      name: name,
      seat: seat,
      initial: name.isNotEmpty ? name[0] : '?',
      avatarBg: DesignColors.peach,
      trailing: const StatusPill.cancelled(),
      strikethrough: true,
      nameColor: DesignColors.greySoft,
    );
  }
}

class _RiderRowCheckbox extends RiderRow {
  final String? note;
  final bool checked;
  final ValueChanged<bool?>? onChanged;
  const _RiderRowCheckbox({
    required super.name,
    required super.seat,
    this.note,
    this.checked = true,
    this.onChanged,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 68,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: DesignColors.white,
        borderRadius: BorderRadius.circular(DesignRadii.card),
      ),
      child: Row(
        children: [
          _Avatar(
            initial: name.isNotEmpty ? name[0] : '?',
            bg: DesignColors.butter,
            size: 40,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                RichText(
                  text: TextSpan(
                    style: DesignFonts.displayStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: DesignColors.ink,
                    ),
                    children: [
                      TextSpan(text: name),
                      TextSpan(
                        text: ' · $seat',
                        style: DesignFonts.displayStyle(
                          fontWeight: FontWeight.w400,
                          color: DesignColors.grey,
                        ),
                      ),
                    ],
                  ),
                ),
                if (note != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    note!,
                    style: DesignFonts.displayStyle(
                      fontSize: 12,
                      color: DesignColors.grey,
                    ),
                  ),
                ],
              ],
            ),
          ),
          Checkbox(
            value: checked,
            onChanged: onChanged,
            activeColor: DesignColors.ink,
          ),
        ],
      ),
    );
  }
}

class _CompactRow extends StatelessWidget {
  final String name;
  final String seat;
  final String initial;
  final Color avatarBg;
  final Widget trailing;
  final bool strikethrough;
  final Color nameColor;
  const _CompactRow({
    required this.name,
    required this.seat,
    required this.initial,
    required this.avatarBg,
    required this.trailing,
    required this.strikethrough,
    required this.nameColor,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 40,
      child: Row(
        children: [
          _Avatar(initial: initial, bg: avatarBg, size: 32),
          const SizedBox(width: 12),
          Expanded(
            child: RichText(
              text: TextSpan(
                style: DesignFonts.displayStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: nameColor,
                  decoration: strikethrough
                      ? TextDecoration.lineThrough
                      : TextDecoration.none,
                ),
                children: [
                  TextSpan(text: name),
                  TextSpan(
                    text: ' · $seat',
                    style: DesignFonts.displayStyle(
                      fontWeight: FontWeight.w400,
                      color: DesignColors.grey,
                    ),
                  ),
                ],
              ),
            ),
          ),
          trailing,
        ],
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  final String initial;
  final Color bg;
  final double size;
  const _Avatar({
    required this.initial,
    required this.bg,
    required this.size,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
      child: Text(
        initial,
        style: DesignFonts.displayStyle(
          fontSize: size * 0.4,
          fontWeight: FontWeight.w700,
          color: DesignColors.ink,
        ),
      ),
    );
  }
}
