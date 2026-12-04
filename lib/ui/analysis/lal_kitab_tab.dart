import 'package:fluent_ui/fluent_ui.dart';
import 'package:jyotish/systems.dart';

import '../../core/ephemeris_manager.dart';
import '../../core/utils/formatters.dart';
import '../../data/models.dart';
import '../styles.dart';
import '../utils/responsive_helper.dart';
import '../widgets/celestial_widgets.dart';

/// Displays Lal Kitab Kundli, Teva classification, 9 Karmic Debts (Rinas),
/// 35-year Lal Kitab Mahadasha/Antardasha, and Annual/Monthly Varshaphal.
class LalKitabTab extends StatefulWidget {
  const LalKitabTab({super.key, required this.data});

  final CompleteChartData data;

  @override
  State<LalKitabTab> createState() => _LalKitabTabState();
}

class _LalKitabTabState extends State<LalKitabTab> {
  late int _selectedAge;
  late LalKitabReport _report;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    final birth = widget.data.birthData.dateTime;
    var age = now.year - birth.year;
    if (now.month < birth.month ||
        (now.month == birth.month && now.day < birth.day)) {
      age--;
    }
    _selectedAge = (age + 1).clamp(1, 120);
    _recalculate();
  }

  @override
  void didUpdateWidget(covariant LalKitabTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.data != widget.data) {
      _recalculate();
    }
  }

  void _recalculate() {
    _report = EphemerisManager.jyotish.analyzeLalKitab(
      chart: widget.data.baseChart,
      birthDate: widget.data.birthData.dateTime,
      targetAge: _selectedAge,
    );
  }

  @override
  Widget build(BuildContext context) {
    final accent = AppStyles.accentOf(context);
    final teva = _report.tevaInfo;
    final activeRinas = _report.rinas.where((r) => r.isPresent).length;

    return ListView(
      padding: context.responsiveBodyPadding,
      children: [
        CelestialCard(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(FluentIcons.book_answers, color: accent, size: 22),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Lal Kitab Kundli & Teva',
                      style: AppStyles.displayStyle(
                        context,
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  CelestialBadge(
                    label: '$activeRinas / ${_report.rinas.length} Rinas',
                    color: activeRinas > 0
                        ? AppStyles.warningColor
                        : AppStyles.beneficColor,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _tevaBadge(
                    'Dharmi Teva',
                    teva.isDharmi,
                    AppStyles.beneficColor,
                  ),
                  _tevaBadge(
                    'Ratandh Teva',
                    teva.isRatandh,
                    AppStyles.warningColor,
                  ),
                  _tevaBadge(
                    'Andhi Teva',
                    teva.isAndhi,
                    AppStyles.maleficColor,
                  ),
                  _tevaBadge(
                    'Nabalig Teva',
                    teva.isNabalig,
                    AppStyles.neutralColor,
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        const CelestialSectionHeader(
          title: 'Lal Kitab Planetary Status',
          subtitle: 'Pakka Ghar (permanent house), Nek/Manda & sleeping states',
        ),
        const SizedBox(height: 10),
        CelestialCard(
          padding: const EdgeInsets.all(14),
          child: Column(
            children: _report.planetStatuses.values.map((status) {
              return Container(
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(color: AppStyles.borderOf(context)),
                  ),
                ),
                child: Row(
                  children: [
                    SizedBox(
                      width: 96,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            status.planet.displayName,
                            style: FluentTheme.of(
                              context,
                            ).typography.bodyStrong,
                          ),
                          Text(
                            'House ${status.house} • ${status.lalKitabSign.name}',
                            style: FluentTheme.of(context).typography.caption,
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          CelestialBadge(
                            label: status.isBenefic ? 'Nek' : 'Manda',
                            color: status.isBenefic
                                ? AppStyles.beneficColor
                                : AppStyles.maleficColor,
                          ),
                          if (status.isSleeping)
                            const CelestialBadge(
                              label: 'Soya (Sleeping)',
                              color: AppStyles.warningColor,
                            ),
                          if (status.isKismatJaganewala)
                            CelestialBadge(
                              label: 'Kismat Jaganewala',
                              color: accent,
                            ),
                          CelestialBadge(
                            label: status.dignity,
                            color: AppStyles.neutralColor,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 18),
        const CelestialSectionHeader(
          title: 'Karmic Debts (9 Rinas)',
          subtitle: 'Ancestral, maternal, self, and planetary Rina checks',
        ),
        const SizedBox(height: 10),
        ..._report.rinas.map(
          (rina) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: CelestialCard(
              padding: const EdgeInsets.all(14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CelestialBadge(
                    label: rina.isPresent ? 'Present' : 'Clear',
                    color: rina.isPresent
                        ? AppStyles.maleficColor
                        : AppStyles.beneficColor,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${rina.type.name} (${rina.type.english})',
                          style: FluentTheme.of(context).typography.bodyStrong,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          rina.reason,
                          style: FluentTheme.of(context).typography.caption,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 18),
        const CelestialSectionHeader(
          title: 'Lal Kitab Varshaphal & 12 Monthly Charts',
          subtitle: 'Annual house shifts by running age year',
        ),
        const SizedBox(height: 10),
        CelestialCard(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Text('Running Year (Age):'),
                  const SizedBox(width: 12),
                  NumberBox<int>(
                    value: _selectedAge,
                    min: 1,
                    max: 120,
                    mode: SpinButtonPlacementMode.inline,
                    onChanged: (v) {
                      if (v == null) return;
                      setState(() {
                        _selectedAge = v.clamp(1, 120);
                        _recalculate();
                      });
                    },
                  ),
                ],
              ),
              if (_report.varshaphal != null) ...[
                const SizedBox(height: 12),
                Text(
                  'Annual Planet Placements (Year ${_report.varshaphal!.age})',
                  style: FluentTheme.of(context).typography.bodyStrong,
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _report.varshaphal!.planetHouses.entries.map((e) {
                    return CelestialBadge(
                      label: '${e.key.displayName}: H${e.value}',
                      color: accent,
                    );
                  }).toList(),
                ),
                const SizedBox(height: 14),
                Text(
                  '12 Monthly Charts (Maas Kundli)',
                  style: FluentTheme.of(context).typography.bodyStrong,
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: List.generate(
                    _report.varshaphal!.monthlyCharts.length,
                    (idx) {
                      final mChart = _report.varshaphal!.monthlyCharts[idx];
                      return Container(
                        width: 210,
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: AppStyles.borderOf(context),
                          ),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Month ${idx + 1}',
                              style: FluentTheme.of(
                                context,
                              ).typography.bodyStrong,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              mChart.entries
                                  .map(
                                    (e) =>
                                        '${e.key.displayName.substring(0, 2)}:H${e.value}',
                                  )
                                  .join('  '),
                              style: FluentTheme.of(context).typography.caption,
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 18),
        const CelestialSectionHeader(
          title: '35-Year Lal Kitab Dasha Cycle',
          subtitle: 'Mahadasha and Antardasha schedule',
        ),
        const SizedBox(height: 10),
        ..._report.dashas.map(
          (md) => Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Expander(
              header: Row(
                children: [
                  Expanded(
                    child: Text(
                      '${md.lord.displayName} (${md.years} yrs)',
                      style: FluentTheme.of(context).typography.bodyStrong,
                    ),
                  ),
                  Text(
                    '${AppFormatters.formatDate(md.startDate)} – ${AppFormatters.formatDate(md.endDate)}',
                    style: AppStyles.tabularStyle(
                      context,
                      fontSize: 12,
                      color: AppStyles.mutedTextOf(context),
                    ),
                  ),
                ],
              ),
              content: Column(
                children: md.antardashas
                    .map(
                      (ad) => Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(ad.lord.displayName),
                            Text(
                              '${AppFormatters.formatDate(ad.startDate)} – ${AppFormatters.formatDate(ad.endDate)}',
                              style: AppStyles.tabularStyle(
                                context,
                                fontSize: 12,
                                color: AppStyles.mutedTextOf(context),
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                    .toList(),
              ),
            ),
          ),
        ),
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _tevaBadge(String label, bool active, Color activeColor) {
    return CelestialBadge(
      label: active ? '$label: Yes' : '$label: No',
      color: active ? activeColor : AppStyles.mutedTextOf(context),
    );
  }
}
