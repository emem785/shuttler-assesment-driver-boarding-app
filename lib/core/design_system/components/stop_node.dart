import 'package:material_ui/material_ui.dart';

import '../tokens/colors.dart';
import '../tokens/fonts.dart';

sealed class StopNode extends StatelessWidget {
  const StopNode({super.key});

  const factory StopNode.done({
    required String number,
    required String name,
    required String time,
    Key? key,
  }) = _StopNodeDone;

  const factory StopNode.current({
    required String number,
    required String name,
    required String detail,
    Key? key,
  }) = _StopNodeCurrent;

  const factory StopNode.next({
    required String name,
    required String eta,
    Key? key,
  }) = _StopNodeNext;

  const factory StopNode.last({
    required String name,
    required String eta,
    Key? key,
  }) = _StopNodeLast;

  _StopDot get _dot;
  _LineStyle get _lineStyle;
  String get _name;
  Color get _nameColor;
  FontWeight get _nameWeight;
  String get _detail;
  Widget? get _badge {
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final trailing = _badge;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 28,
            child: Column(
              children: [
                _dot,
                if (_lineStyle != _LineStyle.none)
                  Expanded(child: _StopLine(style: _lineStyle)),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    _name,
                    style: DesignFonts.displayStyle(
                      fontSize: 14,
                      fontWeight: _nameWeight,
                      color: _nameColor,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    _detail,
                    style: DesignFonts.displayStyle(
                      fontSize: 11,
                      color: DesignColors.grey,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (trailing != null) ...[
            const SizedBox(width: 8),
            Align(alignment: Alignment.center, child: trailing),
          ],
        ],
      ),
    );
  }
}

enum _LineStyle { solid, dashed, none }

class _StopNodeDone extends StopNode {
  final String number;
  final String name;
  final String time;
  const _StopNodeDone({
    required this.number,
    required this.name,
    required this.time,
    super.key,
  });

  @override
  _StopDot get _dot {
    return _StopDot(
      size: 18,
      fill: DesignColors.grey,
      ring: DesignColors.grey,
      label: number,
    );
  }

  @override
  _LineStyle get _lineStyle {
    return _LineStyle.solid;
  }

  @override
  String get _name {
    return name;
  }

  @override
  Color get _nameColor {
    return DesignColors.grey;
  }

  @override
  FontWeight get _nameWeight {
    return FontWeight.w500;
  }

  @override
  String get _detail {
    return time;
  }
}

class _StopNodeCurrent extends StopNode {
  final String number;
  final String name;
  final String detail;
  const _StopNodeCurrent({
    required this.number,
    required this.name,
    required this.detail,
    super.key,
  });

  @override
  _StopDot get _dot {
    return _StopDot(
      size: 28,
      fill: DesignColors.rust,
      ring: DesignColors.peach,
      label: number,
    );
  }

  @override
  _LineStyle get _lineStyle {
    return _LineStyle.dashed;
  }

  @override
  String get _name {
    return name;
  }

  @override
  Color get _nameColor {
    return DesignColors.ink;
  }

  @override
  FontWeight get _nameWeight {
    return FontWeight.w700;
  }

  @override
  String get _detail {
    return detail;
  }

  @override
  Widget? get _badge {
    return const _HereBadge();
  }
}

class _StopNodeNext extends StopNode {
  final String name;
  final String eta;
  const _StopNodeNext({
    required this.name,
    required this.eta,
    super.key,
  });

  @override
  _StopDot get _dot {
    return const _StopDot(
      size: 18,
      fill: DesignColors.white,
      ring: DesignColors.greyLine,
      label: '',
    );
  }

  @override
  _LineStyle get _lineStyle {
    return _LineStyle.dashed;
  }

  @override
  String get _name {
    return name;
  }

  @override
  Color get _nameColor {
    return DesignColors.ink;
  }

  @override
  FontWeight get _nameWeight {
    return FontWeight.w500;
  }

  @override
  String get _detail {
    return 'ETA $eta';
  }
}

class _StopNodeLast extends StopNode {
  final String name;
  final String eta;
  const _StopNodeLast({
    required this.name,
    required this.eta,
    super.key,
  });

  @override
  _StopDot get _dot {
    return const _StopDot(
      size: 18,
      fill: DesignColors.white,
      ring: DesignColors.greyLine,
      label: '',
    );
  }

  @override
  _LineStyle get _lineStyle {
    return _LineStyle.none;
  }

  @override
  String get _name {
    return name;
  }

  @override
  Color get _nameColor {
    return DesignColors.ink;
  }

  @override
  FontWeight get _nameWeight {
    return FontWeight.w500;
  }

  @override
  String get _detail {
    return 'ETA $eta';
  }
}

class _StopDot extends StatelessWidget {
  final double size;
  final Color fill;
  final Color ring;
  final String label;
  const _StopDot({
    required this.size,
    required this.fill,
    required this.ring,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: fill,
        shape: BoxShape.circle,
        border: Border.all(color: ring, width: 3),
      ),
      child: Text(
        label,
        style: DesignFonts.displayStyle(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          color: DesignColors.white,
        ),
      ),
    );
  }
}

class _StopLine extends StatelessWidget {
  final _LineStyle style;
  const _StopLine({required this.style});

  @override
  Widget build(BuildContext context) {
    if (style == _LineStyle.dashed) {
      return CustomPaint(
        painter: _DashedLinePainter(color: DesignColors.greyLine),
        child: const SizedBox(width: 2, height: double.infinity),
      );
    }
    return Container(width: 2, color: DesignColors.greyLine);
  }
}

class _DashedLinePainter extends CustomPainter {
  final Color color;
  _DashedLinePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    const dash = 4.0;
    const gap = 3.0;
    final paint = Paint()
      ..color = color
      ..strokeWidth = size.width
      ..strokeCap = StrokeCap.butt;
    double y = 0;
    final x = size.width / 2;
    while (y < size.height) {
      canvas.drawLine(Offset(x, y), Offset(x, y + dash), paint);
      y += dash + gap;
    }
  }

  @override
  bool shouldRepaint(_DashedLinePainter old) {
    return old.color != color;
  }
}

class _HereBadge extends StatelessWidget {
  const _HereBadge();

  @override
  Widget build(BuildContext context) {
    return Text(
      'HERE',
      style: DesignFonts.displayStyle(
        fontSize: 10,
        fontWeight: FontWeight.w700,
        color: DesignColors.rustMid,
        letterSpacing: 0.5,
      ),
    );
  }
}
