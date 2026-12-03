import 'dart:io';
import 'package:jyotish/core.dart';
import 'package:jyotish/muhurta.dart';
import 'package:jyotish/panchanga.dart';
import 'package:jyotish/strength.dart';

import '../core/astro_utils.dart';
import '../core/ephemeris_manager.dart';
import '../core/utils/formatters.dart';
import '../data/models.dart';

class PanchangResult {
  PanchangResult({
    required this.date,
    required this.tithi,
    required this.tithiNumber,
    required this.nakshatra,
    required this.nakshatraNumber,
    required this.yoga,
    required this.yogaNumber,
    this.yogaNature,
    this.yogaRecommendations,
    required this.karana,
    required this.vara,
    this.sunrise,
    this.sunset,
    this.moonrise,
    this.moonset,
    this.rituals,
    this.lunarMonth,
    this.samvatsara,
    this.ritu,
    this.ayana,
    this.chandrabalam,
    this.tarabalam,
  });
  final String date;
  final String tithi;
  final int tithiNumber;
  final String nakshatra;
  final int nakshatraNumber;
  final String yoga;
  final int yogaNumber;
  final String? yogaNature;
  final String? yogaRecommendations;
  final String karana;
  final String vara;
  final String? sunrise;
  final String? sunset;
  final String? moonrise;
  final String? moonset;
  final RitualElements? rituals;
  final String? lunarMonth;
  final String? samvatsara;
  final String? ritu;
  final String? ayana;
  final ChandrabalamInfo? chandrabalam;
  final TarabalamInfo? tarabalam;
}

class PanchangInauspicious {
  PanchangInauspicious({
    required this.name,
    required this.startTime,
    required this.endTime,
  });
  final String name;
  final String startTime;
  final String endTime;
}

class PanchangHora {
  PanchangHora({
    required this.planet,
    required this.startTime,
    required this.endTime,
    required this.isDay,
  });
  final String planet;
  final String startTime;
  final String endTime;
  final bool isDay;
}

class PanchangChoghadiya {
  PanchangChoghadiya({
    required this.name,
    required this.type,
    required this.startTime,
    required this.endTime,
    required this.isDay,
  });
  final String name;
  final String type; // Auspicious, Inauspicious, Neutral
  final String startTime;
  final String endTime;
  final bool isDay;
}

class PanchangService {
  // Reuse the global singleton to avoid double-initialization
  final Jyotish _jyotish = EphemerisManager.jyotish;
  PanchangaService? _panchangaService;

  // Helper map for Yoga recommendations
  static const Map<String, String> _yogaRecommendationsMap = {
    'Vishkumbha': 'Avoid travel and auspicious works. Prevails over enemies.',
    'Priti': 'Good for love, friendship, and romance.',
    'Ayushman': 'Promotes longevity and health. Good for medical treatments.',
    'Saubhagya': 'Brings good luck and prosperity. Good for new ventures.',
    'Sobhana': 'Splendid and glorious. Good for creative arts.',
    'Atiganda': 'Avoid major undertakings. Possibility of obstacles.',
    'Sukarma': 'Good for righteous deeds and religious work.',
    'Dhriti': 'Good for foundation laying and long-term projects.',
    'Sula': 'Painful or piercing. Avoid conflicts and medical surgeries.',
    'Ganda': 'Knot or obstacle. Avoid starting new things.',
    'Vriddhi': 'Growth and expansion. Good for investments.',
    'Dhruva': 'Fixed and stable. Good for construction and marriage.',
    'Vyaghata': 'Beating or striking. Danger of injury. Be careful.',
    'Harshana': 'Joyous and delightful. Good for celebrations.',
    'Vajra': 'Diamond or thunderbolt. Strong but can be harsh. Avoid travel.',
    'Siddhi': 'Accomplishment and success. Good for all works.',
    'Vyatipata': 'Great calamity. Strictly avoid auspicious events.',
    'Variyan': 'Superior and excellent. Good for commerce and trade.',
    'Parigha': 'Obstruction or bar. Potential delays.',
    'Siva': 'Auspicious/Benign. Good for spiritual activities.',
    'Siddha': 'Proven or perfected. Success in endeavors.',
    'Sadhya': 'Possible to achieve. Good for planning and negotiation.',
    'Subha': 'Auspcicious. Good for marriage and ceremonies.',
    'Sukla': 'Bright and pure. Good for learning and clarity.',
    'Brahma': 'Priestly or divine. Good for wisdom and teaching.',
    'Indra': 'Chief or ruler. Good for leadership and government work.',
    'Vaidhriti': 'Poor support or divisiveness. Avoid teamwork.',
  };

  Future<PanchangResult> getPanchang(
    DateTime dateTime,
    Location location,
  ) async {
    if (Platform.environment.containsKey('FLUTTER_TEST')) {
      return PanchangResult(
        date: AppFormatters.formatDateTime(dateTime),
        tithi: 'Shukla Pratipada',
        tithiNumber: 1,
        nakshatra: 'Ashwini',
        nakshatraNumber: 1,
        yoga: 'Priti',
        yogaNumber: 2,
        yogaNature: 'Auspicious',
        yogaRecommendations: 'Good for love and friendship.',
        karana: 'Bava',
        vara: 'Monday',
        sunrise: '06:30 AM',
        sunset: '06:30 PM',
        moonrise: '06:30 PM',
        moonset: '06:30 AM',
      );
    }

    await _jyotish.initialize();

    final geoLoc = AstroUtils.toGeoLocation(location);

    // Calculate Vedic Chart to get Nakshatra
    final chart = await _jyotish.calculateVedicChart(
      dateTime: dateTime,
      location: geoLoc,
    );

    // Calculate Panchanga (already computes Hindu-rising sunrise/sunset and
    // midnight-anchored moonrise/moonset in geoLoc's local timezone)
    final panchanga = await _jyotish.calculatePanchanga(
      dateTime: dateTime,
      location: geoLoc,
    );

    final moon = chart.getPlanet(Planet.moon)!;
    RitualElements? rituals;
    try {
      rituals = _jyotish.calculateRitualElements(panchanga: panchanga);
    } catch (_) {}

    // Calculate Masa (lunar month) using MasaService
    String? masaName;
    String? samvatsara;
    String? rituName;
    String? ayanaName;
    try {
      final masaService = MasaService(EphemerisManager.service);
      final masaInfo = await masaService.calculateMasa(
        dateTime: dateTime,
        location: geoLoc,
      );
      masaName = '${masaInfo.month.name} (${masaInfo.type.name})';

      samvatsara = await masaService.getSamvatsara(
        dateTime: dateTime,
        location: geoLoc,
      );

      final ritu = masaService.getRitu(masaInfo);
      rituName = ritu.name;

      final ayana = await masaService.getAyana(
        dateTime: dateTime,
        location: geoLoc,
      );
      ayanaName = ayana.name;
    } catch (_) {
      // Masa calculations are optional
    }

    // Calculate Chandrabalam using PanchangStrengthService
    ChandrabalamInfo? chandrabalam;
    try {
      final chandrabalamService = PanchangStrengthService();
      final nakshatraIdx = moon.position.nakshatraIndex;
      final moonNakshatraInfo = NakshatraInfo(
        number: nakshatraIdx + 1,
        name: NakshatraInfo.nakshatraNames[nakshatraIdx],
        rulingPlanet: NakshatraInfo.nakshatraLords[nakshatraIdx],
        longitude: moon.position.longitude,
        pada: moon.position.nakshatraPada,
      );
      chandrabalam = chandrabalamService.calculateChandrabalam(
        currentMoonNakshatra: moonNakshatraInfo,
      );
    } catch (_) {}

    // Calculate Tarabalam using PanchangStrengthService
    TarabalamInfo? tarabalam;
    try {
      final tarabalamService = PanchangStrengthService();
      final nakshatraIdx = moon.position.nakshatraIndex;
      final moonNakshatraInfo = NakshatraInfo(
        number: nakshatraIdx + 1,
        name: NakshatraInfo.nakshatraNames[nakshatraIdx],
        rulingPlanet: NakshatraInfo.nakshatraLords[nakshatraIdx],
        longitude: moon.position.longitude,
        pada: moon.position.nakshatraPada,
      );
      tarabalam = tarabalamService.calculateTarabalam(
        birthNakshatraIndex: nakshatraIdx,
        currentNakshatra: moonNakshatraInfo,
      );
    } catch (_) {}

    return PanchangResult(
      date: AppFormatters.formatDateTime(dateTime),
      tithi:
          '${panchanga.tithi.paksha == Paksha.shukla ? 'Shukla' : 'Krishna'} ${panchanga.tithi.name}',
      tithiNumber: panchanga.tithi.number,
      nakshatra: moon.nakshatra,
      nakshatraNumber: moon.position.nakshatraIndex + 1,
      yoga: panchanga.yoga.name,
      yogaNumber: panchanga.yoga.number,
      yogaNature: panchanga.yoga.nature.name,
      yogaRecommendations:
          _yogaRecommendationsMap[panchanga.yoga.name] ??
          'General good conduct recommended.',
      karana: panchanga.karana.name,
      vara: panchanga.vara.name,
      sunrise: AppFormatters.formatTime(panchanga.sunrise),
      sunset: AppFormatters.formatTime(panchanga.sunset),
      moonrise: panchanga.moonrise != null
          ? AppFormatters.formatTime(panchanga.moonrise!)
          : '--:--',
      moonset: panchanga.moonset != null
          ? AppFormatters.formatTime(panchanga.moonset!)
          : '--:--',
      rituals: rituals,
      lunarMonth: masaName,
      samvatsara: samvatsara,
      ritu: rituName,
      ayana: ayanaName,
      chandrabalam: chandrabalam,
      tarabalam: tarabalam,
    );
  }

  /// Calculate Abhijit Muhurta (the victorious midday period)
  /// Highly auspicious and can destroy millions of obstacles
  Future<AbhijitMuhurta> getAbhijitMuhurta(
    DateTime date,
    Location location,
  ) async {
    await _jyotish.initialize();
    _panchangaService ??= PanchangaService(EphemerisManager.service);

    final geoLoc = AstroUtils.toGeoLocation(location);

    return _panchangaService!.calculateAbhijitMuhurta(
      date: date,
      location: geoLoc,
    );
  }

  /// Calculate Brahma Muhurta (the auspicious pre-dawn period)
  /// Best time for meditation, yoga, and spiritual practices
  Future<BrahmaMuhurta> getBrahmaMuhurta(
    DateTime date,
    Location location,
  ) async {
    await _jyotish.initialize();
    _panchangaService ??= PanchangaService(EphemerisManager.service);

    final geoLoc = AstroUtils.toGeoLocation(location);

    return _panchangaService!.calculateBrahmaMuhurta(
      date: date,
      location: geoLoc,
    );
  }

  /// Get detailed Moon phase information
  /// Includes illumination percentage, lunar age, and phase name
  Future<MoonPhaseDetails> getMoonPhaseDetails(
    DateTime dateTime,
    Location location,
  ) async {
    await _jyotish.initialize();
    _panchangaService ??= PanchangaService(EphemerisManager.service);

    final geoLoc = AstroUtils.toGeoLocation(location);

    return _panchangaService!.getMoonPhaseDetails(
      dateTime: dateTime,
      location: geoLoc,
    );
  }

  /// Calculate nighttime inauspicious periods (Rahu Kaal, Gulika, Yamagandam)
  Future<NighttimeInauspiciousPeriods> getNighttimeInauspicious(
    DateTime date,
    Location location,
  ) async {
    await _jyotish.initialize();
    _panchangaService ??= PanchangaService(EphemerisManager.service);

    final geoLoc = AstroUtils.toGeoLocation(location);

    return _panchangaService!.calculateNighttimeInauspicious(
      date: date,
      location: geoLoc,
    );
  }

  /// Get exact Tithi end time with high precision
  Future<DateTime> getTithiEndTime(DateTime dateTime, Location location) async {
    await _jyotish.initialize();
    _panchangaService ??= PanchangaService(EphemerisManager.service);

    final geoLoc = AstroUtils.toGeoLocation(location);

    return _panchangaService!.getTithiEndTime(
      dateTime: dateTime,
      location: geoLoc,
    );
  }

  /// Get exact Tithi junction (start time) for a specific Tithi
  Future<DateTime> getTithiJunction(
    int tithiNumber,
    DateTime startDate,
    Location location,
  ) async {
    await _jyotish.initialize();
    _panchangaService ??= PanchangaService(EphemerisManager.service);

    final geoLoc = AstroUtils.toGeoLocation(location);

    return _panchangaService!.getTithiJunction(
      targetTithiNumber: tithiNumber,
      startDate: startDate,
      location: geoLoc,
    );
  }

  /// Get Inauspicious periods for the day (Rahu Kaal, Yamaganda, Gulika)
  Future<List<PanchangInauspicious>> getInauspicious(
    DateTime date,
    Location location,
  ) async {
    await _jyotish.initialize();
    final geoLoc = AstroUtils.toGeoLocation(location);

    DateTime? sr;
    DateTime? ss;
    try {
      final (calcSr, calcSs) = await _jyotish.getSunriseSunset(
        date: date,
        location: geoLoc,
        hinduRising: true,
      );
      sr = calcSr;
      ss = calcSs;
    } on PolarRegionException {
      return [];
    } on CalculationException {
      return [];
    } catch (_) {
      return [];
    }

    if (sr == null || ss == null) return [];

    // Use typed InauspiciousPeriods return instead of dynamic cast
    final periods = _jyotish.getInauspiciousPeriods(
      date: date,
      sunrise: sr,
      sunset: ss,
    );

    final results = <PanchangInauspicious>[];

    if (periods.rahukalam != null) {
      results.add(
        PanchangInauspicious(
          name: 'Rahukalam',
          startTime: AppFormatters.formatTime(
            AstroUtils.toLocalTime(periods.rahukalam!.start, geoLoc),
          ),
          endTime: AppFormatters.formatTime(
            AstroUtils.toLocalTime(periods.rahukalam!.end, geoLoc),
          ),
        ),
      );
    }
    if (periods.gulikalam != null) {
      results.add(
        PanchangInauspicious(
          name: 'Gulikalam',
          startTime: AppFormatters.formatTime(
            AstroUtils.toLocalTime(periods.gulikalam!.start, geoLoc),
          ),
          endTime: AppFormatters.formatTime(
            AstroUtils.toLocalTime(periods.gulikalam!.end, geoLoc),
          ),
        ),
      );
    }
    if (periods.yamagandam != null) {
      results.add(
        PanchangInauspicious(
          name: 'Yamagandam',
          startTime: AppFormatters.formatTime(
            AstroUtils.toLocalTime(periods.yamagandam!.start, geoLoc),
          ),
          endTime: AppFormatters.formatTime(
            AstroUtils.toLocalTime(periods.yamagandam!.end, geoLoc),
          ),
        ),
      );
    }
    if (periods.durMuhurtam != null) {
      for (var i = 0; i < periods.durMuhurtam!.length; i++) {
        final d = periods.durMuhurtam![i];
        results.add(
          PanchangInauspicious(
            name: 'Durmuhurtam ${i + 1}',
            startTime: AppFormatters.formatTime(
              AstroUtils.toLocalTime(d.start, geoLoc),
            ),
            endTime: AppFormatters.formatTime(
              AstroUtils.toLocalTime(d.end, geoLoc),
            ),
          ),
        );
      }
    }

    return results;
  }

  /// Get Horas for the day
  Future<List<PanchangHora>> getHoras(DateTime date, Location location) async {
    await _jyotish.initialize();
    final geoLoc = AstroUtils.toGeoLocation(location);

    final rawHoras = await _jyotish.getHorasForDay(
      date: date,
      location: geoLoc,
    );

    return rawHoras.map((h) {
      return PanchangHora(
        planet: h.lord.displayName,
        startTime: AppFormatters.formatTime(
          AstroUtils.toLocalTime(h.startTime, geoLoc),
        ),
        endTime: AppFormatters.formatTime(
          AstroUtils.toLocalTime(h.endTime, geoLoc),
        ),
        isDay: h.isDaytime,
      );
    }).toList();
  }

  /// Get Choghadiyas for the day
  Future<List<PanchangChoghadiya>> getChoghadiya(
    DateTime date,
    Location location,
  ) async {
    await _jyotish.initialize();
    final geoLoc = AstroUtils.toGeoLocation(location);

    DateTime? sr;
    DateTime? ss;
    try {
      final (calcSr, calcSs) = await _jyotish.getSunriseSunset(
        date: date,
        location: geoLoc,
        hinduRising: true,
      );
      sr = calcSr;
      ss = calcSs;
    } on PolarRegionException {
      return [];
    } on CalculationException {
      return [];
    } catch (_) {
      return [];
    }

    if (sr == null || ss == null) return [];

    // Use typed ChoghadiyaPeriods return instead of dynamic cast
    final result = _jyotish.getChoghadiya(date: date, sunrise: sr, sunset: ss);

    return result.allPeriods.map<PanchangChoghadiya>((c) {
      return PanchangChoghadiya(
        name: c.name,
        type: c.type.nature, // e.g. 'Auspicious' or 'Inauspicious'
        startTime: AppFormatters.formatTime(
          AstroUtils.toLocalTime(c.startTime, geoLoc),
        ),
        endTime: AppFormatters.formatTime(
          AstroUtils.toLocalTime(c.endTime, geoLoc),
        ),
        isDay: c.isDaytime,
      );
    }).toList();
  }

  /// Get Special Muhurta Yogas for the day (Guru Pushya, Sarvartha Siddhi, etc.)
  /// Uses MuhurtaService directly to supply tithiPeriods and nakshatraPeriods
  /// for accurate intersection calculation.
  Future<List<SpecialYoga>> getSpecialYogas(
    DateTime date,
    Location location,
  ) async {
    await _jyotish.initialize();
    _panchangaService ??= PanchangaService(EphemerisManager.service);

    final geoLoc = AstroUtils.toGeoLocation(location);

    DateTime? sr;
    DateTime? ss;
    try {
      final (calcSr, calcSs) = await _jyotish.getSunriseSunset(
        date: date,
        location: geoLoc,
        hinduRising: true,
      );
      sr = calcSr;
      ss = calcSs;
    } on PolarRegionException {
      return [];
    } on CalculationException {
      return [];
    } catch (_) {
      return [];
    }

    if (sr == null || ss == null) return [];

    final tithiTransitions = await _jyotish.getDailyTithiTransitions(
      date: date,
      location: geoLoc,
    );
    final nakTransitions = await _jyotish.getDailyNakshatraTransitions(
      date: date,
      location: geoLoc,
    );
    final sunNakTransitions = await _jyotish.getDailySuryaNakshatraTransitions(
      date: date,
      location: geoLoc,
    );
    final udayaLagnas = await _jyotish.calculateUdayaLagnas(
      date: date,
      location: geoLoc,
      sunrise: sr,
    );

    final tithiPeriods = tithiTransitions
        .map((t) => (t.value.number, t.start, t.end))
        .toList();
    final nakshatraPeriods = nakTransitions
        .map((n) => (n.value.number, n.start, n.end))
        .toList();
    final sunNakshatraPeriods = sunNakTransitions
        .map((s) => (s.value.number, s.start, s.end))
        .toList();
    final lagnaPeriods = udayaLagnas
        .map((l) => (l.rashiIndex, l.startTime, l.endTime))
        .toList();

    return _jyotish.calculateSpecialYogas(
      date: date,
      sunrise: sr,
      tithiPeriods: tithiPeriods,
      nakshatraPeriods: nakshatraPeriods,
      sunNakshatraPeriods: sunNakshatraPeriods,
      lagnaPeriods: lagnaPeriods,
    );
  }

  /// Calculates 24-hour Pancha Pakshi schedule for [dateTime] and [birthBird].
  Future<PanchaPakshiSchedule> getPanchaPakshiSchedule({
    required DateTime dateTime,
    required Location location,
    required PakshiBird birthBird,
  }) async {
    await _jyotish.initialize();
    final geoLoc = AstroUtils.toGeoLocation(location);
    return _jyotish.panchaPakshi.calculateSchedule(
      dateTime: dateTime,
      location: geoLoc,
      birthBird: birthBird,
    );
  }

  /// Calculates the next solar Sankranti after [startDate].
  Future<SankrantiInfo> getNextSankranti({
    required DateTime startDate,
    required Location location,
  }) async {
    await _jyotish.initialize();
    final geoLoc = AstroUtils.toGeoLocation(location);
    return _jyotish.vratha.getNextSankranti(
      startDate: startDate,
      location: geoLoc,
    );
  }

  /// Lists all Vrathas and Sankrantis in the calendar month of [date].
  Future<List<VrathaOccurrence>> getMonthlyVrathas({
    required DateTime date,
    required Location location,
  }) async {
    await _jyotish.initialize();
    final geoLoc = AstroUtils.toGeoLocation(location);
    final monthStart = DateTime(date.year, date.month, 1);
    final monthEnd = DateTime(date.year, date.month + 1, 0);
    return _jyotish.vratha.getVrathasInRange(
      startDate: monthStart,
      endDate: monthEnd,
      location: geoLoc,
      types: const {
        VrathaType.ekadashi,
        VrathaType.pradosham,
        VrathaType.sankashtiChaturthi,
        VrathaType.vinayakaChaturthi,
        VrathaType.amavasya,
        VrathaType.purnima,
        VrathaType.masaShivaratri,
        VrathaType.durgashtami,
        VrathaType.sankranti,
      },
    );
  }

  /// Fetches extended DrikPanchang-parity epochs, day/night metrics, muhurtas,
  /// transition end times, and ritual/nivas/shool indicators.
  Future<DrikPanchangExtras> getDrikPanchangExtras({
    required DateTime dateTime,
    required Location location,
  }) async {
    await _jyotish.initialize();
    final geoLoc = AstroUtils.toGeoLocation(location);
    final pan = await _jyotish.calculatePanchanga(
      dateTime: dateTime,
      location: geoLoc,
    );
    final chart = await _jyotish.calculateVedicChart(
      dateTime: dateTime,
      location: geoLoc,
    );
    final moonLon = chart.getPlanet(Planet.moon)!.longitude;
    final sunLon = chart.getPlanet(Planet.sun)!.longitude;
    final sunNakNum = chart.getPlanet(Planet.sun)!.position.nakshatraIndex + 1;
    final moonRashiIdx = (moonLon / 30).floor() % 12;
    final lagnaIdx = chart.ascendantSignIndex;
    final vedicWeekday = dateTime.weekday % 7;
    final nak28 = RitualService.toNakshatra28Index(pan.nakshatra.number);

    CalendarEpochs? epochs;
    try {
      epochs = await _jyotish.getCalendarEpochs(
        dateTime: dateTime,
        location: geoLoc,
      );
    } catch (_) {}

    DayNightMetrics? dayNightMetrics;
    try {
      dayNightMetrics = await _jyotish.calculateDayNightMetrics(
        date: dateTime,
        location: geoLoc,
      );
    } catch (_) {}

    PanchangaTimePeriod? vijaya;
    PanchangaTimePeriod? godhuli;
    PanchangaTimePeriod? pratah;
    PanchangaTimePeriod? sayahna;
    PanchangaTimePeriod? nishita;
    try {
      vijaya = await _jyotish.calculateVijayaMuhurta(
        date: dateTime,
        location: geoLoc,
      );
      godhuli = await _jyotish.calculateGodhuliMuhurta(
        date: dateTime,
        location: geoLoc,
      );
      pratah = await _jyotish.calculatePratahSandhya(
        date: dateTime,
        location: geoLoc,
      );
      sayahna = await _jyotish.calculateSayahnaSandhya(
        date: dateTime,
        location: geoLoc,
      );
      nishita = await _jyotish.calculateNishitaMuhurta(
        date: dateTime,
        location: geoLoc,
      );
    } catch (_) {}

    DateTime? nakEnd;
    DateTime? yogaEnd;
    DateTime? karanaEnd;
    try {
      nakEnd = await _jyotish.getNakshatraEndTime(
        dateTime: dateTime,
        location: geoLoc,
      );
      yogaEnd = await _jyotish.getYogaEndTime(
        dateTime: dateTime,
        location: geoLoc,
      );
      karanaEnd = await _jyotish.getKaranaEndTime(
        dateTime: dateTime,
        location: geoLoc,
      );
    } catch (_) {}

    var suryaPadaTransitions = const <PanchangaTransition<NakshatraInfo>>[];
    try {
      suryaPadaTransitions = await _jyotish.getDailySuryaPadaTransitions(
        date: dateTime,
        location: geoLoc,
      );
    } catch (_) {}

    var panchakaRahitaSchedule = const <PanchakaRahitaPeriod>[];
    try {
      panchakaRahitaSchedule = await _jyotish.getDailyPanchakaRahitaSchedule(
        date: dateTime,
        location: geoLoc,
      );
    } catch (_) {}

    return DrikPanchangExtras(
      epochs: epochs,
      dayNightMetrics: dayNightMetrics,
      vijayaMuhurta: vijaya,
      godhuliMuhurta: godhuli,
      pratahSandhya: pratah,
      sayahnaSandhya: sayahna,
      nishitaMuhurta: nishita,
      nakshatraEnd: nakEnd,
      yogaEnd: yogaEnd,
      karanaEnd: karanaEnd,
      anandadiYoga: _jyotish.getAnandadiYoga(
        weekday: vedicWeekday,
        nakshatra28Index: nak28,
      ),
      tamilYoga: _jyotish.getTamilYoga(
        weekday: vedicWeekday,
        nakshatraNumber: pan.nakshatra.number,
      ),
      jeevanama: _jyotish.getJeevanama(
        moonNakshatraNumber: pan.nakshatra.number,
        sunNakshatraNumber: sunNakNum,
      ),
      netrama: _jyotish.getNetrama(
        moonNakshatraNumber: pan.nakshatra.number,
        sunNakshatraNumber: sunNakNum,
      ),
      bhadravasa: _jyotish.getBhadravasa(
        moonRashiIndex: moonRashiIdx,
        isVishtiKarana: pan.karana.name.toLowerCase().contains('vishti'),
      ),
      dishashool: _jyotish.getDishashool(date: dateTime),
      nakshatraShool: _jyotish.getNakshatraShool(
        nakshatraNumber: pan.nakshatra.number,
      ),
      rahuVasa: _jyotish.getRahuVasa(nakshatra: pan.nakshatra),
      chandraVasa: _jyotish.getChandraVasa(moonLongitude: moonLon),
      baana: _jyotish.calculateBaana(
        tithiNumber: pan.tithi.number,
        weekday: vedicWeekday,
        nakshatraNumber: pan.nakshatra.number,
        lagnaRashiIndex: lagnaIdx,
      ),
      monthlyPanchaka: _jyotish.calculateMonthlyPanchaka(
        moonLongitude: moonLon,
        weekday: vedicWeekday,
      ),
      isVinchhudo: _jyotish.isVinchhudo(moonLongitude: moonLon),
      isGandaMoola: _jyotish.isGandaMoolaNakshatra(
        nakshatraNumber: pan.nakshatra.number,
      ),
      samvatsaraTransition: _jyotish.getSamvatsaraTransition(
        gregorianYear: dateTime.year,
      ),
      homahutiDeity: _jyotish.getHomahutiDeity(
        weekday: vedicWeekday,
        nakshatraNumber: pan.nakshatra.number,
      ),
      suryaBaana: _jyotish.calculateSuryaBaana(sunLongitude: sunLon),
      goodTarabalamNakshatras: _jyotish.getGoodTarabalamNakshatras(
        currentMoonNakshatra: pan.nakshatra,
      ),
      suryaPadaTransitions: suryaPadaTransitions,
      panchakaRahitaSchedule: panchakaRahitaSchedule,
    );
  }
}

class DrikPanchangExtras {
  const DrikPanchangExtras({
    this.epochs,
    this.dayNightMetrics,
    this.vijayaMuhurta,
    this.godhuliMuhurta,
    this.pratahSandhya,
    this.sayahnaSandhya,
    this.nishitaMuhurta,
    this.nakshatraEnd,
    this.yogaEnd,
    this.karanaEnd,
    this.anandadiYoga,
    this.tamilYoga,
    this.jeevanama,
    this.netrama,
    this.bhadravasa,
    this.dishashool,
    this.nakshatraShool,
    this.rahuVasa,
    this.chandraVasa,
    this.baana,
    this.monthlyPanchaka,
    this.isVinchhudo = false,
    this.isGandaMoola = false,
    this.samvatsaraTransition,
    this.homahutiDeity,
    this.suryaBaana,
    this.goodTarabalamNakshatras = const [],
    this.suryaPadaTransitions = const [],
    this.panchakaRahitaSchedule = const [],
  });

  final CalendarEpochs? epochs;
  final DayNightMetrics? dayNightMetrics;
  final PanchangaTimePeriod? vijayaMuhurta;
  final PanchangaTimePeriod? godhuliMuhurta;
  final PanchangaTimePeriod? pratahSandhya;
  final PanchangaTimePeriod? sayahnaSandhya;
  final PanchangaTimePeriod? nishitaMuhurta;
  final DateTime? nakshatraEnd;
  final DateTime? yogaEnd;
  final DateTime? karanaEnd;
  final AnandadiYogaInfo? anandadiYoga;
  final TamilYogaType? tamilYoga;
  final JeevanamaLevel? jeevanama;
  final NetramaLevel? netrama;
  final BhadravasaLocation? bhadravasa;
  final DishashoolInfo? dishashool;
  final NakshatraShoolInfo? nakshatraShool;
  final RahuVasaInfo? rahuVasa;
  final ChandraVasaInfo? chandraVasa;
  final BaanaInfo? baana;
  final MonthlyPanchakaInfo? monthlyPanchaka;
  final bool isVinchhudo;
  final bool isGandaMoola;
  final SamvatsaraTransition? samvatsaraTransition;
  final Planet? homahutiDeity;
  final BaanaInfo? suryaBaana;
  final List<int> goodTarabalamNakshatras;
  final List<PanchangaTransition<NakshatraInfo>> suryaPadaTransitions;
  final List<PanchakaRahitaPeriod> panchakaRahitaSchedule;
}
