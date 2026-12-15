import 'package:material_ui/material_ui.dart';

import '../tokens/colors.dart';
import '../tokens/fonts.dart';
import '../tokens/radii.dart';

sealed class CtaPill extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final double height;
  const CtaPill({
    required this.label,
    this.onPressed,
    this.height = 56,
    super.key,
  });

  const factory CtaPill.primary({
    required String label,
    IconData? trailingIcon,
    VoidCallback? onPressed,
    double height,
    Key? key,
  }) = _CtaPillPrimary;

  const factory CtaPill.secondary({
    required String label,
    VoidCallback? onPressed,
    double height,
    Key? key,
  }) = _CtaPillSecondary;

  const factory CtaPill.disabled({
    required String label,
    double height,
    Key? key,
  }) = _CtaPillDisabled;

  Color get _bg;
  Color get _fg;
  IconData? get _trailingIcon {
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final icon = _trailingIcon;
    return Material(
      color: _bg,
      borderRadius: BorderRadius.circular(DesignRadii.button),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(DesignRadii.button),
        child: SizedBox(
          height: height,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: DesignFonts.displayStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: _fg,
                ),
              ),
              if (icon != null) ...[
                const SizedBox(width: 10),
                Icon(icon, size: 20, color: _fg),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _CtaPillPrimary extends CtaPill {
  final IconData? trailingIcon;
  const _CtaPillPrimary({
    required super.label,
    this.trailingIcon,
    super.onPressed,
    super.height,
    super.key,
  });

  @override
  IconData? get _trailingIcon {
    return trailingIcon;
  }

  @override
  Color get _bg {
    return DesignColors.ink;
  }

  @override
  Color get _fg {
    return DesignColors.white;
  }
}

class _CtaPillSecondary extends CtaPill {
  const _CtaPillSecondary({
    required super.label,
    super.onPressed,
    super.height,
    super.key,
  });

  @override
  Color get _bg {
    return DesignColors.white;
  }

  @override
  Color get _fg {
    return DesignColors.ink;
  }
}

class _CtaPillDisabled extends CtaPill {
  const _CtaPillDisabled({
    required super.label,
    super.height,
    super.key,
  });

  @override
  Color get _bg {
    return DesignColors.greyDisabled;
  }

  @override
  Color get _fg {
    return DesignColors.grey;
  }
}
