import 'dart:math' as math;

import 'package:fluent_ui/fluent_ui.dart' hide Colors;
import 'package:flutter/material.dart' show Colors;

import '../../core/utils/formatters.dart';
import '../../data/models.dart';
import '../../logic/panchang_service.dart';
import '../styles.dart';
import 'celestial_widgets.dart';

class PanchangDailyWidget extends StatefulWidget {
  const PanchangDailyWidget({
    super.key,
    this.currentLocation,
    this.onExplorePanchang,
  });

  final Location? currentLocation;
  final VoidCallback? onExplorePanchang;

  @override
  State<PanchangDailyWidget> createState() => _PanchangDailyWidgetState();
}

class _PanchangDailyWidgetState extends State<PanchangDailyWidget> {
  final PanchangService _panchangaService = PanchangService();
  PanchangResult? _todayPanchang;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadPanchang();
  }

  Future<void> _loadPanchang() async {
    try {
      final loc =
          widget.currentLocation ??
          const Location(
            latitude: 28.6139,
            longitude: 77.2090,
          ); // Default Delhi
      final result = await _panchangaService.getPanchang(DateTime.now(), loc);
      if (mounted) {
        setState(() {
          _todayPanchang = result;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return _buildLoadingSkeleton();
    }

    if (_todayPanchang == null) {
      return const SizedBox.shrink();
    }

    final p = _todayPanchang!;
    final isDark = AppStyles.isDark(context);
    final isShukla = p.tithiNumber <= 15;
    final pakshaLabel = isShukla ? 'Shukla Paksha' : 'Krishna Paksha';
    final heroColors = isDark
        ? const [Color(0xFF121830), Color(0xFF1E284B)]
        : const [Color(0xFF1B2344), Color(0xFF293566)];
    const ivoryInk = Color(0xFFFAF7F2);
    const champagneGold = AppStyles.primaryColor;

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: heroColors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: champagneGold.withValues(alpha: 0.38),
          width: 1,
        ),
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 14,
            runSpacing: 12,
            crossAxisAlignment: WrapCrossAlignment.center,
            alignment: WrapAlignment.spaceBetween,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: 52,
                    height: 52,
                    child: CustomPaint(
                      painter: _MoonPhasePainter(
                        tithiNumber: p.tithiNumber,
                        glowColor: champagneGold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Flexible(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          spacing: 10,
                          runSpacing: 6,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(
                              "Today's Sky",
                              style: AppStyles.displayStyle(
                                context,
                                fontSize: 25,
                                fontWeight: FontWeight.w700,
                                color: ivoryInk,
                              ),
                            ),
                            CelestialBadge(
                              label: pakshaLabel,
                              color: champagneGold,
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${AppFormatters.formatDate(DateTime.now())} • ${p.vara}',
                          style: AppStyles.tabularStyle(
                            context,
                            fontSize: 12.5,
                            color: ivoryInk.withValues(alpha: 0.78),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              if (widget.onExplorePanchang != null)
                HyperlinkButton(
                  onPressed: widget.onExplorePanchang,
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Full Panchang',
                        style: TextStyle(
                          color: champagneGold,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(width: 4),
                      Icon(
                        FluentIcons.chevron_right,
                        size: 12,
                        color: champagneGold,
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 18),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              _buildInfoTile('Tithi', p.tithi, ivoryInk, champagneGold),
              _buildInfoTile('Nakshatra', p.nakshatra, ivoryInk, champagneGold),
              _buildInfoTile('Yoga', p.yoga, ivoryInk, champagneGold),
              _buildInfoTile('Karana', p.karana, ivoryInk, champagneGold),
            ],
          ),
          if (p.sunrise != null || p.sunset != null) ...[
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: champagneGold.withValues(alpha: 0.18),
                  width: 1,
                ),
              ),
              child: Wrap(
                spacing: 10,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  if (p.sunrise != null)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          FluentIcons.sunny,
                          size: 13,
                          color: champagneGold,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'Sunrise ${p.sunrise}',
                          style: AppStyles.tabularStyle(
                            context,
                            fontSize: 12,
                            color: ivoryInk.withValues(alpha: 0.85),
                          ),
                        ),
                      ],
                    ),
                  if (p.sunset != null)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          FluentIcons.clear_night,
                          size: 13,
                          color: AppStyles.secondaryAccent,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'Sunset ${p.sunset}',
                          style: AppStyles.tabularStyle(
                            context,
                            fontSize: 12,
                            color: ivoryInk.withValues(alpha: 0.85),
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildLoadingSkeleton() {
    return const CelestialCard(
      borderRadius: 16,
      padding: EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CelestialShimmer(width: 52, height: 52, borderRadius: 26),
              SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CelestialShimmer(width: 160, height: 22),
                    SizedBox(height: 8),
                    CelestialShimmer(width: 120, height: 12),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 18),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              CelestialShimmer(width: 130, height: 52, borderRadius: 10),
              CelestialShimmer(width: 130, height: 52, borderRadius: 10),
              CelestialShimmer(width: 130, height: 52, borderRadius: 10),
              CelestialShimmer(width: 130, height: 52, borderRadius: 10),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInfoTile(
    String label,
    String value,
    Color textColor,
    Color accentColor,
  ) {
    return Container(
      constraints: const BoxConstraints(minWidth: 124),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: accentColor.withValues(alpha: 0.22),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label.toUpperCase(),
            style: TextStyle(
              color: accentColor.withValues(alpha: 0.9),
              fontSize: 10,
              fontWeight: FontWeight.w600,
              letterSpacing: 1.1,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              color: textColor,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

/// Paints an approximate lunar phase disc from a 1..30 Tithi index.
class _MoonPhasePainter extends CustomPainter {
  const _MoonPhasePainter({
    required this.tithiNumber,
    required this.glowColor,
  });

  final int tithiNumber;
  final Color glowColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 4;
    final clamped = tithiNumber.clamp(1, 30);

    // Outer subtle gold halo
    canvas.drawCircle(
      center,
      radius + 2,
      Paint()
        ..color = glowColor.withValues(alpha: 0.28)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );

    // Dark lunar disc
    canvas.drawCircle(
      center,
      radius,
      Paint()..color = const Color(0xFF0A0E1C),
    );

    // Illumination fraction: 0 at Amavasya (30), 1 at Purnima (15)
    final isWaxing = clamped <= 15;
    final illumination = isWaxing ? clamped / 15.0 : (30 - clamped) / 15.0;

    if (illumination > 0.02) {
      final litPaint = Paint()..color = const Color(0xFFF6E7C1);
      final discRect = Rect.fromCircle(center: center, radius: radius);

      canvas.save();
      canvas.clipPath(Path()..addOval(discRect));

      // Draw half-disc on waxing (right) or waning (left) side
      final halfPath = Path()
        ..addArc(discRect, isWaxing ? -math.pi / 2 : math.pi / 2, math.pi)
        ..close();
      canvas.drawPath(halfPath, litPaint);

      // Adjust terminator ellipse for crescent vs gibbous
      final terminatorWidth = (illumination * 2 - 1).abs() * radius;
      final terminatorRect = Rect.fromCenter(
        center: center,
        width: math.max(0.5, terminatorWidth * 2),
        height: radius * 2,
      );
      if (illumination >= 0.5) {
        canvas.drawOval(terminatorRect, litPaint);
      } else {
        canvas.drawOval(
          terminatorRect,
          Paint()..color = const Color(0xFF0A0E1C),
        );
      }

      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _MoonPhasePainter oldDelegate) {
    return oldDelegate.tithiNumber != tithiNumber ||
        oldDelegate.glowColor != glowColor;
  }
}
