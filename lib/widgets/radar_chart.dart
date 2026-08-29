import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../models/brew_model.dart';

class RadarTasteChart extends StatelessWidget {
  final TasteProfile profile;
  final double size;

  const RadarTasteChart({
    super.key,
    required this.profile,
    this.size = 180,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _RadarChartPainter(profile: profile),
      ),
    );
  }
}

class _RadarChartPainter extends CustomPainter {
  final TasteProfile profile;

  _RadarChartPainter({required this.profile});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 24;

    final values = [
      profile.acidity,
      profile.sweetness,
      profile.body,
      profile.clarity,
      profile.aftertaste,
    ];

    final labels = ['ACIDITY', 'SWEET', 'BODY', 'CLARITY', 'AFTER'];

    final bgPaint = Paint()
      ..color = const Color(0xFFE8DED4)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    // Draw 4 Concentric Pentagons
    for (int level = 1; level <= 4; level++) {
      final levelRadius = radius * (level / 4.0);
      final path = Path();
      for (int i = 0; i < 5; i++) {
        final angle = (i * 72 - 90) * math.pi / 180;
        final x = center.dx + levelRadius * math.cos(angle);
        final y = center.dy + levelRadius * math.sin(angle);
        if (i == 0) {
          path.moveTo(x, y);
        } else {
          path.lineTo(x, y);
        }
      }
      path.close();
      canvas.drawPath(path, bgPaint);
    }

    // Draw Axis Spokes and Labels
    final textPainter = TextPainter(textDirection: TextDirection.ltr);
    final spokePaint = Paint()
      ..color = const Color(0xFFD5C9BD)
      ..strokeWidth = 1;

    for (int i = 0; i < 5; i++) {
      final angle = (i * 72 - 90) * math.pi / 180;
      final x = center.dx + radius * math.cos(angle);
      final y = center.dy + radius * math.sin(angle);
      canvas.drawLine(center, Offset(x, y), spokePaint);

      final labelRadius = radius + 14;
      final lx = center.dx + labelRadius * math.cos(angle);
      final ly = center.dy + labelRadius * math.sin(angle);

      textPainter.text = TextSpan(
        text: labels[i],
        style: const TextStyle(
          fontSize: 8,
          fontWeight: FontWeight.w800,
          color: Color(0xFF806F63),
          letterSpacing: 0.5,
        ),
      );
      textPainter.layout();
      textPainter.paint(
        canvas,
        Offset(lx - textPainter.width / 2, ly - textPainter.height / 2),
      );
    }

    // Draw Profile Data Polygon
    final dataPath = Path();
    for (int i = 0; i < 5; i++) {
      final val = (values[i] / 5.0).clamp(0.2, 1.0);
      final angle = (i * 72 - 90) * math.pi / 180;
      final x = center.dx + (radius * val) * math.cos(angle);
      final y = center.dy + (radius * val) * math.sin(angle);
      if (i == 0) {
        dataPath.moveTo(x, y);
      } else {
        dataPath.lineTo(x, y);
      }
    }
    dataPath.close();

    final fillPaint = Paint()
      ..color = const Color(0xFF5C4033).withOpacity(0.25)
      ..style = PaintingStyle.fill;
    canvas.drawPath(dataPath, fillPaint);

    final borderPaint = Paint()
      ..color = const Color(0xFF5C4033)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;
    canvas.drawPath(dataPath, borderPaint);
  }

  @override
  bool shouldRepaint(covariant _RadarChartPainter oldDelegate) => true;
}

// DUAL-PROFILE COMPARATIVE RADAR CHART
class ComparativeRadarChart extends StatelessWidget {
  final TasteProfile profileA;
  final TasteProfile profileB;
  final Color colorA;
  final Color colorB;
  final double size;

  const ComparativeRadarChart({
    super.key,
    required this.profileA,
    required this.profileB,
    this.colorA = const Color(0xFF5C4033),
    this.colorB = const Color(0xFF4F7CAC),
    this.size = 200,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _ComparativeRadarPainter(
          profileA: profileA,
          profileB: profileB,
          colorA: colorA,
          colorB: colorB,
        ),
      ),
    );
  }
}

class _ComparativeRadarPainter extends CustomPainter {
  final TasteProfile profileA;
  final TasteProfile profileB;
  final Color colorA;
  final Color colorB;

  _ComparativeRadarPainter({
    required this.profileA,
    required this.profileB,
    required this.colorA,
    required this.colorB,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 24;

    final valuesA = [
      profileA.acidity,
      profileA.sweetness,
      profileA.body,
      profileA.clarity,
      profileA.aftertaste,
    ];

    final valuesB = [
      profileB.acidity,
      profileB.sweetness,
      profileB.body,
      profileB.clarity,
      profileB.aftertaste,
    ];

    final labels = ['ACIDITY', 'SWEET', 'BODY', 'CLARITY', 'AFTER'];

    final bgPaint = Paint()
      ..color = const Color(0xFFE8DED4)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    for (int level = 1; level <= 4; level++) {
      final levelRadius = radius * (level / 4.0);
      final path = Path();
      for (int i = 0; i < 5; i++) {
        final angle = (i * 72 - 90) * math.pi / 180;
        final x = center.dx + levelRadius * math.cos(angle);
        final y = center.dy + levelRadius * math.sin(angle);
        if (i == 0) {
          path.moveTo(x, y);
        } else {
          path.lineTo(x, y);
        }
      }
      path.close();
      canvas.drawPath(path, bgPaint);
    }

    final textPainter = TextPainter(textDirection: TextDirection.ltr);
    final spokePaint = Paint()
      ..color = const Color(0xFFD5C9BD)
      ..strokeWidth = 1;

    for (int i = 0; i < 5; i++) {
      final angle = (i * 72 - 90) * math.pi / 180;
      final x = center.dx + radius * math.cos(angle);
      final y = center.dy + radius * math.sin(angle);
      canvas.drawLine(center, Offset(x, y), spokePaint);

      final labelRadius = radius + 14;
      final lx = center.dx + labelRadius * math.cos(angle);
      final ly = center.dy + labelRadius * math.sin(angle);

      textPainter.text = TextSpan(
        text: labels[i],
        style: const TextStyle(
          fontSize: 8,
          fontWeight: FontWeight.w800,
          color: Color(0xFF806F63),
          letterSpacing: 0.5,
        ),
      );
      textPainter.layout();
      textPainter.paint(
        canvas,
        Offset(lx - textPainter.width / 2, ly - textPainter.height / 2),
      );
    }

    // Profile A Polygon
    _drawPolygon(canvas, center, radius, valuesA, colorA);
    // Profile B Polygon
    _drawPolygon(canvas, center, radius, valuesB, colorB);
  }

  void _drawPolygon(
    Canvas canvas,
    Offset center,
    double radius,
    List<double> values,
    Color color,
  ) {
    final path = Path();
    for (int i = 0; i < 5; i++) {
      final val = (values[i] / 5.0).clamp(0.2, 1.0);
      final angle = (i * 72 - 90) * math.pi / 180;
      final x = center.dx + (radius * val) * math.cos(angle);
      final y = center.dy + (radius * val) * math.sin(angle);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();

    final fillPaint = Paint()
      ..color = color.withOpacity(0.2)
      ..style = PaintingStyle.fill;
    canvas.drawPath(path, fillPaint);

    final borderPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;
    canvas.drawPath(path, borderPaint);
  }

  @override
  bool shouldRepaint(covariant _ComparativeRadarPainter oldDelegate) => true;
}