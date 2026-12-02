import 'package:fluent_ui/fluent_ui.dart';
import 'package:jyotish/analysis.dart';
import 'package:jyotish/core.dart';

import '../../core/ephemeris_manager.dart';
import '../../data/models.dart';
import '../chart/chart_helpers.dart';
import '../styles.dart';
import '../utils/responsive_helper.dart';
import '../widgets/celestial_widgets.dart';

/// Forecast favorable life-event timing windows combining Dashas & Transits.
class EventTimingScreen extends StatefulWidget {
  const EventTimingScreen({super.key, required this.chartData});

  final CompleteChartData chartData;

  @override
  State<EventTimingScreen> createState() => _EventTimingScreenState();
}

class _EventTimingScreenState extends State<EventTimingScreen> {
  EventCategory _selectedCategory = EventCategory.career;
  int _monthsAhead = 6;
  bool _isLoading = false;
  List<EventTimingWindow> _windows = const [];
  String? _error;

  @override
  void initState() {
    super.initState();
    _calculateWindows();
  }

  Future<void> _calculateWindows() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final now = DateTime.now();
      final birth = widget.chartData.birthData;
      final windows = await EphemerisManager.jyotish.findEventTimingWindows(
        EventTimingRequest(
          natalChart: widget.chartData.baseChart,
          startDate: now,
          endDate: now.add(Duration(days: _monthsAhead * 30)),
          location: GeographicLocation(
            latitude: birth.location.latitude,
            longitude: birth.location.longitude,
          ),
          eventType: _selectedCategory,
          granularity: const Duration(days: 7),
        ),
      );
      if (!mounted) return;
      setState(() {
        _windows = windows;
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

  Color _qualityColor(TimingQuality quality, BuildContext context) {
    return switch (quality) {
      TimingQuality.veryFavorable ||
      TimingQuality.favorable => AppStyles.beneficColor,
      TimingQuality.neutral => AppStyles.accentOf(context),
      TimingQuality.unfavorable ||
      TimingQuality.challenging => AppStyles.maleficColor,
    };
  }

  @override
  Widget build(BuildContext context) {
    final accent = AppStyles.accentOf(context);

    return ScaffoldPage(
      header: PageHeader(
        title: Text(
          'Event Timing Predictor',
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
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Event Category',
                  style: FluentTheme.of(context).typography.bodyStrong,
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: EventCategory.values.map((category) {
                    final selected = _selectedCategory == category;
                    return HoverButton(
                      onPressed: () {
                        setState(() => _selectedCategory = category);
                      },
                      builder: (context, states) {
                        return Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 7,
                          ),
                          decoration: BoxDecoration(
                            color: selected
                                ? accent.withValues(alpha: 0.18)
                                : AppStyles.elevatedSurfaceOf(context),
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: selected
                                  ? accent
                                  : states.isHovered
                                  ? accent.withValues(alpha: 0.45)
                                  : AppStyles.borderOf(context),
                            ),
                          ),
                          child: Text(
                            category.displayName,
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: selected
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              color: selected
                                  ? accent
                                  : AppStyles.mutedTextOf(context),
                            ),
                          ),
                        );
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    for (final months in [3, 6, 12])
                      if (_monthsAhead == months)
                        FilledButton(
                          onPressed: () =>
                              setState(() => _monthsAhead = months),
                          child: Text(
                            months == 12 ? '1 Year' : '$months Months',
                          ),
                        )
                      else
                        Button(
                          onPressed: () =>
                              setState(() => _monthsAhead = months),
                          child: Text(
                            months == 12 ? '1 Year' : '$months Months',
                          ),
                        ),
                    FilledButton(
                      onPressed: _isLoading ? null : _calculateWindows,
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(FluentIcons.calendar_mirrored, size: 14),
                          SizedBox(width: 8),
                          Text('Analyze Windows'),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          if (_isLoading)
            const Column(
              children: [
                CelestialShimmer(height: 86, borderRadius: 12),
                SizedBox(height: 10),
                CelestialShimmer(height: 86, borderRadius: 12),
                SizedBox(height: 10),
                CelestialShimmer(height: 86, borderRadius: 12),
              ],
            )
          else if (_error != null)
            InfoBar(
              title: const Text('Timing Analysis Unavailable'),
              content: Text(_error!),
              severity: InfoBarSeverity.warning,
              action: Button(
                onPressed: _calculateWindows,
                child: const Text('Retry'),
              ),
            )
          else if (_windows.isEmpty)
            CelestialCard(
              padding: const EdgeInsets.all(20),
              child: Text(
                'No timing windows returned for the selected range.',
                style: FluentTheme.of(context).typography.caption,
              ),
            )
          else ...[
            CelestialSectionHeader(
              title: 'Forecast Windows',
              subtitle:
                  '${_windows.length} weekly intervals for ${_selectedCategory.displayName}',
            ),
            const SizedBox(height: 12),
            for (final window in _windows)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: CelestialCard(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          CelestialBadge(
                            label: window.quality.name,
                            color: _qualityColor(window.quality, context),
                          ),
                          CelestialBadge(
                            label: '${(window.score * 100).round()}% Score',
                            color: accent,
                          ),
                          Text(
                            '${ChartHelpers.formatDate(window.start)} – ${ChartHelpers.formatDate(window.end)}',
                            style: AppStyles.tabularStyle(
                              context,
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        window.dashaContext,
                        style: FluentTheme.of(context).typography.bodyStrong,
                      ),
                      if (window.reasons.isNotEmpty) ...[
                        const SizedBox(height: 6),
                        for (final reason in window.reasons)
                          Padding(
                            padding: const EdgeInsets.only(top: 2),
                            child: Text(
                              '• $reason',
                              style: FluentTheme.of(context).typography.caption,
                            ),
                          ),
                      ],
                    ],
                  ),
                ),
              ),
          ],
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}
