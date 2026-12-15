import 'package:material_ui/material_ui.dart';

import '../tokens/colors.dart';
import '../tokens/fonts.dart';

sealed class InfoStrip extends StatelessWidget {
  final String message;
  const InfoStrip({required this.message, super.key});

  const factory InfoStrip.update({required String message, Key? key}) =
      _InfoStripUpdate;
  const factory InfoStrip.saved({required String message, Key? key}) =
      _InfoStripSaved;
  const factory InfoStrip.tip({required String message, Key? key}) =
      _InfoStripTip;

  IconData get _icon;
  Color get _bg;
  Color get _fg;
  double get _radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: _bg,
        borderRadius: BorderRadius.circular(_radius),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(_icon, size: 18, color: _fg),
          const SizedBox(width: 10),
          Flexible(
            child: Text(
              message,
              style: DesignFonts.displayStyle(
                fontSize: 13,
                height: 1.35,
                color: _fg,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoStripUpdate extends InfoStrip {
  const _InfoStripUpdate({required super.message, super.key});
  @override
  IconData get _icon {
    return Icons.refresh;
  }

  @override
  Color get _bg {
    return DesignColors.blue;
  }

  @override
  Color get _fg {
    return DesignColors.blueInk;
  }

  @override
  double get _radius {
    return 16;
  }
}

class _InfoStripSaved extends InfoStrip {
  const _InfoStripSaved({required super.message, super.key});
  @override
  IconData get _icon {
    return Icons.history_toggle_off;
  }

  @override
  Color get _bg {
    return DesignColors.peach;
  }

  @override
  Color get _fg {
    return DesignColors.rustDeep;
  }

  @override
  double get _radius {
    return 18;
  }
}

class _InfoStripTip extends InfoStrip {
  const _InfoStripTip({required super.message, super.key});
  @override
  IconData get _icon {
    return Icons.info_outline;
  }

  @override
  Color get _bg {
    return DesignColors.butter;
  }

  @override
  Color get _fg {
    return DesignColors.butterInk;
  }

  @override
  double get _radius {
    return 16;
  }
}
