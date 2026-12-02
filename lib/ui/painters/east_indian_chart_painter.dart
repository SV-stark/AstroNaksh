import 'package:fluent_ui/fluent_ui.dart';

import '../../core/chart_customization.dart';

/// Draws a traditional East Indian (Bengali / Odia) 3x3 grid chart with
/// corner diagonals splitting the four corner cells into 12 fixed-sign regions.
class EastIndianChartPainter extends CustomPainter {
  EastIndianChartPainter({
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
    final w = size.width;
    final h = size.height;
    final c = w / 3;
    final r = h / 3;

    final borderPaint = Paint()
      ..color = colors.houseBorder
      ..strokeWidth = 1.2
      ..style = PaintingStyle.stroke;

    if (showHouses) {
      canvas.drawRect(Rect.fromLTWH(0, 0, w, h), borderPaint);
      // Inner 3x3 grid lines
      canvas.drawLine(Offset(c, 0), Offset(c, h), borderPaint);
      canvas.drawLine(Offset(c * 2, 0), Offset(c * 2, h), borderPaint);
      canvas.drawLine(Offset(0, r), Offset(w, r), borderPaint);
      canvas.drawLine(Offset(0, r * 2), Offset(w, r * 2), borderPaint);

      // Corner diagonals
      canvas.drawLine(const Offset(0, 0), Offset(c, r), borderPaint);
      canvas.drawLine(Offset(w, 0), Offset(c * 2, r), borderPaint);
      canvas.drawLine(Offset(0, h), Offset(c, r * 2), borderPaint);
      canvas.drawLine(Offset(w, h), Offset(c * 2, r * 2), borderPaint);
    }

    // Centers for signs 1..12 (Aries = top-center, counter-clockwise)
    final centers = <Offset>[
      Offset(c * 1.5, r * 0.5), // 1: Aries (top-center)
      Offset(c * 0.65, r * 0.30), // 2: Taurus (top-left upper)
      Offset(c * 0.30, r * 0.65), // 3: Gemini (top-left lower)
      Offset(c * 0.5, r * 1.5), // 4: Cancer (mid-left)
      Offset(c * 0.30, r * 2.35), // 5: Leo (bottom-left upper)
      Offset(c * 0.65, r * 2.70), // 6: Virgo (bottom-left lower)
      Offset(c * 1.5, r * 2.5), // 7: Libra (bottom-center)
      Offset(c * 2.35, r * 2.70), // 8: Scorpio (bottom-right lower)
      Offset(c * 2.70, r * 2.35), // 9: Sagittarius (bottom-right upper)
      Offset(c * 2.5, r * 1.5), // 10: Capricorn (mid-right)
      Offset(c * 2.70, r * 0.65), // 11: Aquarius (top-right lower)
      Offset(c * 2.35, r * 0.30), // 12: Pisces (top-right upper)
    ];

    for (var signIdx = 0; signIdx < 12; signIdx++) {
      final signNum = signIdx + 1;
      final houseIndex = (signNum - ascendantSign + 12) % 12;
      final isHighlighted =
          selectedHouse == houseIndex || hoveredHouse == houseIndex;
      final center = centers[signIdx];

      if (isHighlighted) {
        canvas.drawCircle(
          center,
          c * 0.28,
          Paint()
            ..color = colors.houseBorder.withAlpha(28)
            ..style = PaintingStyle.fill,
        );
      }

      final isAsc = signNum == ascendantSign;
      final labelParts = <String>[
        if (showSigns) _signAbbr[signIdx],
        if (isAsc) 'Asc',
      ];
      final planets = planetsBySign[signNum] ?? const [];
      final text = [
        if (labelParts.isNotEmpty) labelParts.join(' '),
        if (planets.isNotEmpty) planets.join(' '),
      ].join('\n');

      if (text.isNotEmpty) {
        final tp = TextPainter(
          text: TextSpan(
            text: text,
            style: TextStyle(
              color: isAsc ? colors.ascendantMarker : colors.planetText,
              fontSize: (9.5 * planetTextScale).clamp(7.5, 14.0),
              fontWeight: isAsc ? FontWeight.w700 : FontWeight.w500,
              height: 1.2,
            ),
          ),
          textAlign: TextAlign.center,
          textDirection: TextDirection.ltr,
        )..layout(maxWidth: c * 0.85);

        tp.paint(
          canvas,
          Offset(center.dx - tp.width / 2, center.dy - tp.height / 2),
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant EastIndianChartPainter oldDelegate) {
    return oldDelegate.planetsBySign != planetsBySign ||
        oldDelegate.ascendantSign != ascendantSign ||
        oldDelegate.hoveredHouse != hoveredHouse ||
        oldDelegate.selectedHouse != selectedHouse ||
        oldDelegate.showSigns != showSigns ||
        oldDelegate.showHouses != showHouses ||
        oldDelegate.planetTextScale != planetTextScale;
  }
}
