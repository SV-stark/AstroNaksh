import 'package:jyotish/core.dart' as j;
import 'package:jyotish/transit.dart' as j;

import '../../core/astro_utils.dart';
import '../../core/utils/formatters.dart';
import '../../data/models.dart';
import '../core/ephemeris_manager.dart';

/// Transit Analysis (Gochara) System
/// Analyzes current planetary positions relative to natal chart
class TransitAnalysis {
  final j.Jyotish _jyotish = EphemerisManager.jyotish;
  final j.GocharaVedhaService _vedhaService = j.GocharaVedhaService();

  /// Calculate transit chart for a specific date
  Future<TransitChart> calculateTransitChart(
    CompleteChartData natalChart,
    DateTime transitDate,
  ) async {
    await EphemerisManager.ensureEphemerisData();

    final location = j.GeographicLocation(
      latitude: natalChart.birthData.location.latitude,
      longitude: natalChart.birthData.location.longitude,
      altitude: 0,
      timezone: AstroUtils.resolveTimezone(
        natalChart.birthData.location.latitude,
        natalChart.birthData.location.longitude,
        preferredTimezone: natalChart.birthData.timezone,
      ),
    );

    final transitPositions = await _jyotish.calculateVedicChart(
      dateTime: transitDate,
      location: location,
    );

    final transitInfoMap = await _jyotish.getTransitPositions(
      natalChart: natalChart.baseChart,
      transitDateTime: transitDate,
      location: location,
    );

    final aspects = _mapLibraryAspects(natalChart, transitInfoMap);
    final gochara = _calculateGocharaPositions(natalChart, transitPositions);
    final moonTransit = _analyzeMoonTransit(natalChart, transitPositions);

    final specialTransits = await _jyotish.calculateSpecialTransits(
      natalChart: natalChart.baseChart,
      checkDate: transitDate,
      location: location,
    );

    final saturnTransit = _mapSaturnTransit(
      natalChart,
      transitPositions,
      specialTransits,
    );
    final jupiterTransit = _analyzeJupiterTransit(natalChart, transitPositions);
    final rahuKetuTransit = _analyzeRahuKetuTransit(
      natalChart,
      transitPositions,
    );
    final natalMoonInfo = natalChart.baseChart.planets[j.Planet.moon];
    final moonNakshatraIndex =
        (natalMoonInfo?.position.nakshatraIndex ?? 0) + 1;
    final vedha = analyzeVedha(
      moonNakshatra: moonNakshatraIndex,
      gocharaPositions: gochara.positions,
    );

    return TransitChart(
      transitDate: transitDate,
      natalChart: natalChart,
      transitPositions: transitPositions,
      aspects: aspects,
      gochara: gochara,
      moonTransit: moonTransit,
      saturnTransit: saturnTransit,
      jupiterTransit: jupiterTransit,
      rahuKetuTransit: rahuKetuTransit,
      vedha: vedha,
    );
  }

  /// Analyze Gochara Vedha (transit obstructions) for all transits
  VedhaAnalysis analyzeVedha({
    required int moonNakshatra,
    required Map<j.Planet, int> gocharaPositions,
  }) {
    final libraryResults = _vedhaService.calculateMultipleVedha(
      transits: gocharaPositions,
      moonNakshatra: moonNakshatra,
    );

    final affectedTransits = <j.Planet>[];
    final planets = gocharaPositions.keys.toList();
    for (var i = 0; i < libraryResults.length && i < planets.length; i++) {
      if (libraryResults[i].isObstructed) {
        affectedTransits.add(planets[i]);
      }
    }

    return VedhaAnalysis(
      results: libraryResults,
      affectedTransits: affectedTransits,
      summary: _generateVedhaSummary(libraryResults, affectedTransits),
    );
  }

  /// Find favorable transit periods when specific planets are not obstructed
  Future<List<LocalFavorablePeriod>> findFavorableTransitPeriods({
    required CompleteChartData natalChart,
    required j.Planet targetPlanet,
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    final periods = <LocalFavorablePeriod>[];
    var currentDate = startDate;
    LocalFavorablePeriod? currentPeriod;

    while (currentDate.isBefore(endDate)) {
      final transitChart = await calculateTransitChart(natalChart, currentDate);
      final moonNakshatra =
          natalChart
              .baseChart
              .planets[j.Planet.moon]
              ?.position
              .nakshatraIndex ??
          0;

      final vedha = analyzeVedha(
        moonNakshatra: moonNakshatra + 1,
        gocharaPositions: transitChart.gochara.positions,
      );

      final isUnobstructed = !vedha.affectedTransits.contains(targetPlanet);
      final isFavorableHouse = transitChart.gochara.isFavorable(targetPlanet);

      if (isUnobstructed && isFavorableHouse) {
        if (currentPeriod == null) {
          currentPeriod = LocalFavorablePeriod(
            planet: targetPlanet,
            startDate: currentDate,
            endDate: currentDate,
            reason: 'Unobstructed favorable transit',
          );
        } else {
          currentPeriod = LocalFavorablePeriod(
            planet: targetPlanet,
            startDate: currentPeriod.startDate,
            endDate: currentDate,
            reason: currentPeriod.reason,
          );
        }
      } else if (currentPeriod != null) {
        periods.add(currentPeriod);
        currentPeriod = null;
      }

      currentDate = currentDate.add(const Duration(days: 1));
    }

    if (currentPeriod != null) {
      periods.add(currentPeriod);
    }

    return periods;
  }

  String _generateVedhaSummary(
    List<j.VedhaResult> results,
    List<j.Planet> affected,
  ) {
    if (affected.isEmpty) {
      return 'No transits are currently obstructed. All Gochara effects active.';
    }

    final buffer = StringBuffer();
    buffer.write('${affected.length} transit(s) obstructed: ');
    buffer.write(affected.map((p) => p.displayName).join(', '));
    return buffer.toString();
  }

  List<TransitAspect> _mapLibraryAspects(
    CompleteChartData natalChart,
    Map<j.Planet, j.TransitInfo> transitInfoMap,
  ) {
    final aspects = <TransitAspect>[];

    transitInfoMap.forEach((transitPlanet, info) {
      for (final aspectInfo in info.aspectsToNatal) {
        aspects.add(
          TransitAspect(
            transitPlanet: transitPlanet,
            natalPlanet: aspectInfo.aspectedPlanet,
            aspectType: _mapAspectType(aspectInfo.type),
            orb: aspectInfo.exactOrb.abs(),
            isApplying: aspectInfo.isApplying,
            effect: _calculateAspectEffect(
              transitPlanet,
              aspectInfo.aspectedPlanet,
              _mapAspectType(aspectInfo.type),
              natalChart,
            ),
          ),
        );
      }
    });

    aspects.sort((a, b) => a.orb.compareTo(b.orb));
    return aspects;
  }

  LocalAspectType _mapAspectType(j.AspectType type) {
    switch (type) {
      case j.AspectType.conjunction:
        return LocalAspectType.conjunction;
      case j.AspectType.opposition:
        return LocalAspectType.opposition;
      case j.AspectType.trine5th:
      case j.AspectType.trine9th:
      case j.AspectType.jupiterSpecial5th:
      case j.AspectType.jupiterSpecial9th:
        return LocalAspectType.trine;
      case j.AspectType.square4th:
      case j.AspectType.square10th:
      case j.AspectType.marsSpecial4th:
      case j.AspectType.saturnSpecial10th:
        return LocalAspectType.square;
      case j.AspectType.sextile3rd:
      case j.AspectType.sextile11th:
      case j.AspectType.saturnSpecial3rd:
        return LocalAspectType.sextile;
      case j.AspectType.marsSpecial8th:
        return LocalAspectType.square;
    }
  }

  /// Map library Saturn transit result to local model
  SaturnTransitAnalysis _mapSaturnTransit(
    CompleteChartData natalChart,
    j.VedicChart transitChart,
    j.SpecialTransits specialTransits,
  ) {
    final status = specialTransits.sadeSati;
    final dhaiya = specialTransits.dhaiya;
    final saturnInfo = transitChart.planets[j.Planet.saturn];

    final moonInfo = natalChart.baseChart.planets[j.Planet.moon];
    var houseFromMoon = 0;
    if (moonInfo != null && saturnInfo != null) {
      final moonSign = moonInfo.position.zodiacSignIndex;
      final saturnSign = saturnInfo.position.zodiacSignIndex;
      houseFromMoon = ((saturnSign - moonSign + 12) % 12) + 1;
    }

    return SaturnTransitAnalysis(
      transitSign: saturnInfo?.position.zodiacSignIndex ?? 0,
      houseFromMoon: houseFromMoon,
      sadeSatiPhase: _mapSadeSatiPhase(status.phase),
      isDhaiya: dhaiya.isActive,
      dhaiyaType: _mapDhaiyaType(dhaiya.type),
      kantakaShani: dhaiya.isActive,
      isRetrograde: saturnInfo?.isRetrograde ?? false,
      effects: [
        if (status.isActive) status.description,
        if (dhaiya.isActive) dhaiya.description,
        if (saturnInfo?.isRetrograde ?? false)
          'Saturn retrograde - Periodic review and delays',
      ],
      recommendations: [
        if (status.isActive) 'Practice patience and discipline',
        if (dhaiya.isActive) 'Avoid major financial risks',
        if (status.isActive || dhaiya.isActive)
          'Follow regular spiritual or health routines',
      ],
    );
  }

  LocalSadeSatiPhase _mapSadeSatiPhase(j.SadeSatiPhase? phase) {
    if (phase == null) return LocalSadeSatiPhase.none;
    switch (phase) {
      case j.SadeSatiPhase.rising:
        return LocalSadeSatiPhase.rising;
      case j.SadeSatiPhase.peak:
        return LocalSadeSatiPhase.peak;
      case j.SadeSatiPhase.setting:
        return LocalSadeSatiPhase.setting;
    }
  }

  LocalDhaiyaType _mapDhaiyaType(j.DhaiyaType? type) {
    if (type == null) return LocalDhaiyaType.none;
    switch (type) {
      case j.DhaiyaType.fourth:
        return LocalDhaiyaType.fourth;
      case j.DhaiyaType.eighth:
        return LocalDhaiyaType.eighth;
    }
  }

  /// Calculate Gochara (house transit) positions from Moon
  GocharaPositions _calculateGocharaPositions(
    CompleteChartData natalChart,
    j.VedicChart transitChart,
  ) {
    final positions = <j.Planet, int>{};
    final moonInfo = natalChart.baseChart.planets[j.Planet.moon];

    if (moonInfo != null) {
      final moonSign = moonInfo.position.zodiacSignIndex;

      transitChart.planets.forEach((planet, info) {
        final transitSign = info.position.zodiacSignIndex;
        final house = ((transitSign - moonSign + 12) % 12) + 1;
        positions[planet] = house;
      });

      return GocharaPositions(positions: positions, moonSign: moonSign);
    }

    return GocharaPositions(positions: {}, moonSign: 0);
  }

  /// Analyze Moon transit (Tithi, Nakshatra, house placement)
  MoonTransitAnalysis _analyzeMoonTransit(
    CompleteChartData natalChart,
    j.VedicChart transitChart,
  ) {
    final moonInfo = transitChart.planets[j.Planet.moon];
    final natalMoonInfo = natalChart.baseChart.planets[j.Planet.moon];

    if (moonInfo == null || natalMoonInfo == null) {
      return MoonTransitAnalysis(
        transitSign: 0,
        houseFromNatalMoon: 0,
        tithi: 1,
        nakshatra: 'Unknown',
        isFavorable: false,
        quality: TransitQuality.challenging,
        recommendations: [],
      );
    }

    final transitSign = moonInfo.position.zodiacSignIndex;
    final natalMoonSign = natalMoonInfo.position.zodiacSignIndex;
    final houseFromMoon = ((transitSign - natalMoonSign + 12) % 12) + 1;

    final favorableHouses = [3, 6, 7, 10, 11];
    final mediumHouses = [1, 2, 4, 5, 9];

    TransitQuality quality;
    var isFavorable = false;
    var recommendations = <String>[];

    if (favorableHouses.contains(houseFromMoon)) {
      quality = TransitQuality.favorable;
      isFavorable = true;
      recommendations = [
        'Good time for emotional stability and social activities',
      ];
    } else if (mediumHouses.contains(houseFromMoon)) {
      quality = TransitQuality.medium;
      isFavorable = true;
      recommendations = [
        'Mixed influences. Proceed with balance and awareness.',
      ];
    } else {
      quality = TransitQuality.challenging;
      isFavorable = false;
      recommendations = [
        'Keep emotions in check and avoid impulsive decisions',
      ];
    }

    final sunInfo = transitChart.planets[j.Planet.sun];
    final calculatedTithi = sunInfo != null
        ? (((moonInfo.position.longitude - sunInfo.position.longitude + 360) %
                          360) /
                      12.0)
                  .floor() +
              1
        : 1;

    return MoonTransitAnalysis(
      transitSign: transitSign,
      houseFromNatalMoon: houseFromMoon,
      tithi: calculatedTithi,
      nakshatra: moonInfo.position.nakshatra,
      isFavorable: isFavorable,
      quality: quality,
      recommendations: recommendations,
    );
  }

  /// Analyze Jupiter transit (Guru Gochara)
  JupiterTransitAnalysis _analyzeJupiterTransit(
    CompleteChartData natalChart,
    j.VedicChart transitChart,
  ) {
    final jupiterInfo = transitChart.planets[j.Planet.jupiter];
    final moonInfo = natalChart.baseChart.planets[j.Planet.moon];

    if (jupiterInfo == null || moonInfo == null) {
      return JupiterTransitAnalysis(
        transitSign: 0,
        houseFromMoon: 0,
        isBenefic: false,
        effects: ['Position not available'],
        recommendations: [],
      );
    }

    final transitSign = jupiterInfo.position.zodiacSignIndex;
    final moonSign = moonInfo.position.zodiacSignIndex;
    final houseFromMoon = ((transitSign - moonSign + 12) % 12) + 1;

    final isBenefic = [2, 5, 7, 9, 11].contains(houseFromMoon);

    return JupiterTransitAnalysis(
      transitSign: transitSign,
      houseFromMoon: houseFromMoon,
      isBenefic: isBenefic,
      effects: [
        if (isBenefic)
          'Benefic Jupiter transit (Guru Gochara)'
        else
          'Neutral/Challenging Jupiter transit',
        'Impacts expansion and wisdom in house $houseFromMoon',
      ],
      recommendations: [
        if (isBenefic) 'Favorable for learning and spiritual growth',
        if (!isBenefic) 'Focus on discipline and avoid over-expansion',
      ],
    );
  }

  /// Analyze Rahu-Ketu transit
  RahuKetuTransitAnalysis _analyzeRahuKetuTransit(
    CompleteChartData natalChart,
    j.VedicChart transitChart,
  ) {
    final rahuInfo = transitChart.planets[j.Planet.meanNode];
    final ketuPos = transitChart.ketu;

    if (rahuInfo == null) {
      return RahuKetuTransitAnalysis(
        rahuSign: 0,
        ketuSign: 0,
        isRahuTransitingNatalPlanet: false,
        isKetuTransitingNatalPlanet: false,
        affectedNatalPlanets: [],
        effects: ['Nodes not available'],
        recommendations: [],
      );
    }

    final rahuSign = rahuInfo.position.zodiacSignIndex;
    final ketuSign = (ketuPos.longitude / 30).floor();

    final affected = <String>[];
    var overNatalRahu = false;
    var overNatalKetu = false;

    natalChart.baseChart.planets.forEach((p, info) {
      final sign = info.position.zodiacSignIndex;
      if (sign == rahuSign || sign == ketuSign) {
        affected.add(p.displayName);
        if (p == j.Planet.meanNode || p == j.Planet.trueNode) {
          overNatalRahu = true;
        }
        if (p == j.Planet.ketu) {
          overNatalKetu = true;
        }
      }
    });

    final natalKetuSign = (natalChart.baseChart.ketu.longitude / 30).floor();
    if (ketuSign == natalKetuSign) overNatalKetu = true;
    final natalRahuSign = (natalChart.baseChart.rahu.longitude / 30).floor();
    if (rahuSign == natalRahuSign) overNatalRahu = true;

    return RahuKetuTransitAnalysis(
      rahuSign: rahuSign,
      ketuSign: ketuSign,
      isRahuTransitingNatalPlanet: overNatalRahu,
      isKetuTransitingNatalPlanet: overNatalKetu,
      affectedNatalPlanets: affected,
      effects: [
        if (affected.isNotEmpty)
          'Nodes transiting over natal ${affected.join(", ")}',
        'Rahu in Sign ${rahuSign + 1}, Ketu in Sign ${ketuSign + 1}',
      ],
      recommendations: [
        'Pay attention to psychological shifts',
        if (overNatalRahu || overNatalKetu)
          'Expect significant karmic transformations',
      ],
    );
  }

  TransitEffect _calculateAspectEffect(
    j.Planet transitPlanet,
    j.Planet natalPlanet,
    LocalAspectType aspectType,
    CompleteChartData natalChart,
  ) {
    final isBenefic = [
      j.Planet.jupiter,
      j.Planet.venus,
      j.Planet.mercury,
    ].contains(transitPlanet);

    return TransitEffect(
      strength: TransitStrength.moderate,
      nature: [
        if (isBenefic) 'Supportive energy' else 'Challenging energy',
        'Focus on house matters',
      ],
    );
  }

  /// Get simplified daily prediction text based on Moon transit
  String getDailyPrediction(MoonTransitAnalysis moonTransit) {
    final buffer = StringBuffer();
    buffer.write('Today, the Moon is in ${moonTransit.nakshatra} nakshatra, ');
    buffer.write(
      'occupying the ${moonTransit.houseFromNatalMoon} house from your natal Moon. ',
    );

    if (moonTransit.isFavorable) {
      buffer.write(
        'This is a favorable placement, indicating a day of emotional clarity and progress. ',
      );
    } else {
      buffer.write(
        'This placement suggests a need for introspection and caution in emotional matters. ',
      );
    }

    buffer.write(moonTransit.recommendations.join(' '));
    return buffer.toString();
  }

  /// Get remedies for obstructed transits
  Future<List<String>> getRemediesForTransit(
    CompleteChartData natalChart,
    DateTime transitDate,
  ) async {
    final transitChart = await calculateTransitChart(natalChart, transitDate);
    final moonNakshatra =
        natalChart.baseChart.planets[j.Planet.moon]?.position.nakshatraIndex ??
        0;

    final vedha = analyzeVedha(
      moonNakshatra: moonNakshatra + 1,
      gocharaPositions: transitChart.gochara.positions,
    );

    final allRemedies = <String>[];
    for (final result in vedha.results) {
      if (result.isObstructed) {
        final remedies = _vedhaService.getVedhaRemedies(result);
        allRemedies.addAll(remedies);
      }
    }

    return allRemedies.toSet().toList();
  }

  /// Predict Sade Sati periods (past and future)
  /// Returns list of SadeSatiPeriod objects with start/end dates and phase
  ///
  /// The library returns `List<Map<String, dynamic>>` with keys:
  /// - 'start' (DateTime), 'end' (DateTime), 'phase' (String), 'houseFromMoon' (int)
  Future<List<SadeSatiPeriod>> predictSadeSatiPeriods(
    CompleteChartData natalChart, {
    int yearsBefore = 10,
    int yearsAfter = 10,
  }) async {
    try {
      final periods = _jyotish.predictSadeSatiPeriods(
        natalChart.baseChart,
        yearsBefore: yearsBefore,
        yearsAfter: yearsAfter,
      );
      return periods
          .map((p) {
            final start = p['start'] as DateTime?;
            final end = p['end'] as DateTime?;
            final phase = p['phase'] as String? ?? 'unknown';

            if (start == null || end == null) return null;

            final now = DateTime.now();
            final isActive = !now.isBefore(start) && !now.isAfter(end);

            return SadeSatiPeriod(
              startDate: start,
              endDate: end,
              phase: phase,
              isActive: isActive,
            );
          })
          .whereType<SadeSatiPeriod>()
          .toList();
    } catch (_) {
      return [];
    }
  }

  /// Generate a formatted Sade Sati timeline showing past and current/future periods
  ///
  /// Returns a human-readable string with each period on its own line,
  /// sorted chronologically, with the active period highlighted.
  Future<String> getSadeSatiTimeline(
    CompleteChartData natalChart, {
    int yearsBefore = 10,
    int yearsAfter = 10,
  }) async {
    final periods = await predictSadeSatiPeriods(
      natalChart,
      yearsBefore: yearsBefore,
      yearsAfter: yearsAfter,
    );

    if (periods.isEmpty) {
      return 'No Sade Sati periods found for the specified range.';
    }

    final buffer = StringBuffer();
    buffer.writeln('═' * 50);
    buffer.writeln('           SADE SATI TIMELINE');
    buffer.writeln('═' * 50);
    buffer.writeln();

    final now = DateTime.now();

    for (final period in periods) {
      final isPast = now.isAfter(period.endDate);
      final isActive = period.isActive;

      final marker = isActive
          ? '● ACTIVE'
          : isPast
          ? '  past  '
          : '  future';

      final phaseLabel = period.phase.toUpperCase();
      final startStr = AppFormatters.formatDate(period.startDate);
      final endStr = AppFormatters.formatDate(period.endDate);

      buffer.writeln('$marker  $phaseLabel phase');
      buffer.writeln('         $startStr — $endStr');
      buffer.writeln('         Duration: ${period.duration}');

      if (isActive) {
        buffer.writeln('         ★ Currently in effect');
      }

      buffer.writeln();
    }

    buffer.writeln('─' * 50);
    buffer.writeln(
      'Sade Sati lasts approximately 7.5 years as Saturn transits',
    );
    buffer.writeln('the 12th, 1st, and 2nd houses from the natal Moon.');
    buffer.writeln('─' * 50);

    return buffer.toString();
  }
}

/// Sade Sati period model
class SadeSatiPeriod {
  SadeSatiPeriod({
    required this.startDate,
    required this.endDate,
    required this.phase,
    required this.isActive,
  });
  final DateTime startDate;
  final DateTime endDate;
  final String phase; // "rising", "peak", "setting"
  final bool isActive;

  String get duration {
    final days = endDate.difference(startDate).inDays;
    final years = (days / 365.25).toStringAsFixed(1);
    return '$years years ($days days)';
  }
}

/// Transit Chart data class
class TransitChart {
  TransitChart({
    required this.transitDate,
    required this.natalChart,
    required this.transitPositions,
    required this.aspects,
    required this.gochara,
    required this.moonTransit,
    required this.saturnTransit,
    required this.jupiterTransit,
    required this.rahuKetuTransit,
    this.vedha,
  });
  final DateTime transitDate;
  final CompleteChartData natalChart;
  final j.VedicChart transitPositions;
  final List<TransitAspect> aspects;
  final GocharaPositions gochara;
  final MoonTransitAnalysis moonTransit;
  final SaturnTransitAnalysis saturnTransit;
  final JupiterTransitAnalysis jupiterTransit;
  final RahuKetuTransitAnalysis rahuKetuTransit;
  final VedhaAnalysis? vedha;

  String getSummary() {
    final buffer = StringBuffer();
    buffer.writeln(
      'Transit Analysis for ${AppFormatters.formatDate(transitDate)}',
    );
    buffer.writeln('=' * 40);
    buffer.writeln();
    buffer.writeln(
      'Moon: ${moonTransit.nakshatra}, House ${moonTransit.houseFromNatalMoon} from natal Moon',
    );
    buffer.writeln(
      'Saturn: House ${saturnTransit.houseFromMoon} from natal Moon',
    );
    if (saturnTransit.isSadeSati) {
      buffer.writeln(
        'Sade Sati: ${saturnTransit.sadeSatiPhase.name} phase active',
      );
    }
    if (saturnTransit.isDhaiya) {
      buffer.writeln('Dhaiya: ${saturnTransit.dhaiyaType.name} active');
    }
    buffer.writeln(
      'Jupiter: House ${jupiterTransit.houseFromMoon} from natal Moon',
    );
    buffer.writeln();
    buffer.writeln('Major Aspects: ${aspects.length}');

    return buffer.toString();
  }
}

/// Transit Aspect model
class TransitAspect {
  TransitAspect({
    required this.transitPlanet,
    required this.natalPlanet,
    required this.aspectType,
    required this.orb,
    required this.isApplying,
    required this.effect,
  });
  final j.Planet transitPlanet;
  final j.Planet natalPlanet;
  final LocalAspectType aspectType;
  final double orb;
  final bool isApplying;
  final TransitEffect effect;

  String get description {
    return '${transitPlanet.displayName} ${aspectType.name} ${natalPlanet.displayName} (${orb.toStringAsFixed(1)}° orb)';
  }
}

enum LocalAspectType { conjunction, sextile, square, trine, opposition }

class TransitEffect {
  TransitEffect({required this.strength, required this.nature});
  final TransitStrength strength;
  final List<String> nature;
}

enum TransitStrength { strong, moderate, supportive, neutral, challenging }

enum TransitQuality { favorable, medium, challenging }

class GocharaPositions {
  GocharaPositions({required this.positions, required this.moonSign});
  final Map<j.Planet, int> positions;
  final int moonSign;

  /// Check if a planet transit is favorable from natal Moon
  bool isFavorable(j.Planet planet) {
    final house = positions[planet] ?? 0;
    if (house == 0) return false;

    switch (planet) {
      case j.Planet.sun:
        return [3, 6, 10, 11].contains(house);
      case j.Planet.moon:
        return [1, 3, 6, 7, 10, 11].contains(house);
      case j.Planet.mars:
        return [3, 6, 11].contains(house);
      case j.Planet.mercury:
        return [2, 4, 6, 8, 10, 11].contains(house);
      case j.Planet.jupiter:
        return [2, 5, 7, 9, 11].contains(house);
      case j.Planet.venus:
        return [1, 2, 3, 4, 5, 8, 9, 11, 12].contains(house);
      case j.Planet.saturn:
        return [3, 6, 11].contains(house);
      default:
        return house == 11;
    }
  }
}

class MoonTransitAnalysis {
  MoonTransitAnalysis({
    required this.transitSign,
    required this.houseFromNatalMoon,
    required this.tithi,
    required this.nakshatra,
    required this.isFavorable,
    required this.quality,
    required this.recommendations,
  });
  final int transitSign;
  final int houseFromNatalMoon;
  final int tithi;
  final String nakshatra;
  final bool isFavorable;
  final TransitQuality quality;
  final List<String> recommendations;
}

class SaturnTransitAnalysis {
  SaturnTransitAnalysis({
    required this.transitSign,
    required this.houseFromMoon,
    required this.sadeSatiPhase,
    required this.isDhaiya,
    required this.dhaiyaType,
    required this.kantakaShani,
    required this.isRetrograde,
    required this.effects,
    required this.recommendations,
  });
  final int transitSign;
  final int houseFromMoon;
  final LocalSadeSatiPhase sadeSatiPhase;
  final bool isDhaiya;
  final LocalDhaiyaType dhaiyaType;
  final bool kantakaShani;
  final bool isRetrograde;
  final List<String> effects;
  final List<String> recommendations;

  bool get isSadeSati => sadeSatiPhase != LocalSadeSatiPhase.none;
}

enum LocalSadeSatiPhase { none, rising, peak, setting }

enum LocalDhaiyaType { none, fourth, eighth }

class JupiterTransitAnalysis {
  JupiterTransitAnalysis({
    required this.transitSign,
    required this.houseFromMoon,
    required this.isBenefic,
    required this.effects,
    required this.recommendations,
  });
  final int transitSign;
  final int houseFromMoon;
  final bool isBenefic;
  final List<String> effects;
  final List<String> recommendations;
}

class RahuKetuTransitAnalysis {
  RahuKetuTransitAnalysis({
    required this.rahuSign,
    required this.ketuSign,
    required this.isRahuTransitingNatalPlanet,
    required this.isKetuTransitingNatalPlanet,
    required this.affectedNatalPlanets,
    required this.effects,
    required this.recommendations,
  });
  final int rahuSign;
  final int ketuSign;
  final bool isRahuTransitingNatalPlanet;
  final bool isKetuTransitingNatalPlanet;
  final List<String> affectedNatalPlanets;
  final List<String> effects;
  final List<String> recommendations;
}

/// Analysis result for Gochara Vedha calculations
class VedhaAnalysis {
  VedhaAnalysis({
    required this.results,
    required this.affectedTransits,
    required this.summary,
  });
  final List<j.VedhaResult> results;
  final List<j.Planet> affectedTransits;
  final String summary;

  /// Get vedha result for a specific planet
  j.VedhaResult? getResult(j.Planet planet) {
    for (final result in results) {
      if (result.planet == planet) {
        return result;
      }
    }
    return null;
  }

  /// Count of unobstructed favorable transits
  int get unobstructedCount =>
      results.where((r) => r.isFavorablePosition && !r.isObstructed).length;
}

/// Local favorable period model for date range tracking
class LocalFavorablePeriod {
  LocalFavorablePeriod({
    required this.planet,
    required this.startDate,
    required this.endDate,
    required this.reason,
  });
  final j.Planet planet;
  final DateTime startDate;
  final DateTime endDate;
  final String reason;

  /// Duration of the favorable period
  Duration get duration => endDate.difference(startDate);

  /// Number of days in the favorable period
  int get days => duration.inDays + 1;

  @override
  String toString() {
    return '${planet.displayName}: ${AppFormatters.formatDate(startDate)} - ${AppFormatters.formatDate(endDate)} ($days days)';
  }
}
