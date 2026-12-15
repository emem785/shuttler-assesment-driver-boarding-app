import 'package:material_ui/material_ui.dart';

import '../tokens/colors.dart';
import '../tokens/fonts.dart';
import '../tokens/radii.dart';

sealed class StatTile extends StatelessWidget {
  final String value;
  final String label;
  const StatTile({required this.value, required this.label, super.key});

  const factory StatTile.sage({
    required String value,
    required String label,
    Key? key,
  }) = _StatTileSage;

  const factory StatTile.butter({
    required String value,
    required String label,
    Key? key,
  }) = _StatTileButter;

  const factory StatTile.peach({
    required String value,
    required String label,
    Key? key,
  }) = _StatTilePeach;

  Color get _bg;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: _bg,
        borderRadius: BorderRadius.circular(DesignRadii.tile),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            value,
            style: DesignFonts.displayStyle(
              fontSize: 24,
              fontWeight: FontWeight.w700,
              height: 1,
              color: DesignColors.ink,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: DesignFonts.displayStyle(
              fontSize: 12,
              color: DesignColors.greyDim,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatTileSage extends StatTile {
  const _StatTileSage({required super.value, required super.label, super.key});
  @override
  Color get _bg {
    return DesignColors.sage;
  }
}

class _StatTileButter extends StatTile {
  const _StatTileButter({required super.value, required super.label, super.key});
  @override
  Color get _bg {
    return DesignColors.butter;
  }
}

class _StatTilePeach extends StatTile {
  const _StatTilePeach({required super.value, required super.label, super.key});
  @override
  Color get _bg {
    return DesignColors.peach;
  }
}
