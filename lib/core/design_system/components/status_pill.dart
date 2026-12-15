import 'package:material_ui/material_ui.dart';

import '../tokens/colors.dart';
import '../tokens/fonts.dart';
import '../tokens/radii.dart';

sealed class StatusPill extends StatelessWidget {
  const StatusPill({super.key});

  const factory StatusPill.boarded({Key? key}) = _StatusPillBoarded;
  const factory StatusPill.expected({Key? key}) = _StatusPillExpected;
  const factory StatusPill.added({Key? key}) = _StatusPillAdded;
  const factory StatusPill.cancelled({Key? key}) = _StatusPillCancelled;

  String get _label;
  Color get _bg;
  Color get _fg;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: _bg,
        borderRadius: BorderRadius.circular(DesignRadii.pillSmall),
      ),
      child: Text(
        _label,
        style: DesignFonts.displayStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: _fg,
        ),
      ),
    );
  }
}

class _StatusPillBoarded extends StatusPill {
  const _StatusPillBoarded({super.key});
  @override
  String get _label {
    return 'Boarded';
  }

  @override
  Color get _bg {
    return DesignColors.sage;
  }

  @override
  Color get _fg {
    return DesignColors.sageInk;
  }
}

class _StatusPillExpected extends StatusPill {
  const _StatusPillExpected({super.key});
  @override
  String get _label {
    return 'Expected';
  }

  @override
  Color get _bg {
    return DesignColors.butter;
  }

  @override
  Color get _fg {
    return DesignColors.butterInk;
  }
}

class _StatusPillAdded extends StatusPill {
  const _StatusPillAdded({super.key});
  @override
  String get _label {
    return 'New';
  }

  @override
  Color get _bg {
    return DesignColors.blue;
  }

  @override
  Color get _fg {
    return DesignColors.blueInk;
  }
}

class _StatusPillCancelled extends StatusPill {
  const _StatusPillCancelled({super.key});
  @override
  String get _label {
    return 'Cancelled';
  }

  @override
  Color get _bg {
    return DesignColors.peach;
  }

  @override
  Color get _fg {
    return DesignColors.peachInk;
  }
}
