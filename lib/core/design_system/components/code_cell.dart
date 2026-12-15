import 'package:material_ui/material_ui.dart';

import '../tokens/colors.dart';
import '../tokens/fonts.dart';
import '../tokens/radii.dart';

sealed class CodeCell extends StatelessWidget {
  const CodeCell({super.key});

  const factory CodeCell.filled({required String char, Key? key}) =
      _CodeCellFilled;
  const factory CodeCell.empty({Key? key}) = _CodeCellEmpty;
  const factory CodeCell.focused({Key? key}) = _CodeCellFocused;

  Color get _bg;
  Color get _border;
  Widget _buildChild(BuildContext context) {
    return const SizedBox.shrink();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 52,
      height: 52,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: _bg,
        border: Border.all(color: _border, width: 2),
        borderRadius: BorderRadius.circular(DesignRadii.cell),
      ),
      child: _buildChild(context),
    );
  }
}

class _CodeCellFilled extends CodeCell {
  final String char;
  const _CodeCellFilled({required this.char, super.key});

  @override
  Color get _bg {
    return DesignColors.ground;
  }

  @override
  Color get _border {
    return DesignColors.ground;
  }

  @override
  Widget _buildChild(BuildContext context) {
    return Text(
      char,
      style: DesignFonts.monoStyle(
        fontSize: 22,
        fontWeight: FontWeight.w600,
        color: DesignColors.ink,
      ),
    );
  }
}

class _CodeCellEmpty extends CodeCell {
  const _CodeCellEmpty({super.key});

  @override
  Color get _bg {
    return DesignColors.white;
  }

  @override
  Color get _border {
    return DesignColors.ground;
  }
}

class _CodeCellFocused extends CodeCell {
  const _CodeCellFocused({super.key});

  @override
  Color get _bg {
    return DesignColors.white;
  }

  @override
  Color get _border {
    return DesignColors.ink;
  }
}
