import 'package:fluent_ui/fluent_ui.dart';
import 'package:jyotish/strength.dart';

import '../../data/models.dart';
import '../styles.dart';
import '../utils/responsive_helper.dart';
import '../widgets/celestial_widgets.dart';

/// Displays Baladi, Jagratadi, and Deeptadi planetary states (Graha Avastha).
class GrahaAvasthaScreen extends StatelessWidget {
  const GrahaAvasthaScreen({super.key, required this.chartData});

  final CompleteChartData chartData;

  @override
  Widget build(BuildContext context) {
    final avasthas = GrahaAvasthaService().calculateAllAvasthas(
      chartData.baseChart,
    );
    final accent = AppStyles.accentOf(context);

    return ScaffoldPage(
      header: PageHeader(
        title: Text(
          'Graha Avastha (Planetary States)',
          style: AppStyles.displayStyle(
            context,
            fontSize: 24,
            fontWeight: FontWeight.w700,
          ),
        ),
        leading: IconButton(
          icon: const Icon(FluentIcons.back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      content: ListView(
        padding: context.responsiveBodyPadding,
        children: [
          CelestialCard(
            accentBorder: true,
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(FluentIcons.info, size: 18, color: accent),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Avasthas reveal how effectively each planet can deliver its results: '
                    'Baladi (age vitality), Jagratadi (awareness state), and Deeptadi (dignity mood).',
                    style: FluentTheme.of(context).typography.body,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;
              final columns = width >= 720 ? 2 : 1;
              const spacing = 12.0;
              final cardWidth = (width - spacing * (columns - 1)) / columns;

              return Wrap(
                spacing: spacing,
                runSpacing: spacing,
                children: avasthas.entries.map((entry) {
                  final planet = entry.key;
                  final avastha = entry.value;
                  final pct = (avastha.effectStrength * 100).round().clamp(
                    0,
                    100,
                  );
                  final tone = pct >= 75
                      ? AppStyles.beneficColor
                      : pct >= 45
                      ? accent
                      : AppStyles.maleficColor;

                  return SizedBox(
                    width: cardWidth,
                    child: CelestialCard(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  planet.displayName,
                                  style: AppStyles.displayStyle(
                                    context,
                                    fontSize: 20,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              CelestialBadge(
                                label: '$pct% Effect',
                                color: tone,
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: Container(
                              height: 6,
                              width: double.infinity,
                              color: AppStyles.borderOf(context),
                              alignment: Alignment.centerLeft,
                              child: FractionallySizedBox(
                                widthFactor: avastha.effectStrength.clamp(
                                  0.0,
                                  1.0,
                                ),
                                child: Container(color: tone),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: [
                              CelestialBadge(
                                label:
                                    'Baladi: ${avastha.baladi.sanskrit} (${avastha.baladi.english})',
                                color: AppStyles.neutralColor,
                              ),
                              CelestialBadge(
                                label:
                                    'Jagratadi: ${avastha.jagratadi.sanskrit} (${avastha.jagratadi.english})',
                                color: AppStyles.lavenderTone,
                              ),
                              CelestialBadge(
                                label:
                                    'Deeptadi: ${avastha.deeptadi.sanskrit} (${avastha.deeptadi.english})',
                                color: accent,
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Text(
                            avastha.description,
                            style: FluentTheme.of(context).typography.caption,
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              );
            },
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}
