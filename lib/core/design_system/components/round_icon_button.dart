import 'package:material_ui/material_ui.dart';

import '../tokens/colors.dart';

sealed class RoundIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onPressed;
  final String? semanticLabel;

  const RoundIconButton({
    required this.icon,
    this.onPressed,
    this.semanticLabel,
    super.key,
  });

  const factory RoundIconButton.light({
    required IconData icon,
    VoidCallback? onPressed,
    String? semanticLabel,
    Key? key,
  }) = _RoundIconButtonLight;

  const factory RoundIconButton.dark({
    required IconData icon,
    VoidCallback? onPressed,
    String? semanticLabel,
    Key? key,
  }) = _RoundIconButtonDark;

  Color get _bg;
  Color get _fg;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: semanticLabel,
      button: true,
      child: Material(
        color: _bg,
        shape: const CircleBorder(),
        child: InkWell(
          onTap: onPressed,
          customBorder: const CircleBorder(),
          child: SizedBox(
            width: 44,
            height: 44,
            child: Icon(icon, size: 20, color: _fg),
          ),
        ),
      ),
    );
  }
}

class _RoundIconButtonLight extends RoundIconButton {
  const _RoundIconButtonLight({
    required super.icon,
    super.onPressed,
    super.semanticLabel,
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

class _RoundIconButtonDark extends RoundIconButton {
  const _RoundIconButtonDark({
    required super.icon,
    super.onPressed,
    super.semanticLabel,
    super.key,
  });
  @override
  Color get _bg {
    return DesignColors.ink;
  }

  @override
  Color get _fg {
    return DesignColors.white;
  }
}
