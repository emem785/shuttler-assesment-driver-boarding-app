import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../tokens/colors.dart';
import '../tokens/fonts.dart';

sealed class ProgressRing extends StatelessWidget {
  final double progress;
  const ProgressRing({this.progress = 0.5, super.key});

  const factory ProgressRing.small({
    required String label,
    double progress,
    Key? key,
  }) = _ProgressRingSmall;

  const factory ProgressRing.medium({
    required int count,
    double progress,
    Key? key,
  }) = _ProgressRingMedium;

  double get _size;
  double get _strokeWidth;
  Color get _bg;
  Color get _fg;
  Widget _buildChild(BuildContext context);

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: _size,
      height: _size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: Size(_size, _size),
            painter: _RingPainter(
              bg: _bg,
              fg: _fg,
              strokeWidth: _strokeWidth,
              sweepAngle: progress.clamp(0.0, 1.0) * 2 * math.pi,
            ),
          ),
          _buildChild(context),
        ],
      ),
    );
  }
}

class _ProgressRingSmall extends ProgressRing {
  final String label;
  const _ProgressRingSmall({
    required this.label,
    super.progress,
    super.key,
  });

  @override
  double get _size {
    return 58;
  }

  @override
  double get _strokeWidth {
    return 4;
  }

  @override
  Color get _bg {
    return DesignColors.ground;
  }

  @override
  Color get _fg {
    return DesignColors.rust;
  }

  @override
  Widget _buildChild(BuildContext context) {
    return Text(
      label,
      style: DesignFonts.displayStyle(
        fontSize: 13,
        fontWeight: FontWeight.w700,
        color: DesignColors.ink,
      ),
    );
  }
}

class _ProgressRingMedium extends ProgressRing {
  final int count;
  const _ProgressRingMedium({
    required this.count,
    super.progress,
    super.key,
  });

  @override
  double get _size {
    return 64;
  }

  @override
  double get _strokeWidth {
    return 5;
  }

  @override
  Color get _bg {
    return DesignColors.sage;
  }

  @override
  Color get _fg {
    return DesignColors.rust;
  }

  @override
  Widget _buildChild(BuildContext context) {
    return Text(
      '$count',
      style: DesignFonts.displayStyle(
        fontSize: 18,
        fontWeight: FontWeight.w700,
        color: DesignColors.ink,
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  final Color bg;
  final Color fg;
  final double strokeWidth;
  final double sweepAngle;

  _RingPainter({
    required this.bg,
    required this.fg,
    required this.strokeWidth,
    required this.sweepAngle,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromLTWH(
      strokeWidth / 2,
      strokeWidth / 2,
      size.width - strokeWidth,
      size.height - strokeWidth,
    );
    final bgPaint = Paint()
      ..color = bg
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    canvas.drawOval(rect, bgPaint);

    final fgPaint = Paint()
      ..color = fg
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.butt;
    canvas.drawArc(rect, -math.pi / 2, sweepAngle, false, fgPaint);
  }

  @override
  bool shouldRepaint(_RingPainter old) {
    return old.bg != bg ||
        old.fg != fg ||
        old.strokeWidth != strokeWidth ||
        old.sweepAngle != sweepAngle;
  }
}
