import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../../../core/design_system/design_system.dart';

class BoardingScannerView extends StatelessWidget {
  const BoardingScannerView({
    required this.controller,
    required this.stopName,
    required this.boardedCount,
    required this.totalCount,
    required this.onDetect,
    super.key,
  });

  final MobileScannerController controller;
  final String stopName;
  final int boardedCount;
  final int totalCount;
  final void Function(String code) onDetect;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(32),
      child: SizedBox(
        height: 340,
        child: MobileScanner(
          controller: controller,
          onDetect: (capture) {
            final code = capture.barcodes.firstOrNull?.rawValue;
            if (code != null) onDetect(code);
          },
          overlayBuilder: (context, constraints) {
            return _ScannerOverlay(
              stopName: stopName,
              boardedCount: boardedCount,
              totalCount: totalCount,
            );
          },
        ),
      ),
    );
  }
}

class _ScannerOverlay extends StatelessWidget {
  const _ScannerOverlay({
    required this.stopName,
    required this.boardedCount,
    required this.totalCount,
  });

  final String stopName;
  final int boardedCount;
  final int totalCount;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        _CrosshairOverlay(),
        Positioned(
          top: 14,
          left: 14,
          child: _StopChip(
            stopName: stopName,
            boardedCount: boardedCount,
            totalCount: totalCount,
          ),
        ),
        Positioned(
          bottom: 16,
          left: 0,
          right: 0,
          child: Text(
            'Hold the rider\'s QR inside the frame',
            textAlign: TextAlign.center,
            style: DesignFonts.displayStyle(
              fontSize: 15,
              color: const Color(0xFFD9DEDE),
            ),
          ),
        ),
      ],
    );
  }
}

class _StopChip extends StatelessWidget {
  const _StopChip({
    required this.stopName,
    required this.boardedCount,
    required this.totalCount,
  });

  final String stopName;
  final int boardedCount;
  final int totalCount;

  @override
  Widget build(BuildContext context) {
    final label = stopName.isNotEmpty
        ? '$stopName · $boardedCount/$totalCount'
        : '$boardedCount/$totalCount';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withAlpha(36),
        borderRadius: BorderRadius.circular(DesignRadii.pillLarge),
      ),
      child: Text(
        label,
        style: DesignFonts.displayStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: DesignColors.white,
        ),
      ),
    );
  }
}

class _CrosshairOverlay extends StatelessWidget {
  const _CrosshairOverlay();

  @override
  Widget build(BuildContext context) {
    return CustomPaint(painter: _CrosshairPainter());
  }
}

class _CrosshairPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;

    final outerSize = 210.0;
    final innerSize = 150.0;

    final outerRect = Rect.fromCenter(
      center: Offset(cx, cy),
      width: outerSize,
      height: outerSize,
    );
    final innerRect = Rect.fromCenter(
      center: Offset(cx, cy),
      width: innerSize,
      height: innerSize,
    );

    final dashedPaint = Paint()
      ..color = Colors.white.withAlpha(140)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;

    final solidPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;

    _drawDashedRRect(
      canvas,
      outerRect,
      40,
      dashedPaint,
      dashLength: 10,
      gap: 8,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(innerRect, const Radius.circular(28)),
      solidPaint,
    );
  }

  void _drawDashedRRect(
    Canvas canvas,
    Rect rect,
    double radius,
    Paint paint, {
    required double dashLength,
    required double gap,
  }) {
    final path = Path()
      ..addRRect(RRect.fromRectAndRadius(rect, Radius.circular(radius)));

    final metrics = path.computeMetrics().first;
    final total = metrics.length;
    var distance = 0.0;

    while (distance < total) {
      final end = (distance + dashLength).clamp(0.0, total);
      canvas.drawPath(metrics.extractPath(distance, end), paint);
      distance += dashLength + gap;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return false;
  }
}
