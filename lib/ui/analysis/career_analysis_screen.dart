import 'package:fluent_ui/fluent_ui.dart';
import 'package:jyotish/analysis.dart';
import 'package:jyotish/core.dart';

import '../../data/models.dart';
import '../styles.dart';
import '../utils/responsive_helper.dart';
import '../widgets/celestial_widgets.dart';

/// Displays D-10 (Dashamsha) career and vocation analysis.
class CareerAnalysisScreen extends StatelessWidget {
  const CareerAnalysisScreen({super.key, required this.chartData});

  final CompleteChartData chartData;

  @override
  Widget build(BuildContext context) {
    final d10 = DivisionalChartService().calculateDivisionalChart(
      chartData.baseChart,
      DivisionalChartType.d10,
    );
    final analysis = CareerAnalysisService().analyzeCareer(d10);
    final accent = AppStyles.accentOf(context);
    final strengthTone = switch (analysis.overallStrength) {
      D10StrengthCategory.excellent => AppStyles.beneficColor,
      D10StrengthCategory.good => AppStyles.neutralColor,
      D10StrengthCategory.average => AppStyles.warningColor,
      D10StrengthCategory.challenging => AppStyles.maleficColor,
    };

    return ScaffoldPage(
      header: PageHeader(
        title: Text(
          'Career & Vocation (D-10)',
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
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 10,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    CelestialBadge(
                      label: 'D-10 Strength: ${analysis.overallStrength.label}',
                      icon: FluentIcons.trophy,
                      color: strengthTone,
                    ),
                    CelestialBadge(
                      label: '10th Sign: ${analysis.tenthSign.name}',
                      color: accent,
                    ),
                    CelestialBadge(
                      label: '10th Lord: ${analysis.tenthLord.displayName}',
                      color: AppStyles.lavenderTone,
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  analysis.overallStrength.description,
                  style: FluentTheme.of(context).typography.bodyLarge,
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),

          const CelestialSectionHeader(
            title: 'Primary Career Domains',
            subtitle: 'Vocations indicated by the 10th house & lord in D-10',
          ),
          const SizedBox(height: 12),
          if (analysis.primaryDomains.isEmpty)
            CelestialCard(
              padding: const EdgeInsets.all(14),
              child: Text(
                'No specific primary domains highlighted.',
                style: FluentTheme.of(context).typography.caption,
              ),
            )
          else
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: analysis.primaryDomains
                  .map(
                    (domain) => CelestialBadge(
                      label: domain,
                      icon: FluentIcons.favorite_star,
                      color: accent,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 7,
                      ),
                    ),
                  )
                  .toList(),
            ),
          const SizedBox(height: 22),

          const CelestialSectionHeader(
            title: 'Strong D-10 Planets',
            subtitle: 'Planets in exaltation, own sign, or Moola Trikona',
          ),
          const SizedBox(height: 12),
          if (analysis.strongPlanets.isEmpty)
            CelestialCard(
              padding: const EdgeInsets.all(14),
              child: Text(
                'No planets occupy exaltation or own-sign dignity in D-10.',
                style: FluentTheme.of(context).typography.caption,
              ),
            )
          else
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: analysis.strongPlanets
                  .map(
                    (p) => CelestialBadge(
                      label: p.displayName,
                      icon: FluentIcons.check_mark,
                      color: AppStyles.beneficColor,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 7,
                      ),
                    ),
                  )
                  .toList(),
            ),
          const SizedBox(height: 22),

          const CelestialSectionHeader(
            title: 'Career Themes',
            subtitle: 'Key professional patterns derived from Dashamsha',
          ),
          const SizedBox(height: 12),
          for (final theme in analysis.careerThemes)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: CelestialCard(
                padding: const EdgeInsets.all(14),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      FluentIcons.chevron_right_small,
                      size: 14,
                      color: accent,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        theme,
                        style: FluentTheme.of(context).typography.body,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}
