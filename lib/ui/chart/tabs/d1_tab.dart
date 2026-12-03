import 'package:fluent_ui/fluent_ui.dart' hide Colors;
import 'package:flutter/material.dart' as m;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jyotish/core.dart' as j;
import 'package:jyotish/strength.dart';

import '../../../core/chart_customization.dart';
import '../../../core/settings_provider.dart';
import '../../../data/models.dart';
import '../../../logic/planetary_aspect_service.dart';
import '../../styles.dart';
import '../../utils/responsive_helper.dart';
import '../../widgets/celestial_widgets.dart';
import '../../widgets/chart_widget.dart';
import '../../widgets/planetary_timeline.dart';
import '../chart_helpers.dart';
import '../widgets/house_details_panel.dart';

class D1Tab extends ConsumerStatefulWidget {
  const D1Tab({
    super.key,
    required this.data,
    required this.style,
    required this.showAspects,
    required this.timelineCurrentDate,
    required this.isTimelinePlaying,
    required this.timelineSpeed,
    required this.d1ChartKey,
    required this.onTimelineDateChanged,
    required this.onTimelinePlay,
    required this.onTimelinePause,
    required this.onTimelineSpeedChanged,
  });

  final CompleteChartData data;
  final ChartStyle style;
  final bool showAspects;
  final DateTime timelineCurrentDate;
  final bool isTimelinePlaying;
  final double timelineSpeed;
  final GlobalKey d1ChartKey;
  final ValueChanged<DateTime> onTimelineDateChanged;
  final VoidCallback onTimelinePlay;
  final VoidCallback onTimelinePause;
  final ValueChanged<double> onTimelineSpeedChanged;

  @override
  ConsumerState<D1Tab> createState() => _D1TabState();
}

class _D1TabState extends ConsumerState<D1Tab> {
  int _selectedHouseIndex = 1;
  bool _showBhavaChalit = false;

  @override
  Widget build(BuildContext context) {
    final chartSettings =
        ref.watch(settingsProvider).asData?.value.chartSettings ??
        ChartCustomization();
    final planetsMap = ChartHelpers.getPlanetsMap(
      widget.data.baseChart,
      chartSettings,
    );
    final now = DateTime.now();
    final ascSign = ChartHelpers.getAscendantSignInt(widget.data.baseChart);
    final ascSignName = ChartHelpers.getAscendantSign(widget.data.baseChart);
    final bhavaChalit = _showBhavaChalit
        ? BhavaChalitService().calculateBhavaChalit(widget.data.baseChart)
        : null;
    final displayPlanetsMap = bhavaChalit == null
        ? planetsMap
        : _buildChalitPlanetsMap(bhavaChalit, ascSign);
    final aspects = PlanetaryAspectService.calculateAspects(
      widget.data.baseChart,
      includeNodes: chartSettings.includeNodesInAspects,
      includeSpecialAspects: chartSettings.includeSpecialAspects,
    );
    final screenWidth = MediaQuery.sizeOf(context).width;
    final isWideDesktop = screenWidth >= 960;
    final responsivePad = ResponsiveHelper.getResponsivePadding(context);
    final accent = AppStyles.accentOf(context);
    final currentDasha = _currentMahaDasha(now);

    return LayoutBuilder(
      builder: (context, constraints) {
        final availableWidth = constraints.maxWidth - responsivePad.horizontal;
        final chartSize = isWideDesktop
            ? 390.0
            : (availableWidth - 36).clamp(200.0, 420.0);

        return SingleChildScrollView(
          padding: responsivePad,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Top Summary Header & Badges
              Wrap(
                spacing: 10,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                alignment: WrapAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _showBhavaChalit
                            ? 'Bhava Chalit (Cuspal)'
                            : 'Rashi Chart (D-1)',
                        style: AppStyles.displayStyle(
                          context,
                          fontSize: 25,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      if (chartSettings.showBirthDetails)
                        Text(
                          _birthSummaryLine(),
                          style: AppStyles.tabularStyle(
                            context,
                            fontSize: 12,
                            color: AppStyles.mutedTextOf(context),
                          ),
                        ),
                    ],
                  ),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      CelestialBadge(
                        label: 'Lagna: $ascSignName',
                        icon: FluentIcons.compass_n_w,
                        color: accent,
                      ),
                      if (chartSettings.showAyanamsa)
                        CelestialBadge(
                          label: 'Ayanamsa: ${chartSettings.ayanamsaSystem}',
                          color: AppStyles.neutralColor,
                        ),
                      if (chartSettings.showCurrentDasha &&
                          currentDasha != null)
                        CelestialBadge(
                          label: 'Dasha: ${currentDasha.lord}',
                          icon: FluentIcons.timer,
                          color: AppStyles.lavenderTone,
                        ),
                      _buildChalitModeToggle(context, accent),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Main Chart Studio (Desktop Split-Pane vs Vertical Mobile)
              if (isWideDesktop)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Column(
                      children: [
                        _buildFramedChart(
                          context,
                          displayPlanetsMap,
                          ascSign,
                          aspects,
                          chartSize,
                          isWideDesktop: true,
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: chartSize + 32,
                          child: _buildHouseQuickPills(context),
                        ),
                      ],
                    ),
                    const SizedBox(width: 20),
                    Expanded(
                      child: HouseDetailsPanel(
                        houseIndex: _selectedHouseIndex,
                        data: widget.data,
                        embedded: true,
                      ),
                    ),
                  ],
                )
              else
                Column(
                  children: [
                    _buildFramedChart(
                      context,
                      displayPlanetsMap,
                      ascSign,
                      aspects,
                      chartSize,
                      isWideDesktop: false,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Tap any house to inspect planets, lordship & significations',
                      style: FluentTheme.of(context).typography.caption,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),

              if (bhavaChalit != null) ...[
                const SizedBox(height: 16),
                _buildBhavaChalitShiftsCard(context, bhavaChalit, accent),
              ],

              const SizedBox(height: 24),

              // Planetary Timeline Card
              CelestialCard(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      alignment: WrapAlignment.spaceBetween,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              FluentIcons.timeline_progress,
                              size: 18,
                              color: accent,
                            ),
                            const SizedBox(width: 8),
                            Flexible(
                              child: Text(
                                'Planetary Timeline',
                                style: AppStyles.displayStyle(
                                  context,
                                  fontSize: 20,
                                  fontWeight: FontWeight.w700,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                        Text(
                          'Drag to see planetary motion',
                          style: FluentTheme.of(context).typography.caption,
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    PlanetaryTimeline(
                      startDate: now.subtract(
                        Duration(
                          days: 365 * (chartSettings.dashaYearsToShow ~/ 2),
                        ),
                      ),
                      endDate: now.add(
                        Duration(
                          days: 365 * (chartSettings.dashaYearsToShow ~/ 2),
                        ),
                      ),
                      currentDate: widget.timelineCurrentDate,
                      onDateChanged: widget.onTimelineDateChanged,
                      onPlayPressed: widget.onTimelinePlay,
                      onPausePressed: widget.onTimelinePause,
                      isPlaying: widget.isTimelinePlaying,
                      playbackSpeed: widget.timelineSpeed,
                      onSpeedChanged: widget.onTimelineSpeedChanged,
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: accent.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: accent.withValues(alpha: 0.25),
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(FluentIcons.calendar, size: 15, color: accent),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Viewing: ${widget.timelineCurrentDate.day.toString().padLeft(2, '0')}/'
                              '${widget.timelineCurrentDate.month.toString().padLeft(2, '0')}/'
                              '${widget.timelineCurrentDate.year}',
                              style: AppStyles.tabularStyle(context),
                            ),
                          ),
                          CelestialBadge(
                            label: widget.isTimelinePlaying
                                ? 'Playing'
                                : 'Paused',
                            color: widget.isTimelinePlaying
                                ? m.Colors.green
                                : AppStyles.mutedTextOf(context),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),
              ChartHelpers.buildPlanetPositionsTable(
                data: widget.data,
                context: context,
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildFramedChart(
    BuildContext context,
    Map<int, List<String>> planetsMap,
    int ascSign,
    List<PlanetaryAspect> aspects,
    double chartSize, {
    required bool isWideDesktop,
  }) {
    final accent = AppStyles.accentOf(context);
    return CelestialCard(
      accentBorder: true,
      borderRadius: 16,
      padding: const EdgeInsets.all(12),
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: accent.withValues(alpha: 0.22), width: 1),
        ),
        child: RepaintBoundary(
          key: widget.d1ChartKey,
          child: ChartWidget(
            planetsBySign: planetsMap,
            ascendantSign: ascSign,
            style: widget.style,
            size: chartSize,
            aspects: aspects,
            showAspects: widget.showAspects,
            completeData: widget.data,
            onHouseTapped: (houseIndex) {
              setState(() => _selectedHouseIndex = houseIndex);
              if (!isWideDesktop) {
                showHouseDetailsPanel(
                  context: context,
                  houseIndex: houseIndex,
                  data: widget.data,
                );
              }
            },
          ),
        ),
      ),
    );
  }

  Widget _buildHouseQuickPills(BuildContext context) {
    final accent = AppStyles.accentOf(context);
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      alignment: WrapAlignment.center,
      children: List.generate(12, (index) {
        final house = index + 1;
        final isSelected = _selectedHouseIndex == house;
        return HoverButton(
          onPressed: () => setState(() => _selectedHouseIndex = house),
          builder: (context, states) {
            return Container(
              width: 32,
              height: 28,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: isSelected
                    ? accent.withValues(alpha: 0.22)
                    : AppStyles.surfaceOf(context),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(
                  color: isSelected
                      ? accent
                      : states.isHovered
                      ? accent.withValues(alpha: 0.45)
                      : AppStyles.borderOf(context),
                ),
              ),
              child: Text(
                'H$house',
                style: AppStyles.tabularStyle(
                  context,
                  fontSize: 11,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  color: isSelected ? accent : AppStyles.mutedTextOf(context),
                ),
              ),
            );
          },
        );
      }),
    );
  }

  String _birthSummaryLine() {
    final birth = widget.data.birthData;
    final place = birth.place.isEmpty ? '' : ' • ${birth.place}';
    final zone = birth.timezone.isEmpty ? '' : ' (${birth.timezone})';
    return 'Born: ${ChartHelpers.formatDate(birth.dateTime)} '
        '${birth.dateTime.hour.toString().padLeft(2, '0')}:'
        '${birth.dateTime.minute.toString().padLeft(2, '0')}$zone$place';
  }

  Mahadasha? _currentMahaDasha(DateTime now) {
    for (final period in widget.data.dashaData.vimshottari.mahadashas) {
      if (!now.isBefore(period.startDate) && now.isBefore(period.endDate)) {
        return period;
      }
    }
    return null;
  }

  Widget _buildChalitModeToggle(BuildContext context, Color accent) {
    Widget pill(String label, bool active, VoidCallback onTap) {
      return GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: active
                ? accent.withValues(alpha: 0.2)
                : m.Colors.transparent,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: active ? FontWeight.w700 : FontWeight.w500,
              color: active ? accent : AppStyles.mutedTextOf(context),
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: AppStyles.surfaceOf(context),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppStyles.borderOf(context)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          pill(
            'Rashi (D-1)',
            !_showBhavaChalit,
            () => setState(() => _showBhavaChalit = false),
          ),
          pill(
            'Bhava Chalit',
            _showBhavaChalit,
            () => setState(() => _showBhavaChalit = true),
          ),
        ],
      ),
    );
  }

  Map<int, List<String>> _buildChalitPlanetsMap(
    BhavaChalit chalit,
    int ascSign,
  ) {
    final map = <int, List<String>>{};
    for (final bhava in chalit.bhavas) {
      final signNum = ((ascSign - 1) + (bhava.houseNumber - 1)) % 12 + 1;
      map[signNum] = bhava.planets.map(_shortPlanetName).toList();
    }
    return map;
  }

  String _shortPlanetName(j.Planet planet) {
    return switch (planet) {
      j.Planet.sun => 'Su',
      j.Planet.moon => 'Mo',
      j.Planet.mars => 'Ma',
      j.Planet.mercury => 'Me',
      j.Planet.jupiter => 'Ju',
      j.Planet.venus => 'Ve',
      j.Planet.saturn => 'Sa',
      j.Planet.meanNode => 'Ra',
      j.Planet.ketu => 'Ke',
      _ => planet.displayName.substring(0, 2),
    };
  }

  Widget _buildBhavaChalitShiftsCard(
    BuildContext context,
    BhavaChalit chalit,
    Color accent,
  ) {
    final shifted = chalit.shiftedPlanets;
    return CelestialCard(
      accentBorder: true,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(FluentIcons.switch_widget, size: 16, color: accent),
              const SizedBox(width: 8),
              Text(
                'Bhava Chalit Shifts',
                style: FluentTheme.of(context).typography.bodyStrong,
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (shifted.isEmpty)
            Text(
              'All planets align with their Rashi houses.',
              style: FluentTheme.of(context).typography.caption,
            )
          else
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: shifted
                  .map(
                    (s) => CelestialBadge(
                      label:
                          '${s.planet.displayName}: H${s.rashiHouse} → H${s.bhavaHouse}',
                      color: accent,
                    ),
                  )
                  .toList(),
            ),
        ],
      ),
    );
  }
}
