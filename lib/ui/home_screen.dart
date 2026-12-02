// ignore_for_file: avoid_slow_async_io, unawaited_futures, deprecated_member_use, sort_constructors_first, implementation_imports
import 'package:fluent_ui/fluent_ui.dart' hide Colors, FontWeight;
import 'package:flutter/material.dart' show FontWeight;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/database.dart';
import '../data/models.dart';
import '../data/sample_charts.dart';
import '../ui/utils/responsive_helper.dart';
import 'horary/horary_input_screen.dart';
import 'styles.dart';
import 'widgets/celestial_widgets.dart';
import 'widgets/panchang_daily_widget.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  static const String _primaryChartPrefKey = 'primary_chart_id';

  List<Chart> _charts = [];
  List<Chart> _filteredCharts = [];
  int? _primaryChartId;
  bool? _proLabExpandedOverride;
  final TextEditingController _searchController = TextEditingController();
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadPrimaryChartId();
      _loadCharts();
    });
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadPrimaryChartId() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final id = prefs.getInt(_primaryChartPrefKey);
      if (mounted) {
        setState(() => _primaryChartId = id);
      }
    } catch (_) {}
  }

  Future<void> _togglePrimaryChart(Chart chart) async {
    final nextId = _primaryChartId == chart.id ? null : chart.id;
    setState(() => _primaryChartId = nextId);
    try {
      final prefs = await SharedPreferences.getInstance();
      if (nextId == null) {
        await prefs.remove(_primaryChartPrefKey);
      } else {
        await prefs.setInt(_primaryChartPrefKey, nextId);
      }
    } catch (_) {}
  }

  Chart? get _primaryChart {
    if (_charts.isEmpty) return null;
    if (_primaryChartId != null) {
      for (final chart in _charts) {
        if (chart.id == _primaryChartId) return chart;
      }
    }
    return _charts.first;
  }

  Future<void> _loadCharts() async {
    setState(() => _isLoading = true);
    try {
      final db = ref.read(databaseProvider);
      final charts = await db.select(db.charts).get();
      if (!mounted) return;
      setState(() {
        _charts = charts;
        _filteredCharts = _filterList(charts, _searchController.text);
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _charts = [];
        _filteredCharts = [];
        _isLoading = false;
      });
      displayInfoBar(
        context,
        builder: (context, close) => InfoBar(
          title: const Text('Error Loading Charts'),
          content: Text('Failed to load saved charts: $e'),
          severity: InfoBarSeverity.error,
          onClose: close,
        ),
      );
    }
  }

  List<Chart> _filterList(List<Chart> source, String queryText) {
    final query = queryText.trim().toLowerCase();
    if (query.isEmpty) return source;
    return source.where((chart) {
      final name = (chart.name ?? '').toLowerCase();
      final place = (chart.locationName ?? '').toLowerCase();
      return name.contains(query) || place.contains(query);
    }).toList();
  }

  void _onSearchChanged() {
    setState(() {
      _filteredCharts = _filterList(_charts, _searchController.text);
    });
  }

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good Morning';
    if (hour < 17) return 'Good Afternoon';
    return 'Good Evening';
  }

  String _formatDateTime(String? dateTimeStr) {
    if (dateTimeStr == null) return '';
    try {
      final dt = DateTime.parse(dateTimeStr);
      return '${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')}/${dt.year} '
          '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
    } catch (e) {
      return dateTimeStr;
    }
  }

  /// Deleting a saved chart is irreversible, so ask first.
  Future<void> _confirmDeleteChart(Chart chart) async {
    final name = chart.name?.trim().isNotEmpty == true
        ? chart.name!.trim()
        : 'this chart';
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => ContentDialog(
        title: const Text('Delete chart?'),
        content: Text(
          'Permanently delete "$name" and its saved birth details.',
        ),
        actions: [
          Button(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    try {
      final db = ref.read(databaseProvider);
      await (db.delete(db.charts)..where((t) => t.id.equals(chart.id))).go();
      if (_primaryChartId == chart.id) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.remove(_primaryChartPrefKey);
        if (mounted) setState(() => _primaryChartId = null);
      }
      await _loadCharts();
      if (!mounted) return;
      displayInfoBar(
        context,
        builder: (context, close) => InfoBar(
          title: const Text('Chart deleted'),
          severity: InfoBarSeverity.success,
          onClose: close,
        ),
      );
    } catch (error) {
      if (!mounted) return;
      displayInfoBar(
        context,
        builder: (context, close) => InfoBar(
          title: const Text('Delete Failed'),
          content: Text('$error'),
          severity: InfoBarSeverity.error,
          onClose: close,
        ),
      );
    }
  }

  void _openChart(Chart chart) {
    try {
      final birthData = BirthData(
        dateTime: DateTime.parse(chart.birthTime!),
        location: Location(
          latitude: chart.latitude!,
          longitude: chart.longitude!,
        ),
        name: chart.name ?? '',
        place: chart.locationName ?? '',
        timezone: chart.timezone ?? '',
      );
      context.push('/chart', extra: birthData);
    } catch (e) {
      displayInfoBar(
        context,
        builder: (context, close) {
          return InfoBar(
            title: const Text('Error opening chart'),
            content: Text(e.toString()),
            severity: InfoBarSeverity.error,
            onClose: close,
          );
        },
      );
    }
  }

  Future<void> _openNewChartFlow() async {
    await context.push('/input');
    _loadCharts();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final isMobile = ResponsiveHelper.useMobileLayout(context);
    final isWideDesktop = screenWidth >= 960;
    final horizontalPad = isMobile ? 16.0 : 24.0;
    final isProLabExpanded = _proLabExpandedOverride ?? (screenWidth >= 900);

    return PopScope(
      canPop: true,
      child: ScaffoldPage(
        header: PageHeader(
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'AstroNaksh',
                style: AppStyles.displayStyle(
                  context,
                  fontSize: isMobile ? 24 : 28,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                '${_greeting()} • Cosmic Overview',
                style: TextStyle(
                  fontSize: 12,
                  color: AppStyles.mutedTextOf(context),
                ),
              ),
            ],
          ),
          commandBar: CommandBar(
            overflowBehavior: CommandBarOverflowBehavior.dynamicOverflow,
            primaryItems: [
              CommandBarButton(
                icon: const Icon(FluentIcons.add),
                label: const Text('New Chart'),
                onPressed: _openNewChartFlow,
              ),
            ],
            secondaryItems: [
              CommandBarButton(
                icon: const Icon(FluentIcons.settings),
                label: const Text('Settings'),
                onPressed: () => context.push('/settings'),
              ),
            ],
          ),
        ),
        content: CustomScrollView(
          slivers: [
            // Top Hero Section: Today's Sky + My Chart / Onboarding
            SliverPadding(
              padding: EdgeInsets.fromLTRB(
                horizontalPad,
                16,
                horizontalPad,
                8,
              ),
              sliver: SliverToBoxAdapter(
                child: isWideDesktop
                    ? IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Expanded(
                              flex: 3,
                              child: PanchangDailyWidget(
                                onExplorePanchang: () =>
                                    context.push('/panchang'),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              flex: 2,
                              child: _buildPrimaryChartHero(context),
                            ),
                          ],
                        ),
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          PanchangDailyWidget(
                            onExplorePanchang: () => context.push('/panchang'),
                          ),
                          const SizedBox(height: 12),
                          _buildPrimaryChartHero(context),
                        ],
                      ),
              ),
            ),

            // Tier 1: Daily Essentials
            SliverPadding(
              padding: EdgeInsets.fromLTRB(
                horizontalPad,
                20,
                horizontalPad,
                0,
              ),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const CelestialSectionHeader(
                      title: 'Daily Essentials',
                      subtitle: 'Core horoscopes, matching, and daily guidance',
                    ),
                    const SizedBox(height: 14),
                    _buildActionGrid(
                      context,
                      actions: [
                        _QuickActionItem(
                          icon: FluentIcons.sunny,
                          title: 'Daily Rashifal',
                          subtitle: 'Daily sign horoscope',
                          color: AppStyles.accentOf(context),
                          onTap: () => context.push('/rashiphal'),
                        ),
                        _QuickActionItem(
                          icon: FluentIcons.heart_fill,
                          title: 'Match & Compare',
                          subtitle: 'Ashtakoot & compatibility',
                          color: AppStyles.lavenderTone,
                          onTap: () => context.push('/comparison'),
                        ),
                        _QuickActionItem(
                          icon: FluentIcons.calendar,
                          title: "Today's Panchang",
                          subtitle: 'Tithi, Muhurta & Hora',
                          color: AppStyles.warningColor,
                          onTap: () => context.push('/panchang'),
                        ),
                        _QuickActionItem(
                          icon: FluentIcons.chat,
                          title: 'Ask a Question',
                          subtitle: 'Horary (Prashna)',
                          color: AppStyles.beneficColor,
                          onTap: () {
                            Navigator.push(
                              context,
                              FluentPageRoute(
                                builder: (_) => const HoraryInputScreen(),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // Tier 2: Collapsible Pro Jyotish Lab
            SliverPadding(
              padding: EdgeInsets.fromLTRB(
                horizontalPad,
                20,
                horizontalPad,
                0,
              ),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    HoverButton(
                      onPressed: () {
                        setState(() {
                          _proLabExpandedOverride = !isProLabExpanded;
                        });
                      },
                      builder: (context, states) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Row(
                            children: [
                              Expanded(
                                child: CelestialSectionHeader(
                                  title: 'Pro Jyotish Lab',
                                  subtitle:
                                      'Electional Muhurta, KP 1-249 & Astronomical Tools',
                                  trailing: CelestialBadge(
                                    label: isProLabExpanded
                                        ? 'Hide Tools'
                                        : '4 Tools',
                                    icon: isProLabExpanded
                                        ? FluentIcons.chevron_up
                                        : FluentIcons.chevron_down,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                    if (isProLabExpanded) ...[
                      const SizedBox(height: 12),
                      _buildActionGrid(
                        context,
                        actions: [
                          _QuickActionItem(
                            icon: FluentIcons.diamond,
                            title: 'Muhurta Finder',
                            subtitle: 'Auspicious windows',
                            color: AppStyles.neutralColor,
                            onTap: () => context.push('/muhurta'),
                          ),
                          _QuickActionItem(
                            icon: FluentIcons.clock,
                            title: 'Vedic Clock',
                            subtitle: 'Ghati & Vighati',
                            color: AppStyles.lavenderTone,
                            onTap: () => context.push('/vedic-clock'),
                          ),
                          _QuickActionItem(
                            icon: FluentIcons.action_center,
                            title: 'KP 1-249 Prashna',
                            subtitle: 'Instant horary assistant',
                            color: AppStyles.accentOf(context),
                            onTap: () => context.push('/kp-prashna'),
                          ),
                          _QuickActionItem(
                            icon: FluentIcons.contrast,
                            title: 'Eclipse Predictor',
                            subtitle: 'Solar & lunar eclipses',
                            color: AppStyles.maleficColor,
                            onTap: () => context.push('/eclipses'),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),

            // Saved Charts Header + Search
            SliverPadding(
              padding: EdgeInsets.fromLTRB(
                horizontalPad,
                24,
                horizontalPad,
                12,
              ),
              sliver: SliverToBoxAdapter(
                child: Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      'Saved Charts',
                      style: AppStyles.displayStyle(
                        context,
                        fontSize: 23,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(
                      width: isMobile ? 210 : 260,
                      height: isMobile ? 40 : 36,
                      child: TextBox(
                        controller: _searchController,
                        placeholder: 'Search by name or city...',
                        prefix: const Padding(
                          padding: EdgeInsets.only(left: 10.0),
                          child: Icon(FluentIcons.search, size: 14),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Saved Charts Body
            if (_isLoading)
              SliverPadding(
                padding: EdgeInsets.symmetric(horizontal: horizontalPad),
                sliver: const SliverToBoxAdapter(
                  child: Column(
                    children: [
                      CelestialShimmer(height: 68, borderRadius: 12),
                      SizedBox(height: 10),
                      CelestialShimmer(height: 68, borderRadius: 12),
                      SizedBox(height: 10),
                      CelestialShimmer(height: 68, borderRadius: 12),
                    ],
                  ),
                ),
              )
            else if (_filteredCharts.isEmpty)
              SliverPadding(
                padding: EdgeInsets.symmetric(horizontal: horizontalPad),
                sliver: SliverToBoxAdapter(child: _buildEmptyCharts(context)),
              )
            else
              SliverPadding(
                padding: EdgeInsets.symmetric(horizontal: horizontalPad),
                sliver: SliverList.builder(
                  itemCount: _filteredCharts.length,
                  itemBuilder: (context, index) {
                    final chart = _filteredCharts[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _buildSavedChartRow(context, chart, isMobile),
                    );
                  },
                ),
              ),

            const SliverToBoxAdapter(child: SizedBox(height: 32)),
          ],
        ),
      ),
    );
  }

  Widget _buildPrimaryChartHero(BuildContext context) {
    final chart = _primaryChart;
    final accent = AppStyles.accentOf(context);

    if (chart == null) {
      return CelestialCard(
        accentBorder: true,
        borderRadius: 16,
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CelestialBadge(
                  label: 'GET STARTED',
                  icon: FluentIcons.favorite_star,
                  color: accent,
                ),
                const SizedBox(height: 12),
                Text(
                  'Begin Your Celestial Journey',
                  style: AppStyles.displayStyle(
                    context,
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Generate your Vedic birth chart, Dashas, and personalized daily guidance in seconds.',
                  style: TextStyle(
                    fontSize: 13,
                    color: AppStyles.mutedTextOf(context),
                    height: 1.4,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _openNewChartFlow,
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(FluentIcons.add, size: 14),
                  SizedBox(width: 8),
                  Text('Create Your Kundli'),
                ],
              ),
            ),
          ],
        ),
      );
    }

    final displayName = chart.name?.trim().isNotEmpty == true
        ? chart.name!.trim()
        : 'Unnamed Chart';

    return CelestialCard(
      accentBorder: true,
      borderRadius: 16,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CelestialBadge(
                    label: 'MY CHART',
                    icon: FluentIcons.favorite_star_fill,
                    color: accent,
                  ),
                  const Spacer(),
                  Icon(FluentIcons.contact_card, size: 18, color: accent),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                displayName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppStyles.displayStyle(
                  context,
                  fontSize: 25,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                _formatDateTime(chart.birthTime),
                style: AppStyles.tabularStyle(
                  context,
                  fontSize: 13,
                  color: AppStyles.mutedTextOf(context),
                ),
              ),
              if (chart.locationName != null &&
                  chart.locationName!.isNotEmpty) ...[
                const SizedBox(height: 2),
                Text(
                  chart.locationName!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12.5,
                    color: AppStyles.mutedTextOf(context),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 10,
            runSpacing: 8,
            children: [
              FilledButton(
                onPressed: () => _openChart(chart),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('Open Kundli'),
                    SizedBox(width: 6),
                    Icon(FluentIcons.chevron_right, size: 12),
                  ],
                ),
              ),
              Button(onPressed: _openNewChartFlow, child: const Text('New Chart')),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActionGrid(
    BuildContext context, {
    required List<_QuickActionItem> actions,
  }) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final columns = width >= 1000
            ? 4
            : width >= 520
            ? 2
            : 1;
        const spacing = 12.0;
        final itemWidth = (width - spacing * (columns - 1)) / columns;

        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: [
            for (final item in actions)
              SizedBox(
                width: itemWidth,
                child: _buildQuickActionTile(context, item),
              ),
          ],
        );
      },
    );
  }

  Widget _buildQuickActionTile(BuildContext context, _QuickActionItem item) {
    return CelestialCard(
      onPressed: item.onTap,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: item.color.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: item.color.withValues(alpha: 0.3),
                width: 1,
              ),
            ),
            child: Icon(item.icon, color: item.color, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  item.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  item.subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    color: AppStyles.mutedTextOf(context),
                  ),
                ),
              ],
            ),
          ),
          Icon(
            FluentIcons.chevron_right,
            color: AppStyles.mutedTextOf(context),
            size: 14,
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyCharts(BuildContext context) {
    final isSearch = _searchController.text.trim().isNotEmpty;
    if (isSearch) {
      return CelestialCard(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: Text(
            'No saved charts match "${_searchController.text.trim()}".',
            style: TextStyle(color: AppStyles.mutedTextOf(context)),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CelestialCard(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppStyles.accentOf(context).withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  FluentIcons.contact_list,
                  color: AppStyles.accentOf(context),
                  size: 22,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'No saved charts yet',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Create your own birth chart or explore a sample chart below.',
                      style: TextStyle(
                        fontSize: 12.5,
                        color: AppStyles.mutedTextOf(context),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              FilledButton(
                onPressed: _openNewChartFlow,
                child: const Text('New Chart'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        const CelestialSectionHeader(
          title: 'Explore Famous Charts',
          subtitle: 'One-tap interactive Vedic charts to preview',
        ),
        const SizedBox(height: 12),
        LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final columns = width >= 900
                ? 3
                : width >= 540
                ? 2
                : 1;
            const spacing = 12.0;
            final cardWidth = (width - spacing * (columns - 1)) / columns;

            return Wrap(
              spacing: spacing,
              runSpacing: spacing,
              children: SampleCharts.samples.map((sample) {
                final initial = sample.name.isNotEmpty
                    ? sample.name[0].toUpperCase()
                    : 'C';
                return SizedBox(
                  width: cardWidth,
                  child: CelestialCard(
                    onPressed: () => context.push('/chart', extra: sample),
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      children: [
                        Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: AppStyles.accentOf(
                              context,
                            ).withValues(alpha: 0.14),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: AppStyles.accentOf(
                                context,
                              ).withValues(alpha: 0.35),
                            ),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            initial,
                            style: AppStyles.displayStyle(
                              context,
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              color: AppStyles.accentOf(context),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                sample.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 14,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                sample.place,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppStyles.mutedTextOf(context),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          FluentIcons.chevron_right,
                          size: 14,
                          color: AppStyles.mutedTextOf(context),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            );
          },
        ),
      ],
    );
  }

  Widget _buildSavedChartRow(BuildContext context, Chart chart, bool isMobile) {
    final name = chart.name?.trim().isNotEmpty == true
        ? chart.name!.trim()
        : 'Unknown';
    final initial = name[0].toUpperCase();
    final isPrimary = _primaryChart?.id == chart.id;
    final accent = AppStyles.accentOf(context);

    return CelestialCard(
      onPressed: () => _openChart(chart),
      accentBorder: isPrimary,
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 12 : 16,
        vertical: isMobile ? 12 : 10,
      ),
      child: Row(
        children: [
          Container(
            width: isMobile ? 44 : 40,
            height: isMobile ? 44 : 40,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.14),
              shape: BoxShape.circle,
              border: Border.all(color: accent.withValues(alpha: 0.32)),
            ),
            alignment: Alignment.center,
            child: Text(
              initial,
              style: AppStyles.displayStyle(
                context,
                fontSize: 19,
                fontWeight: FontWeight.w700,
                color: accent,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: isMobile ? 15 : 14,
                        ),
                      ),
                    ),
                    if (isPrimary) ...[
                      const SizedBox(width: 8),
                      CelestialBadge(label: 'Primary', color: accent),
                    ],
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  '${_formatDateTime(chart.birthTime)}'
                  '${chart.locationName != null && chart.locationName!.isNotEmpty ? ' • ${chart.locationName}' : ''}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppStyles.tabularStyle(
                    context,
                    fontSize: isMobile ? 12.5 : 12,
                    color: AppStyles.mutedTextOf(context),
                  ),
                ),
              ],
            ),
          ),
          Tooltip(
            message: isPrimary ? 'Pinned as Primary' : 'Pin as Primary Chart',
            child: IconButton(
              icon: Icon(
                isPrimary
                    ? FluentIcons.favorite_star_fill
                    : FluentIcons.favorite_star,
                color: isPrimary ? accent : AppStyles.mutedTextOf(context),
                size: isMobile ? 20 : 16,
              ),
              onPressed: () => _togglePrimaryChart(chart),
            ),
          ),
          Tooltip(
            message: 'Delete Chart',
            child: IconButton(
              icon: Icon(
                FluentIcons.delete,
                color: AppStyles.maleficColor,
                size: isMobile ? 20 : 16,
              ),
              onPressed: () => _confirmDeleteChart(chart),
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickActionItem {
  const _QuickActionItem({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;
}
