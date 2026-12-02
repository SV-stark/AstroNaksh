import 'package:fluent_ui/fluent_ui.dart' hide Colors;
import 'package:flutter/material.dart' show Colors;
import 'package:jyotish/jyotish.dart';

import '../../core/chart_share_service.dart';
import '../../core/constants.dart';
import '../../data/models.dart';
import '../chart/chart_helpers.dart';
import '../styles.dart';
import 'celestial_widgets.dart';

/// Branded 4:5 Celestial Manuscript poster card summarizing a user's Big 3
/// (Lagna, Moon Rashi, Janma Nakshatra) and active Mahadasha for 1-tap sharing.
class CelestialShareCard extends StatelessWidget {
  const CelestialShareCard({
    super.key,
    required this.data,
    required this.cardKey,
  });

  final CompleteChartData data;
  final GlobalKey cardKey;

  @override
  Widget build(BuildContext context) {
    final birth = data.birthData;
    final name = birth.name.trim().isNotEmpty
        ? birth.name.trim()
        : 'Vedic Chart';
    final lagnaSign = ChartHelpers.getAscendantSign(data.baseChart);
    final moonLon = data.baseChart.planets[Planet.moon]?.longitude ?? 0.0;
    final moonSignNum = ((moonLon / 30).floor() % 12) + 1;
    final moonSign = ChartHelpers.getSignName(moonSignNum);
    final nakIndex = (moonLon / 13.333333).floor() % 27;
    final nakshatra = AppConstants.nakshatras[nakIndex];
    final pada = ((moonLon % 13.333333) / 3.333333).floor() + 1;
    final mahadasha = _currentMahaDasha(DateTime.now());

    const ivoryInk = Color(0xFFFAF7F2);
    const champagneGold = AppStyles.primaryColor;
    final birthDateLine =
        '${ChartHelpers.formatDate(birth.dateTime)}'
        '${birth.place.isNotEmpty ? ' • ${birth.place}' : ''}';

    return RepaintBoundary(
      key: cardKey,
      child: Container(
        width: 340,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF0D1226), Color(0xFF1E284B)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: champagneGold.withValues(alpha: 0.65),
            width: 1.5,
          ),
        ),
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: champagneGold.withValues(alpha: 0.28),
              width: 1,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'ASTRONAKSH • CELESTIAL IDENTITY',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 10,
                  letterSpacing: 2.0,
                  fontWeight: FontWeight.w700,
                  color: champagneGold.withValues(alpha: 0.92),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                name,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppStyles.displayStyle(
                  context,
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                  color: ivoryInk,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                birthDateLine,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppStyles.tabularStyle(
                  context,
                  fontSize: 11.5,
                  color: ivoryInk.withValues(alpha: 0.72),
                ),
              ),
              const SizedBox(height: 18),
              _buildIdentityTile(
                label: 'LAGNA (ASCENDANT)',
                value: lagnaSign,
                icon: FluentIcons.compass_n_w,
                accent: champagneGold,
                ink: ivoryInk,
              ),
              const SizedBox(height: 10),
              _buildIdentityTile(
                label: 'MOON RASHI',
                value: moonSign,
                icon: FluentIcons.clear_night,
                accent: AppStyles.secondaryAccent,
                ink: ivoryInk,
              ),
              const SizedBox(height: 10),
              _buildIdentityTile(
                label: 'JANMA NAKSHATRA',
                value: '$nakshatra (Pada $pada)',
                icon: FluentIcons.favorite_star,
                accent: champagneGold,
                ink: ivoryInk,
              ),
              if (mahadasha != null) ...[
                const SizedBox(height: 14),
                Center(
                  child: CelestialBadge(
                    label: 'Current Mahadasha: ${mahadasha.lord}',
                    icon: FluentIcons.timer,
                    color: champagneGold,
                  ),
                ),
              ],
              const SizedBox(height: 18),
              Container(
                height: 1,
                color: champagneGold.withValues(alpha: 0.22),
              ),
              const SizedBox(height: 10),
              Text(
                'Vedic Jyotish Precision • AstroNaksh',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 10.5,
                  letterSpacing: 0.6,
                  color: ivoryInk.withValues(alpha: 0.65),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildIdentityTile({
    required String label,
    required String value,
    required IconData icon,
    required Color accent,
    required Color ink,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: accent.withValues(alpha: 0.28), width: 1),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: accent),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 9.5,
                    letterSpacing: 1.1,
                    fontWeight: FontWeight.w600,
                    color: accent.withValues(alpha: 0.9),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: ink,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Mahadasha? _currentMahaDasha(DateTime now) {
    for (final period in data.dashaData.vimshottari.mahadashas) {
      if (!now.isBefore(period.startDate) && now.isBefore(period.endDate)) {
        return period;
      }
    }
    return null;
  }
}

/// Presents a live preview of [CelestialShareCard] with 1-tap PNG sharing.
Future<void> showCelestialShareCardDialog(
  BuildContext context,
  CompleteChartData data,
) async {
  final cardKey = GlobalKey();
  final safeName = data.birthData.name.trim().isNotEmpty
      ? data.birthData.name.trim().replaceAll(RegExp(r'\s+'), '_')
      : 'chart';

  await showDialog<void>(
    context: context,
    builder: (dialogContext) => ContentDialog(
      title: Text(
        'Cosmic Identity Card',
        style: AppStyles.displayStyle(
          dialogContext,
          fontSize: 22,
          fontWeight: FontWeight.w700,
        ),
      ),
      content: SingleChildScrollView(
        child: Center(
          child: CelestialShareCard(data: data, cardKey: cardKey),
        ),
      ),
      actions: [
        Button(
          onPressed: () => Navigator.pop(dialogContext),
          child: const Text('Close'),
        ),
        FilledButton(
          onPressed: () async {
            Navigator.pop(dialogContext);
            try {
              await ChartShareService.shareChartImage(
                cardKey,
                filename: '${safeName}_cosmic_card.png',
              );
            } catch (error) {
              if (!context.mounted) return;
              await displayInfoBar(
                context,
                builder: (ctx, close) => InfoBar(
                  title: const Text('Share Failed'),
                  content: Text('$error'),
                  severity: InfoBarSeverity.error,
                  onClose: close,
                ),
              );
            }
          },
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(FluentIcons.share, size: 14),
              SizedBox(width: 6),
              Text('Share Card'),
            ],
          ),
        ),
      ],
    ),
  );
}
