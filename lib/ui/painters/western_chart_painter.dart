import 'dart:math' as math;

import 'package:fluent_ui/fluent_ui.dart';

import '../../core/chart_customization.dart';

/// Draws a circular 12-house Western zodiac wheel with the Ascendant on the
/// left (9 o'clock) horizon axis and houses running counter-clockwise.
class WesternChartPainter extends CustomPainter {
  WesternChartPainter({
    required this.planetsBySign,
    required this.ascendantSign,
    required this.colors,
    this.hoveredHouse,
    this.selectedHouse,
    this.showSigns = true,
    this.showHouses = true,
    this.planetTextScale = 1.0,
  });

  final Map<int, List<String>> planetsBySign;
  final int ascendantSign; // 1-12
  final ChartColors colors;
  final int? hoveredHouse;
  final int? selectedHouse;
  final bool showSigns;
  final bool showHouses;
  final double planetTextScale;

  static const _signAbbr = [
    'Ar',
    'Ta',
    'Ge',
    'Ca',
    'Le',
    'Vi',
    'Li',
    'Sc',
    'Sg',
    'Cp',
    'Aq',
    'Pi',
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final outerR = math.min(size.width, size.height) / 2 - 6;
    final signRingR = outerR * 0.78;
    final innerR = outerR * 0.34;

    final borderPaint = Paint()
      ..color = colors.houseBorder
      ..strokeWidth = 1.2
      ..style = PaintingStyle.stroke;

    if (showHouses) {
      canvas.drawCircle(center, outerR, borderPaint);
      canvas.drawCircle(center, signRingR, borderPaint);
      canvas.drawCircle(center, innerR, borderPaint);
    }

    // 12 sectors: House 1 starts at pi (9 o'clock) and proceeds counter-clockwise
    const sectorSweep = -math.pi / 6;
    for (var houseIdx = 0; houseIdx < 12; houseIdx++) {
      final startAngle = math.pi + houseIdx * sectorSweep;
      final midAngle = startAngle + sectorSweep / 2;
      final signNum = ((ascendantSign - 1 + houseIdx) % 12) + 1;
      final isHighlighted =
          selectedHouse == houseIdx || hoveredHouse == houseIdx;

      if (isHighlighted) {
        final sectorPath = Path()
          ..moveTo(
            center.dx + innerR * math.cos(startAngle),
            center.dy + innerR * math.sin(startAngle),
          )
          ..arcTo(
            Rect.fromCircle(center: center, radius: signRingR),
            startAngle,
            sectorSweep,
            false,
          )
          ..arcTo(
            Rect.fromCircle(center: center, radius: innerR),
            startAngle + sectorSweep,
            -sectorSweep,
            false,
          )
          ..close();
        canvas.drawPath(
          sectorPath,
          Paint()
            ..color = colors.houseBorder.withAlpha(32)
            ..style = PaintingStyle.fill,
        );
      }

      if (showHouses) {
        canvas.drawLine(
          Offset(
            center.dx + innerR * math.cos(startAngle),
            center.dy + innerR * math.sin(startAngle),
          ),
          Offset(
            center.dx + outerR * math.cos(startAngle),
            center.dy + outerR * math.sin(startAngle),
          ),
          borderPaint,
        );
      }

      // Sign abbreviation in outer zodiac ring
      if (showSigns) {
        final signR = (outerR + signRingR) / 2;
        final signCenter = Offset(
          center.dx + signR * math.cos(midAngle),
          center.dy + signR * math.sin(midAngle),
        );
        final isAsc = houseIdx == 0;
        final signTp = TextPainter(
          text: TextSpan(
            text: isAsc ? '${_signAbbr[signNum - 1]}*' : _signAbbr[signNum - 1],
            style: TextStyle(
              color: isAsc ? colors.ascendantMarker : colors.houseBorder,
              fontSize: (9.5 * planetTextScale).clamp(7.5, 13.0),
              fontWeight: isAsc ? FontWeight.w700 : FontWeight.w600,
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        signTp.paint(
          canvas,
          Offset(
            signCenter.dx - signTp.width / 2,
            signCenter.dy - signTp.height / 2,
          ),
        );
      }

      // Planets inside the house ring
      final planets = planetsBySign[signNum] ?? const [];
      if (planets.isNotEmpty) {
        final planetR = (signRingR + innerR) / 2;
        final planetCenter = Offset(
          center.dx + planetR * math.cos(midAngle),
          center.dy + planetR * math.sin(midAngle),
        );
        final tp = TextPainter(
          text: TextSpan(
            text: planets.join('\n'),
            style: TextStyle(
              color: colors.planetText,
              fontSize: (8.8 * planetTextScale).clamp(7.0, 12.5),
              fontWeight: FontWeight.w600,
              height: 1.15,
            ),
          ),
          textAlign: TextAlign.center,
          textDirection: TextDirection.ltr,
        )..layout(maxWidth: outerR * 0.34);

        tp.paint(
          canvas,
          Offset(
            planetCenter.dx - tp.width / 2,
            planetCenter.dy - tp.height / 2,
          ),
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant WesternChartPainter oldDelegate) {
    return oldDelegate.planetsBySign != planetsBySign ||
        oldDelegate.ascendantSign != ascendantSign ||
        oldDelegate.hoveredHouse != hoveredHouse ||
        oldDelegate.selectedHouse != selectedHouse ||
        oldDelegate.showSigns != showSigns ||
        oldDelegate.showHouses != showHouses ||
        oldDelegate.planetTextScale != planetTextScale;
  }
}
