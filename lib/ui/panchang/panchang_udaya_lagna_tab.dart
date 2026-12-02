import 'package:fluent_ui/fluent_ui.dart';
import 'package:jyotish/astronomy.dart';

import '../../core/utils/formatters.dart';
import '../styles.dart';
import '../widgets/celestial_widgets.dart';

/// Displays the 12 sunrise-to-sunrise Udaya Lagna (ascendant) windows.
class PanchangUdayaLagnaTab extends StatelessWidget {
  const PanchangUdayaLagnaTab({
    super.key,
    required this.periods,
    this.isLoading = false,
  });

  final List<UdayaLagnaPeriod> periods;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Column(
        children: [
          CelestialShimmer(height: 56, borderRadius: 10),
          SizedBox(height: 8),
          CelestialShimmer(height: 56, borderRadius: 10),
          SizedBox(height: 8),
          CelestialShimmer(height: 56, borderRadius: 10),
        ],
      );
    }

    if (periods.isEmpty) {
      return CelestialCard(
        padding: const EdgeInsets.all(20),
        child: Text(
          'Udaya Lagna schedule is unavailable for this date.',
          style: FluentTheme.of(context).typography.caption,
        ),
      );
    }

    final now = DateTime.now();
    final accent = AppStyles.accentOf(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const CelestialSectionHeader(
          title: 'Udaya Lagna Schedule',
          subtitle: 'Sunrise-to-sunrise rising sign transitions',
        ),
        const SizedBox(height: 12),
        for (final period in periods) ...[
          Builder(
            builder: (context) {
              final isActive =
                  !now.isBefore(period.startTime) &&
                  now.isBefore(period.endTime);
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: CelestialCard(
                  accentBorder: isActive,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 34,
                        height: 34,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: (isActive ? AppStyles.beneficColor : accent)
                              .withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '${period.rashiIndex + 1}',
                          style: AppStyles.tabularStyle(
                            context,
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: isActive ? AppStyles.beneficColor : accent,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          period.rashiName,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 14.5,
                          ),
                        ),
                      ),
                      if (isActive) ...[
                        const CelestialBadge(
                          label: 'Active Now',
                          color: AppStyles.beneficColor,
                        ),
                        const SizedBox(width: 10),
                      ],
                      Text(
                        '${AppFormatters.formatTime(period.startTime)} – ${AppFormatters.formatTime(period.endTime)}',
                        style: AppStyles.tabularStyle(
                          context,
                          fontSize: 12.5,
                          color: AppStyles.mutedTextOf(context),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ],
    );
  }
}
