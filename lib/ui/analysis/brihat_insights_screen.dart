import 'package:fluent_ui/fluent_ui.dart';
import 'package:jyotish/analysis.dart';
import 'package:jyotish/core.dart';
import 'package:jyotish/systems.dart';

import '../../core/ephemeris_manager.dart';
import '../../core/utils/formatters.dart';
import '../../data/models.dart';
import '../styles.dart';
import '../utils/responsive_helper.dart';
import '../widgets/celestial_widgets.dart';

/// Displays Brihat Horoscope parity modules:
/// Avakahada Chakra, Ghaat Chakra & Anukool Bindu, Ank Jyotish (Numerology),
/// Shubh Ghadi & Classical Remedies, and Western/Cusp Aspects.
class BrihatInsightsScreen extends StatefulWidget {
  const BrihatInsightsScreen({super.key, required this.chartData});

  final CompleteChartData chartData;

  @override
  State<BrihatInsightsScreen> createState() => _BrihatInsightsScreenState();
}

class _BrihatInsightsScreenState extends State<BrihatInsightsScreen> {
  int _selectedTab = 0;
  ShubhGhadiCategory _selectedCategory = ShubhGhadiCategory.marriage;

  bool _isLoading = true;
  String? _error;

  AvakahadaChakra? _avakahada;
  GhaatAndAnukoolReport? _ghaatReport;
  NumerologyReport? _numerology;
  RemedialReport? _remedies;
  DashaResult? _vimshottariDasha;
  List<ShubhGhadiWindow> _shubhGhadi = const [];
  List<WesternAspectInfo> _westernAspects = const [];
  List<WesternCuspAspect> _cuspAspects = const [];

  @override
  void initState() {
    super.initState();
    _loadAll();
  }

  Future<void> _loadAll() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final jyotish = EphemerisManager.jyotish;
      final birth = widget.chartData.birthData;
      final chart = widget.chartData.baseChart;
      final loc = GeographicLocation(
        latitude: birth.location.latitude,
        longitude: birth.location.longitude,
        timezone: birth.timezone.isNotEmpty ? birth.timezone : null,
      );

      final (sunrise, _) = await jyotish.getSunriseSunset(
        date: birth.dateTime,
        location: loc,
      );
      final effectiveSunrise =
          sunrise ??
          DateTime(
            birth.dateTime.year,
            birth.dateTime.month,
            birth.dateTime.day,
            6,
            0,
          );

      final avakahada = jyotish.calculateAvakahadaChakra(
        chart: chart,
        dateTime: birth.dateTime,
        location: loc,
        sunrise: effectiveSunrise,
      );
      final ghaatReport = jyotish.calculateGhaatAndAnukool(chart: chart);
      final numerology = jyotish.calculateNumerology(
        name: birth.name,
        birthDate: birth.dateTime,
      );
      final remedies = jyotish.calculateRemedies(chart: chart);
      final dashaResult = await jyotish.getVimshottariDasha(natalChart: chart);
      final shubhGhadi = jyotish.calculateShubhGhadi(
        chart: chart,
        vimshottariDasha: dashaResult,
        category: _selectedCategory,
      );
      final westernAspects = jyotish.calculateWesternAspects(chart);
      final cuspAspects = jyotish.calculateCuspAspects(
        chart: chart,
        cusps: chart.houses.cusps,
      );

      if (!mounted) return;
      setState(() {
        _avakahada = avakahada;
        _ghaatReport = ghaatReport;
        _numerology = numerology;
        _remedies = remedies;
        _vimshottariDasha = dashaResult;
        _shubhGhadi = shubhGhadi;
        _westernAspects = westernAspects;
        _cuspAspects = cuspAspects;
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

  void _updateShubhGhadiCategory(ShubhGhadiCategory category) {
    final dasha = _vimshottariDasha;
    if (dasha == null) return;
    setState(() {
      _selectedCategory = category;
      _shubhGhadi = EphemerisManager.jyotish.calculateShubhGhadi(
        chart: widget.chartData.baseChart,
        vimshottariDasha: dasha,
        category: category,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final accent = AppStyles.accentOf(context);
    const tabs = [
      (FluentIcons.compass_n_w, 'Avakahada & Ghaat'),
      (FluentIcons.number_field, 'Ank Jyotish'),
      (FluentIcons.diamond, 'Remedies & Shubh Ghadi'),
      (FluentIcons.flow_chart, 'Western & Cusp Aspects'),
    ];

    return ScaffoldPage(
      header: PageHeader(
        title: const Text('Brihat Horoscope Insights'),
        leading: IconButton(
          icon: const Icon(FluentIcons.back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      content: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: tabs.asMap().entries.map((entry) {
                  final idx = entry.key;
                  final (icon, label) = entry.value;
                  final selected = _selectedTab == idx;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: Button(
                      style: selected
                          ? ButtonStyle(
                              backgroundColor: WidgetStateProperty.all(
                                accent.withValues(alpha: 0.16),
                              ),
                            )
                          : null,
                      onPressed: () => setState(() => _selectedTab = idx),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(icon, size: 15, color: selected ? accent : null),
                          const SizedBox(width: 6),
                          Text(
                            label,
                            style: TextStyle(
                              fontWeight: selected
                                  ? FontWeight.w600
                                  : FontWeight.normal,
                              color: selected ? accent : null,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
          Expanded(
            child: _isLoading
                ? const Center(child: ProgressRing())
                : _error != null
                ? Center(
                    child: InfoBar(
                      title: const Text('Calculation Error'),
                      content: Text(_error!),
                      severity: InfoBarSeverity.error,
                    ),
                  )
                : switch (_selectedTab) {
                    0 => _buildAvakahadaGhaatTab(context, accent),
                    1 => _buildNumerologyTab(context, accent),
                    2 => _buildRemediesShubhGhadiTab(context, accent),
                    _ => _buildAspectsTab(context, accent),
                  },
          ),
        ],
      ),
    );
  }

  Widget _buildAvakahadaGhaatTab(BuildContext context, Color accent) {
    final ava = _avakahada;
    final ghaat = _ghaatReport?.ghaatChakra;
    final anukool = _ghaatReport?.anukoolBindu;

    return ListView(
      padding: context.responsiveBodyPadding,
      children: [
        if (ava != null) ...[
          const CelestialSectionHeader(
            title: 'Avakahada Chakra & Astronomical Birth Data',
            subtitle: 'Paya, Varna, Yoni, Gana, Vashya, Nadi & Sidereal Time',
          ),
          const SizedBox(height: 10),
          CelestialCard(
            padding: const EdgeInsets.all(14),
            child: Wrap(
              spacing: 16,
              runSpacing: 10,
              children: [
                _kv('Paya', '${ava.paya.english} (${ava.paya.sanskrit})'),
                _kv('Varna', ava.varna),
                _kv('Yoni', ava.yoni),
                _kv('Gana', ava.gana),
                _kv('Vashya', ava.vashya),
                _kv('Nadi', ava.nadi),
                _kv(
                  'Lagna',
                  '${ava.lagna.name} (${ava.lagnaLord.displayName})',
                ),
                _kv(
                  'Moon Rashi',
                  '${ava.rashi.name} (${ava.rashiLord.displayName})',
                ),
                _kv(
                  'Nakshatra',
                  '${ava.nakshatra.name} Pada ${ava.nakshatraPada} (${ava.nakshatraLord.displayName})',
                ),
                _kv('Sun Sign (Indian)', ava.sunSignIndian.name),
                _kv('Sun Sign (Western)', ava.sunSignWestern.name),
                _kv('Ishtakaal', ava.formattedIshtakaal),
                _kv('Julian Day', ava.julianDay.toStringAsFixed(4)),
                _kv('Ayanamsa', '${ava.ayanamsa.toStringAsFixed(4)}°'),
                _kv('Dasha Balance', ava.dashaBalanceDescription),
              ],
            ),
          ),
          const SizedBox(height: 18),
        ],
        if (ghaat != null) ...[
          CelestialSectionHeader(
            title: 'Ghaat Chakra (Inauspicious Triggers)',
            subtitle: 'Based on natal Moon Rashi (${ghaat.moonRashi.name})',
          ),
          const SizedBox(height: 10),
          CelestialCard(
            padding: const EdgeInsets.all(14),
            child: Wrap(
              spacing: 16,
              runSpacing: 10,
              children: [
                _kv('Ghaat Day', ghaat.ghaatDay),
                _kv(
                  'Ghaat Tithi',
                  '${ghaat.ghaatTithiGroup} (${ghaat.ghaatTithiNumbers.join(', ')})',
                ),
                _kv('Ghaat Nakshatra', ghaat.ghaatNakshatra),
                _kv('Ghaat Yoga', ghaat.ghaatYoga),
                _kv('Ghaat Karana', ghaat.ghaatKarana),
                _kv('Ghaat Month', ghaat.ghaatMonth),
                _kv('Ghaat Prahara', '${ghaat.ghaatPrahara}'),
                _kv('Ghaat Rashi', ghaat.ghaatRashi.name),
                _kv('Ghaat Lagna', ghaat.ghaatLagna.name),
                _kv(
                  'Ghaat Planets',
                  ghaat.ghaatPlanets.map((p) => p.displayName).join(', '),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
        ],
        if (anukool != null) ...[
          const CelestialSectionHeader(
            title: 'Anukool Bindu (Favourable Points)',
            subtitle: 'Lucky numbers, years, signs, metal & stone',
          ),
          const SizedBox(height: 10),
          CelestialCard(
            padding: const EdgeInsets.all(14),
            child: Wrap(
              spacing: 16,
              runSpacing: 10,
              children: [
                _kv('Lucky Number', '${anukool.luckyNumber}'),
                _kv('Good Numbers', anukool.goodNumbers.join(', ')),
                _kv(
                  'Inauspicious Numbers',
                  anukool.inauspiciousNumbers.join(', '),
                ),
                _kv('Lucky Years', anukool.luckyYears.join(', ')),
                _kv('Lucky Days', anukool.luckyDays.join(', ')),
                _kv(
                  'Benefic Planets',
                  anukool.beneficPlanets.map((p) => p.displayName).join(', '),
                ),
                _kv(
                  'Friendly Signs',
                  anukool.friendlySigns.map((s) => s.name).join(', '),
                ),
                _kv(
                  'Favourable Lagnas',
                  anukool.favourableLagnas.map((s) => s.name).join(', '),
                ),
                _kv('Lucky Metal', anukool.luckyMetal),
                _kv('Lucky Stone', anukool.luckyStone),
              ],
            ),
          ),
        ],
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _buildNumerologyTab(BuildContext context, Color accent) {
    final numReport = _numerology;
    if (numReport == null) return const SizedBox.shrink();

    return ListView(
      padding: context.responsiveBodyPadding,
      children: [
        const CelestialSectionHeader(
          title: 'Ank Jyotish (Vedic & Chaldean Numerology)',
          subtitle: 'Derived from full birth name and date of birth',
        ),
        const SizedBox(height: 10),
        CelestialCard(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              _numberCircle(context, 'Mulank', numReport.mulank, accent),
              const SizedBox(width: 14),
              _numberCircle(
                context,
                'Bhagyank',
                numReport.bhagyank,
                AppStyles.beneficColor,
              ),
              const SizedBox(width: 14),
              _numberCircle(
                context,
                'Namank',
                numReport.namank,
                AppStyles.lavenderTone,
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        CelestialCard(
          padding: const EdgeInsets.all(14),
          child: Wrap(
            spacing: 16,
            runSpacing: 10,
            children: [
              _kv('Ruling Planet', numReport.rulingPlanet.displayName),
              _kv('Presiding Deity', numReport.presidingDeity),
              _kv('Lucky Gemstone', numReport.luckyGemstone),
              _kv('Lucky Color', numReport.luckyColor),
              _kv('Lucky Direction', numReport.luckyDirection),
              _kv('Fasting Day', numReport.fastingDay),
              _kv('Lucky Numbers', numReport.luckyNumbers.join(', ')),
              _kv('Lucky Dates', numReport.luckyDates.join(', ')),
              _kv('Lucky Days', numReport.luckyDays.join(', ')),
              _kv('Lucky Letters', numReport.luckyLetters.join(', ')),
              _kv(
                'Lucky Signs',
                numReport.luckySigns.map((s) => s.name).join(', '),
              ),
              _kv('Beej Mantra', numReport.beejMantra),
            ],
          ),
        ),
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _buildRemediesShubhGhadiTab(BuildContext context, Color accent) {
    final rem = _remedies;

    return ListView(
      padding: context.responsiveBodyPadding,
      children: [
        if (rem != null) ...[
          const CelestialSectionHeader(
            title: 'Classical Gemstones, Jadi, Rudraksha & Yantra',
            subtitle: 'Brihat Horoscope remedial prescriptions',
          ),
          const SizedBox(height: 10),
          for (final gem in [rem.lifeStone, rem.punyaStone, rem.bhagyaStone])
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: CelestialCard(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        CelestialBadge(label: gem.category, color: accent),
                        const SizedBox(width: 10),
                        Text(
                          '${gem.gemstoneName} (${gem.planet.displayName})',
                          style: FluentTheme.of(context).typography.bodyStrong,
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Min ${gem.minimumRatti} Ratti • ${gem.metal} • ${gem.finger}',
                      style: FluentTheme.of(context).typography.caption,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Mantra: ${gem.mantra}',
                      style: FluentTheme.of(context).typography.caption,
                    ),
                  ],
                ),
              ),
            ),
          CelestialCard(
            padding: const EdgeInsets.all(14),
            child: Wrap(
              spacing: 16,
              runSpacing: 10,
              children: [
                _kv('Remedial Planet', rem.remedialPlanet.displayName),
                _kv('Herbal Root (Jadi)', rem.jadiName),
                _kv(
                  'Rudraksha',
                  '${rem.rudrakshaMukhi}-Mukhi (${rem.rudrakshaName})',
                ),
                _kv('Yantra', rem.yantraName),
                _kv('Beej Mantra', rem.beejMantra),
                _kv('Charity Items', rem.charityItems.join(', ')),
              ],
            ),
          ),
          const SizedBox(height: 18),
        ],
        const CelestialSectionHeader(
          title: 'Shubh Ghadi (Favourable Life-Event Dasha Windows)',
          subtitle: 'Scored Vimshottari Mahadasha-Antardasha periods',
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: ShubhGhadiCategory.values.map((cat) {
            final selected = _selectedCategory == cat;
            return Button(
              style: selected
                  ? ButtonStyle(
                      backgroundColor: WidgetStateProperty.all(
                        accent.withValues(alpha: 0.16),
                      ),
                    )
                  : null,
              onPressed: () => _updateShubhGhadiCategory(cat),
              child: Text(cat.label),
            );
          }).toList(),
        ),
        const SizedBox(height: 12),
        ..._shubhGhadi
            .take(24)
            .map(
              (w) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: CelestialCard(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${w.mahadashaLord.displayName} / ${w.antardashaLord.displayName}',
                              style: FluentTheme.of(
                                context,
                              ).typography.bodyStrong,
                            ),
                            Text(
                              '${AppFormatters.formatDate(w.startDate)} – ${AppFormatters.formatDate(w.endDate)}',
                              style: FluentTheme.of(context).typography.caption,
                            ),
                          ],
                        ),
                      ),
                      CelestialBadge(
                        label: '${w.rating.label} (${w.score})',
                        color: w.rating == ShubhGhadiRating.sarvottam
                            ? AppStyles.beneficColor
                            : w.rating == ShubhGhadiRating.uttam
                            ? accent
                            : AppStyles.neutralColor,
                      ),
                    ],
                  ),
                ),
              ),
            ),
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _buildAspectsTab(BuildContext context, Color accent) {
    return ListView(
      padding: context.responsiveBodyPadding,
      children: [
        const CelestialSectionHeader(
          title: 'Western Planet-to-Planet Aspects',
          subtitle:
              'Conjunction, Sextile, Square, Trine, Opposition & minor orbs',
        ),
        const SizedBox(height: 10),
        if (_westernAspects.isEmpty)
          const Text('No Western planetary aspects within orb.')
        else
          ..._westernAspects.map(
            (a) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: CelestialCard(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${a.aspectingPlanet.displayName} ${a.type.english} ${a.aspectedPlanet.displayName}',
                        style: FluentTheme.of(context).typography.bodyStrong,
                      ),
                    ),
                    Text(
                      'Orb ${a.orb.toStringAsFixed(2)}° • ${a.isApplying ? 'Applying' : 'Separating'}',
                      style: FluentTheme.of(context).typography.caption,
                    ),
                  ],
                ),
              ),
            ),
          ),
        const SizedBox(height: 18),
        const CelestialSectionHeader(
          title: 'Bhava Madhya / KP Sandhi Cusp Aspects',
          subtitle: 'Planetary aspects onto house cusps',
        ),
        const SizedBox(height: 10),
        if (_cuspAspects.isEmpty)
          const Text('No planetary cusp aspects within orb.')
        else
          ..._cuspAspects.map(
            (c) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: CelestialCard(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${c.planet.displayName} ${c.type.english} House ${c.houseNumber} Cusp',
                        style: FluentTheme.of(context).typography.bodyStrong,
                      ),
                    ),
                    Text(
                      'Orb ${c.orb.toStringAsFixed(2)}° (Weight ${c.weight})',
                      style: FluentTheme.of(context).typography.caption,
                    ),
                  ],
                ),
              ),
            ),
          ),
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _kv(String label, String value) {
    return SizedBox(
      width: 240,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: FluentTheme.of(context).typography.caption?.copyWith(
              color: AppStyles.mutedTextOf(context),
            ),
          ),
          const SizedBox(height: 2),
          Text(value, style: FluentTheme.of(context).typography.bodyStrong),
        ],
      ),
    );
  }

  Widget _numberCircle(
    BuildContext context,
    String title,
    int value,
    Color color,
  ) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withValues(alpha: 0.35)),
        ),
        child: Column(
          children: [
            Text(
              '$value',
              style: AppStyles.displayStyle(
                context,
                fontSize: 26,
                fontWeight: FontWeight.w700,
              ).copyWith(color: color),
            ),
            const SizedBox(height: 4),
            Text(title, style: FluentTheme.of(context).typography.caption),
          ],
        ),
      ),
    );
  }
}
