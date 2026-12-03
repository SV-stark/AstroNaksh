import 'dart:convert';

import 'package:jyotish/core.dart';
import 'package:jyotish/systems.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/astro_utils.dart';
import '../core/chart_customization.dart';
import '../core/ephemeris_manager.dart';
import '../core/error_handler.dart';
import '../data/models.dart';
import 'dasha_system.dart';
import 'divisional_charts.dart';

class KPChartService {
  Future<CompleteChartData?> generateCompleteChart(
    BirthData birthData, {
    VargaConfiguration? vargaConfig,
    bool? includeUpagrahas,
    FailureCallback? onFailure,
  }) async {
    return AppErrorHandler().safeAsync<CompleteChartData?>(
      onFailure: onFailure,
      () async {
        await EphemerisManager.ensureEphemerisData();

        final location = AstroUtils.toGeoLocation(
          birthData.location,
          timezone: birthData.timezone,
        );

        final resolvedIncludeUpagrahas =
            includeUpagrahas ?? await _loadIncludeUpagrahas();

        // KP system requires CalculationFlags.kp() + Placidus house system
        final chart = await EphemerisManager.jyotish.calculateVedicChart(
          dateTime: birthData.dateTime,
          location: location,
          houseSystem: 'P',
          includeUpagrahas: resolvedIncludeUpagrahas,
          flags: CalculationFlags.kp(),
        );

        // Use library's native KP calculation
        final nativeKPData = await EphemerisManager.jyotish.calculateKPData(
          chart,
        );

        // Calculate correct Day Lord (Sunrise based)
        // We need to fetch sunrise for the location
        DateTime? sunrise;
        try {
          final (sr, _) = await EphemerisManager.jyotish.getSunriseSunset(
            date: birthData.dateTime,
            location: location,
            hinduRising: true,
          );
          sunrise = sr;
        } on PolarRegionException {
          sunrise = null;
        } on CalculationException {
          sunrise = null;
        } catch (_) {
          sunrise = null;
        }

        Planet? dayLord;
        if (sunrise != null) {
          // If birth time is before sunrise, it belongs to previous day
          // Note: birthData.dateTime and sunrise should be in same timezone context
          // Assuming straightforward comparison
          var effectiveDate = birthData.dateTime;
          if (birthData.dateTime.isBefore(sunrise)) {
            effectiveDate = birthData.dateTime.subtract(
              const Duration(days: 1),
            );
          }
          dayLord = KPChartService._getDayLord(effectiveDate.weekday);
        }

        // Calculate all systems
        final kpData = mapNativeKPData(
          nativeKPData,
          chart,
          dayLord: dayLord,
        ); // Use static
        final dashaData = await _calculateDashaSystems(chart);
        final divisionalCharts = DivisionalCharts.calculateAllCharts(
          chart,
          config: vargaConfig,
        );
        final significatorTable = generateSignificatorTable(
          nativeKPData,
          chart,
        );

        final grahaYuddha = EphemerisManager.jyotish.checkGrahaYuddha(chart);
        SpecialLagnas? specialLagnas;
        if (sunrise != null) {
          specialLagnas = EphemerisManager.jyotish.calculateSpecialLagnas(
            chart,
            sunrise,
          );
        }

        return CompleteChartData(
          baseChart: chart,
          kpData: kpData,
          dashaData: dashaData,
          divisionalCharts: divisionalCharts,
          significatorTable: significatorTable,
          birthData: birthData,
          grahaYuddha: grahaYuddha,
          specialLagnas: specialLagnas,
        );
      },
      defaultValue: null,
      context: 'KPChartService.generateCompleteChart',
      userMessage:
          'Failed to generate complete chart. The birth details might contain invalid coordinates or FFI calculations failed.',
    );
  }

  Future<ChartData?> generateKPChart(BirthData birthData) async {
    final completeData = await generateCompleteChart(birthData);
    if (completeData == null) return null;
    return ChartData(
      baseChart: completeData.baseChart,
      kpData: completeData.kpData,
    );
  }

  static KPData mapNativeKPData(
    KPCalculations nativeKPData,
    VedicChart chart, {
    Planet? dayLord,
  }) {
    // Map planetary data to our KPSubLord model
    final subLords = <KPSubLord>[];

    chart.planets.forEach((planet, info) {
      final planetKP = nativeKPData.planetDivisions[planet];
      if (planetKP != null) {
        subLords.add(
          KPSubLord(
            starLord: planetKP.starLord.displayName,
            subLord: planetKP.subLord.displayName,
            subSubLord: planetKP.subSubLord?.displayName ?? '--',
            nakshatraIndex: info.position.nakshatraIndex,
            nakshatraName: info.nakshatra,
            planetName: planet.displayName,
          ),
        );
      }
    });

    // significators and ruling planets from native data
    // Map significations to string list
    final significators = <String>[];
    nativeKPData.planetSignificators.forEach((planet, sigs) {
      // Add 'Planet: Houses' string as a summary
      final houses = sigs.allSignificators.join(', ');
      if (houses.isNotEmpty) {
        significators.add('${planet.displayName}: $houses');
      }
    });

    // Manually Calculate Ruling Planets (Day Lord, Moon Sign/Star Lord, Lagna Sign/Star Lord)
    final rulingPlanets = <String>[];

    // 1. Day Lord
    // Use provided Day Lord or calculate based on weekday
    final finalDayLord = dayLord ?? _getDayLord(chart.dateTime.weekday);
    rulingPlanets.add('${finalDayLord.displayName} (Day Lord)');

    // 2. Moon Sign Lord
    final moonInfo = chart.getPlanet(Planet.moon);
    if (moonInfo != null) {
      rulingPlanets.add(
        '${moonInfo.dignity == PlanetaryDignity.ownSign ? "Moon" : _getSignLord(moonInfo.zodiacSign)} (Moon Sign Lord)',
      );

      // 3. Moon Star Lord
      final moonKP = nativeKPData.planetDivisions[Planet.moon];
      if (moonKP != null) {
        rulingPlanets.add('${moonKP.starLord.displayName} (Moon Star Lord)');
      }
    }

    // 4. Lagna Sign Lord
    final ascSign = chart.ascendantSign;
    rulingPlanets.add('${_getSignLord(ascSign)} (Lagna Sign Lord)');

    // 5. Lagna Star Lord
    // We need to find the star lord for the Ascendant degree.
    // Since KPCalculations doesn't expose Lagna as a planet div, we might check houseDivisions[1]
    // or calculate it. Assuming houseDivisions[1] corresponds to Lagna (1st House Cusp).
    final lagnaKP = nativeKPData.houseDivisions[1];
    if (lagnaKP != null) {
      rulingPlanets.add('${lagnaKP.starLord.displayName} (Lagna Star Lord)');
    }

    final cuspSubLords = <String>[];
    for (var i = 1; i <= 12; i++) {
      final houseDiv = nativeKPData.houseDivisions[i];
      if (houseDiv != null) {
        cuspSubLords.add(houseDiv.subLord.displayName);
      } else {
        cuspSubLords.add('--');
      }
    }

    return KPData(
      subLords: subLords,
      significators: significators,
      rulingPlanets: rulingPlanets,
      cuspSubLords: cuspSubLords,
    );
  }

  static Map<String, Map<String, dynamic>> generateSignificatorTable(
    KPCalculations nativeKPData,
    VedicChart chart,
  ) {
    final table = <String, Map<String, dynamic>>{};

    chart.planets.forEach((planet, info) {
      final planetName = planet.toString().split('.').last;

      // Use planetDivisions instead of planetaryData
      final planetKP = nativeKPData.planetDivisions[planet];
      // Use planetSignificators for significations
      final planetSig = nativeKPData.planetSignificators[planet];

      if (planetKP != null) {
        table[planetName] = {
          'position': info.longitude,
          'house': chart.houses.getHouseForLongitude(info.longitude),
          'starLord': planetKP.starLord.displayName,
          'subLord': planetKP.subLord.displayName,
          'subSubLord': planetKP.subSubLord?.displayName ?? '--',
          'nakshatra': info.nakshatra,
          'significations':
              planetSig?.allSignificators.toList() ??
              [], // Use allSignificators
        };
      }
    });

    return table;
  }

  // Helper to get Sign Lord name
  static String _getSignLord(String signName) {
    // Basic mapping, or use a helper class if available
    switch (signName) {
      case 'Aries':
        return 'Mars';
      case 'Taurus':
        return 'Venus';
      case 'Gemini':
        return 'Mercury';
      case 'Cancer':
        return 'Moon';
      case 'Leo':
        return 'Sun';
      case 'Virgo':
        return 'Mercury';
      case 'Libra':
        return 'Venus';
      case 'Scorpio':
        return 'Mars';
      case 'Sagittarius':
        return 'Jupiter';
      case 'Capricorn':
        return 'Saturn';
      case 'Aquarius':
        return 'Saturn';
      case 'Pisces':
        return 'Jupiter';
      default:
        return '';
    }
  }

  // Helper to get Day Lord
  static Planet _getDayLord(int weekday) {
    // DateTime.weekday: 1 = Mon, 7 = Sun
    // Vedic: Sun (0/7)=Sun, 1=Mon...
    // Let's map standard DateTime to Planets
    switch (weekday) {
      case 1:
        return Planet.moon; // Mon
      case 2:
        return Planet.mars; // Tue
      case 3:
        return Planet.mercury; // Wed
      case 4:
        return Planet.jupiter; // Thu
      case 5:
        return Planet.venus; // Fri
      case 6:
        return Planet.saturn; // Sat
      case 7:
        return Planet.sun; // Sun
      default:
        return Planet.sun;
    }
  }

  Future<DashaData> _calculateDashaSystems(VedicChart chart) async {
    // Dasha System (Async mappings)
    final vimshottari = await DashaSystem.calculateVimshottariDasha(chart);
    final yogini = await DashaSystem.calculateYoginiDasha(chart);
    final chara = await DashaSystem.calculateCharaDasha(chart);
    final narayana = await DashaSystem.calculateNarayanaDasha(chart);
    final ashtottari = await DashaSystem.calculateAshtottariDasha(chart);
    final kalachakra = await DashaSystem.calculateKalachakraDasha(chart);

    return DashaData(
      vimshottari: vimshottari,
      yogini: yogini,
      chara: chara,
      narayana: narayana,
      ashtottari: ashtottari,
      kalachakra: kalachakra,
    );
  }

  /// Get current dasha for a specific date
  Map<String, dynamic> getCurrentDasha(
    CompleteChartData chartData,
    DateTime date,
  ) {
    return DashaSystem.getCurrentDasha(chartData.dashaData.vimshottari, date);
  }

  /// Get divisional chart by code (e.g., 'D-9')
  DivisionalChartData? getDivisionalChart(
    CompleteChartData chartData,
    String code,
  ) {
    return chartData.divisionalCharts[code];
  }

  Future<bool> _loadIncludeUpagrahas() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString('chart_settings');
      if (raw == null || raw.isEmpty) return false;
      final map = jsonDecode(raw) as Map<String, dynamic>;
      return ChartCustomization.fromJson(map).includeUpagrahas;
    } catch (_) {
      return false;
    }
  }
}
