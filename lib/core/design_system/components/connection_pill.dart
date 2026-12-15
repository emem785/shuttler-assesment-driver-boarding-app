import 'package:material_ui/material_ui.dart';

import '../tokens/colors.dart';
import '../tokens/fonts.dart';

sealed class ConnectionPill extends StatelessWidget {
  const ConnectionPill({super.key});

  const factory ConnectionPill.offlineQueued({
    required int count,
    Key? key,
  }) = _ConnectionPillOfflineQueued;

  const factory ConnectionPill.retrying({Key? key}) = _ConnectionPillRetrying;

  const factory ConnectionPill.lastSync({
    required String time,
    Key? key,
  }) = _ConnectionPillLastSync;

  Color get _bg;
  double get _radius;
  EdgeInsets get _padding;
  Widget _buildContent(BuildContext context);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: _padding,
      decoration: BoxDecoration(
        color: _bg,
        borderRadius: BorderRadius.circular(_radius),
      ),
      child: _buildContent(context),
    );
  }
}

class _ConnectionPillOfflineQueued extends ConnectionPill {
  final int count;
  const _ConnectionPillOfflineQueued({required this.count, super.key});

  @override
  Color get _bg {
    return DesignColors.white;
  }

  @override
  double get _radius {
    return 18;
  }

  @override
  EdgeInsets get _padding {
    return const EdgeInsets.symmetric(horizontal: 14, vertical: 8);
  }

  @override
  Widget _buildContent(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const _Dot(color: DesignColors.rust, size: 8),
        const SizedBox(width: 8),
        Text(
          'Offline · $count to sync',
          style: DesignFonts.displayStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: DesignColors.ink,
          ),
        ),
      ],
    );
  }
}

class _ConnectionPillRetrying extends ConnectionPill {
  const _ConnectionPillRetrying({super.key});

  @override
  Color get _bg {
    return DesignColors.peach;
  }

  @override
  double get _radius {
    return 14;
  }

  @override
  EdgeInsets get _padding {
    return const EdgeInsets.symmetric(horizontal: 12, vertical: 6);
  }

  @override
  Widget _buildContent(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const _Dot(color: DesignColors.rust, size: 7),
        const SizedBox(width: 6),
        Text(
          'Offline · retrying',
          style: DesignFonts.displayStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: DesignColors.rustDeep,
          ),
        ),
      ],
    );
  }
}

class _ConnectionPillLastSync extends ConnectionPill {
  final String time;
  const _ConnectionPillLastSync({required this.time, super.key});

  @override
  Color get _bg {
    return DesignColors.ground;
  }

  @override
  double get _radius {
    return 14;
  }

  @override
  EdgeInsets get _padding {
    return const EdgeInsets.symmetric(horizontal: 12, vertical: 6);
  }

  @override
  Widget _buildContent(BuildContext context) {
    return Text(
      'Last sync $time',
      style: DesignFonts.displayStyle(
        fontSize: 12,
        color: DesignColors.greyDim,
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  final Color color;
  final double size;
  const _Dot({required this.color, required this.size});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}
