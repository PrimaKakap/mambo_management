//lib/core/widgets/charts/rekap_donut_chart.dart
import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../pages/rekap/bloc/rekap_state.dart';

class RekapDonutChart extends StatelessWidget {
  final List<CategoryRecapSummary> summaries;
  final double size;
  final Color emptyRingColor;

  const RekapDonutChart({
    super.key,
    required this.summaries,
    this.size = 195,
    required this.emptyRingColor,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _DonutChartPainter(
          summaries: summaries,
          emptyRingColor: emptyRingColor,
        ),
      ),
    );
  }
}

class _DonutChartPainter extends CustomPainter {
  final List<CategoryRecapSummary> summaries;
  final Color emptyRingColor;

  _DonutChartPainter({
    required this.summaries,
    required this.emptyRingColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final strokeWidth = size.width * 0.22;
    final radius = (size.width - strokeWidth) / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);

    if (summaries.isEmpty) {
      final emptyPaint = Paint()
        ..color = emptyRingColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth;
      canvas.drawCircle(center, radius, emptyPaint);
      return;
    }

    double startAngle = -math.pi / 2; // Mulai dari arah jam 12
    for (final item in summaries) {
      final sweepAngle = (item.percentage / 100.0) * 2 * math.pi;
      if (sweepAngle <= 0) continue;

      final paint = Paint()
        ..color = item.color
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.butt;

      canvas.drawArc(rect, startAngle, sweepAngle, false, paint);
      startAngle += sweepAngle;
    }
  }

  @override
  bool shouldRepaint(covariant _DonutChartPainter oldDelegate) =>
      oldDelegate.summaries != summaries ||
      oldDelegate.emptyRingColor != emptyRingColor;
}