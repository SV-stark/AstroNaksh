import 'package:fluent_ui/fluent_ui.dart';
import 'package:jyotish/core.dart';
import 'package:jyotish/transit.dart';

import '../../core/ephemeris_manager.dart';
import '../../data/models.dart';
import '../chart/chart_helpers.dart';
import '../styles.dart';
import '../utils/responsive_helper.dart';
import '../widgets/celestial_widgets.dart';

/// Displays Saturn's Sade Sati (7.5-year), Dhaiya (2.5-year), and Panchak status.
class SadeSatiScreen extends StatefulWidget {
  const SadeSatiScreen({super.key, required this.chartData});

  final CompleteChartData chartData;

  @override
  State<SadeSatiScreen> createState() => _SadeSatiScreenState();
}

class _SadeSatiScreenState extends State<SadeSatiScreen> {
  DateTime _selectedDate = DateTime.now();
  bool _isLoading = false;
  SpecialTransits? _result;
  List<LifetimeSaturnTransitEntry> _lifetimeReport = const [];
  String? _error;

  @override
  void initState() {
    super.initState();
    _checkTransits();
  }

  Future<void> _checkTransits() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final birth = widget.chartData.birthData;
      final location = GeographicLocation(
        latitude: birth.location.latitude,
        longitude: birth.location.longitude,
      );
      final res = await EphemerisManager.jyotish.specialTransit
          .calculateSpecialTransits(
            natalChart: widget.chartData.baseChart,
            checkDate: _selectedDate,
            location: location,
          );
      final lifetime = _lifetimeReport.isNotEmpty
          ? _lifetimeReport
          : await EphemerisManager.jyotish.getLifetimeSadeSatiReport(
              natalChart: widget.chartData.baseChart,
              location: location,
            );
      if (!mounted) return;
      setState(() {
        _result = res;
        _lifetimeReport = lifetime;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final accent = AppStyles.accentOf(context);

    return ScaffoldPage(
      header: PageHeader(
        title: Text(
          'Sade Sati & Dhaiya Tracker',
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
            padding: const EdgeInsets.all(16),
            child: Wrap(
              spacing: 12,
              runSpacing: 10,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                InfoLabel(
                  label: 'Check Date',
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: DatePicker(
                      selected: _selectedDate,
                      onChanged: (d) => setState(() => _selectedDate = d),
                    ),
                  ),
                ),
                FilledButton(
                  onPressed: _isLoading ? null : _checkTransits,
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(FluentIcons.search, size: 14),
                      SizedBox(width: 8),
                      Text('Check Status'),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          if (_isLoading)
            const Column(
              children: [
                CelestialShimmer(height: 120, borderRadius: 12),
                SizedBox(height: 12),
                CelestialShimmer(height: 90, borderRadius: 12),
              ],
            )
          else if (_error != null)
            InfoBar(
              title: const Text('Transit Calculation Unavailable'),
              content: Text(_error!),
              severity: InfoBarSeverity.warning,
              action: Button(
                onPressed: _checkTransits,
                child: const Text('Retry'),
              ),
            )
          else if (_result != null) ...[
            _buildSadeSatiHero(context, _result!.sadeSati, accent),
            const SizedBox(height: 14),
            _buildDhaiyaCard(context, _result!.dhaiya, accent),
            if (_result!.panchak != null) ...[
              const SizedBox(height: 14),
              _buildPanchakCard(context, _result!.panchak!, accent),
            ],
            if (_result!.activeTransits.isNotEmpty) ...[
              const SizedBox(height: 20),
              const CelestialSectionHeader(
                title: 'Active Special Transits',
                subtitle: 'Detailed Saturn & lunar transit observations',
              ),
              const SizedBox(height: 10),
              for (final info in _result!.activeTransits)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: CelestialCard(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          info.type.name,
                          style: FluentTheme.of(context).typography.bodyStrong,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          info.description,
                          style: FluentTheme.of(context).typography.caption,
                        ),
                      ],
                    ),
                  ),
                ),
            ],
            if (_lifetimeReport.isNotEmpty) ...[
              const SizedBox(height: 20),
              const CelestialSectionHeader(
                title: '100-Year Sade Sati & Chhoti Panoti Schedule',
                subtitle: 'Full lifetime Saturn transit periods from birth',
              ),
              const SizedBox(height: 10),
              for (final entry in _lifetimeReport)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: CelestialCard(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: [
                        CelestialBadge(
                          label: entry.isSadeSati
                              ? 'Sade Sati • ${entry.phaseName}'
                              : entry.phaseName,
                          color: entry.isSadeSati
                              ? AppStyles.maleficColor
                              : AppStyles.warningColor,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Saturn in ${entry.saturnSignName} (${entry.houseFromMoon}th from Moon)',
                                style: FluentTheme.of(
                                  context,
                                ).typography.bodyStrong,
                              ),
                              Text(
                                '${ChartHelpers.formatDate(entry.startDate)} – ${ChartHelpers.formatDate(entry.endDate)}',
                                style: AppStyles.tabularStyle(
                                  context,
                                  fontSize: 12,
                                  color: AppStyles.mutedTextOf(context),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ],
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildSadeSatiHero(
    BuildContext context,
    SadeSatiStatus sadeSati,
    Color accent,
  ) {
    final tone = sadeSati.isActive
        ? AppStyles.warningColor
        : AppStyles.beneficColor;
    final progress = (sadeSati.phaseProgress ?? 0.0).clamp(0.0, 1.0);

    return CelestialCard(
      accentBorder: true,
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 10,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              CelestialBadge(
                label: sadeSati.isActive ? 'Sade Sati Active' : 'Not Active',
                icon: sadeSati.isActive
                    ? FluentIcons.warning
                    : FluentIcons.check_mark,
                color: tone,
              ),
              if (sadeSati.phase != null)
                CelestialBadge(
                  label: 'Phase: ${sadeSati.phase!.name}',
                  color: accent,
                ),
              if (sadeSati.transitedHouse != null)
                CelestialBadge(
                  label: '${sadeSati.transitedHouse}th from Moon',
                  color: AppStyles.lavenderTone,
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            sadeSati.description,
            style: FluentTheme.of(context).typography.bodyLarge,
          ),
          if (sadeSati.isActive && sadeSati.phaseProgress != null) ...[
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Phase Progress',
                  style: FluentTheme.of(context).typography.caption,
                ),
                Text(
                  '${(progress * 100).round()}%',
                  style: AppStyles.tabularStyle(
                    context,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: Container(
                height: 7,
                width: double.infinity,
                color: AppStyles.borderOf(context),
                alignment: Alignment.centerLeft,
                child: FractionallySizedBox(
                  widthFactor: progress,
                  child: Container(color: tone),
                ),
              ),
            ),
          ],
          if (sadeSati.startDate != null || sadeSati.endDate != null) ...[
            const SizedBox(height: 12),
            Text(
              'Period: ${sadeSati.startDate != null ? ChartHelpers.formatDate(sadeSati.startDate!) : '?'}'
              ' – ${sadeSati.endDate != null ? ChartHelpers.formatDate(sadeSati.endDate!) : '?'}',
              style: AppStyles.tabularStyle(
                context,
                fontSize: 12.5,
                color: AppStyles.mutedTextOf(context),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildDhaiyaCard(
    BuildContext context,
    DhaiyaStatus dhaiya,
    Color accent,
  ) {
    final tone = dhaiya.isActive
        ? AppStyles.warningColor
        : AppStyles.beneficColor;
    return CelestialCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CelestialBadge(
            label: dhaiya.isActive ? 'Dhaiya (Panoti) Active' : 'Dhaiya Clear',
            color: tone,
          ),
          const SizedBox(height: 10),
          Text(
            dhaiya.description,
            style: FluentTheme.of(context).typography.body,
          ),
        ],
      ),
    );
  }

  Widget _buildPanchakCard(
    BuildContext context,
    PanchakStatus panchak,
    Color accent,
  ) {
    final tone = panchak.isActive
        ? AppStyles.maleficColor
        : AppStyles.beneficColor;
    return CelestialCard(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          CelestialBadge(
            label: panchak.isActive ? 'Panchak Active' : 'Panchak Clear',
            color: tone,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              panchak.description,
              style: FluentTheme.of(context).typography.caption,
            ),
          ),
        ],
      ),
    );
  }
}
