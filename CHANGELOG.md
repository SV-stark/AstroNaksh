# Changelog

All notable changes to AstroNaksh are documented in this file.

## [Unreleased] - 2026-12-04

### Added
- **Synced `packages/jyotish` & Wired Brihat Horoscope Parity Modules**:
  - Synced `packages/jyotish` with Lal Kitab, Avakahada Chakra, Ghaat Chakra & Anukool Bindu, Ank Jyotish (Numerology), Remedies, Shubh Ghadi, Ishta Devata, 100-year Sade Sati report, Western & Cusp Aspects, Tajika 27 Sahams, Panchadhikari, and Mudda Yogini Dasha.
  - Added **Lal Kitab** (`LalKitabTab`) as a subsection of Horoscope in the left-side `NavigationPane` option tree (`ChartScreen`) showing Teva classifications, planetary statuses (`Nek`/`Manda`, `Soya`, `Kismat Jaganewala`), 9 Rinas, 35-year Dasha cycle, and age-based Varshaphal + 12 monthly charts.
  - Added **Brihat Horoscope Insights** (`BrihatInsightsScreen`, accessible from Pro Lab Hub & Analysis menu) with tabs for Avakahada & Ghaat/Anukool, Ank Jyotish (Numerology), Classical Remedies & Shubh Ghadi Dasha windows, and Western & Cusp Aspects.
  - Wired **Ishta Devata** into `JaiminiScreen`, **100-Year Sade Sati & Chhoti Panoti Schedule** into `SadeSatiScreen`, and **Panchadhikari** & **Mudda Yogini Dasha** into `VarshaphalScreen`.
- **Synced `packages/jyotish` (`2f103c5`) & Wired Maitreya / Gajachchhaya Yogas**:
  - Synced updated `jyotish` files (`jyotish_core.dart`, `muhurta.dart`, `muhurta_service.dart`, `API_REFERENCE.md`, `CHANGELOG.md`) with `SpecialYogaType.maitreya`, `SpecialYogaType.gajachchhaya`, and `lagnaPeriods` support on `calculateSpecialYogas` / `calculateMuhurta`.
  - Updated `PanchangService.getSpecialYogas` to pass full daily `tithiTransitions`, `nakTransitions`, `sunNakTransitions`, and `udayaLagnas` (`calculateUdayaLagnas`) into `_jyotish.calculateSpecialYogas(...)`, and added UI labels for Maitreya Yoga and Gajachchhaya Yoga in `PanchangSpecialYogasTab`.
- **Synced `packages/jyotish` (`469c058`) & Wired New Panchang/Muhurta APIs**:
  - Synced updated `jyotish` files (`jyotish_core.dart`, `muhurta.dart`, `muhurta_service.dart`, `ritual_service.dart`, `masa_service.dart`, `panchanga_service.dart`, `panchang_strength_service.dart`, `API_REFERENCE.md`, `CHANGELOG.md`).
  - Extended `DrikPanchangExtras` and `PanchangService.getDrikPanchangExtras` with `samvatsaraTransition` (`getSamvatsaraTransition`), `homahutiDeity` (`getHomahutiDeity`), `suryaBaana` (`calculateSuryaBaana`), `goodTarabalamNakshatras` (`getGoodTarabalamNakshatras`), `suryaPadaTransitions` (`getDailySuryaPadaTransitions`), and `panchakaRahitaSchedule` (`getDailyPanchakaRahitaSchedule`).
  - Wired Barhaspatya Samvatsara transition, Homahuti deity, Surya Baana, Surya Nakshatra Pada transitions, and Good Tarabalam Stars into `PanchangElementsTab`, and the full sunrise-to-sunrise `Panchaka Rahita Muhurta Schedule` into `PanchangMuhurtaTab`.

## [Unreleased] - 2026-12-03

### Added
- **Extended Day Panchang & DrikPanchang Parity (`PanchangService`, `PanchangElementsTab`, `PanchangMuhurtaTab`, `PanchangInauspiciousTab`)**:
  - Synced `packages/jyotish/lib` with upstream `e17bcb2` (`drikpanchang_parity_test.dart` additions).
  - Wired `DrikPanchangExtras` into `PanchangElementsTab` and `PanchangMuhurtaTab`: Kaliyuga year, Kali Ahargana, Dinamana/Ratrimana/Madhyahna, Nakshatra/Yoga/Karana end times, Vijaya/Godhuli/Pratah Sandhya/Sayahna Sandhya/Nishita Muhurtas, Anandadi & Tamil Yoga, Jeevanama & Netrama, Dishashool, Nakshatra Shool, Rahu/Chandra/Bhadra Vasa, Baana, Monthly Panchaka, Vinchhudo, and Ganda Moola indicators.
  - Added 1/15th-daytime `Durmuhurtam` windows to `PanchangService.getInauspicious`.
- **Upagrahas & Special Points (Togglable)**:
  - Added `includeUpagrahas` toggle to `ChartCustomization` and `SettingsScreen`, wired through `KPChartService.generateCompleteChart` (`calculateVedicChart(..., includeUpagrahas: ...)`).
  - Added **Special Points (Sphutas & Bindus)** (`Bhrigu Bindu`, `Yogi`, `Avayogi`, `Sahayogi`, `Beeja`, `Kshetra Sphuta`) and **Upagrahas** (5 Aprakasha + `Gulika`, `Mandi`, `Kaala`, `Mrityu`, `Artha Prahara`, `Yamaghantaka`) cards to `DetailsTab`.
- **Pancha Pakshi Shastra (`PanchangPanchaPakshiTab`)**:
  - Added `getPanchaPakshiSchedule` to `PanchangService` and wired a dedicated **Pancha Pakshi** tab in `PanchangScreen` with Birth Bird selector, current-Yama badge, and 5 Day + 5 Night Yamas.
- **Vratha / Festival & Sankranti Calculator (`PanchangVrathasTab`)**:
  - Added `getNextSankranti` and `getMonthlyVrathas` to `PanchangService` and wired a **Vrathas** tab in `PanchangScreen` displaying the next Solar Sankranti ingress timestamp and monthly Ekadashi, Pradosham, Sankashti/Vinayaka Chaturthi, Amavasya, Purnima, Masa Shivaratri, and Durgashtami dates.

### Fixed
- **Timezone & Rise/Set Accuracy Across Services**:
  - Added `AstroUtils.resolveTimezone`, `AstroUtils.toGeoLocation`, and `AstroUtils.toLocalTime` (via `lat_lng_to_timezone`) and updated `PanchangService`, `PanchangScreen`, `GowriPanchangaService`, `KPChartService`, `BirthDetailsService`, `ShadbalaCalculator`, `LifePredictionService`, `RashiphalService`, `SarvatobhadraService`, and `TransitAnalysis` so local wall-clock times are no longer evaluated as UTC.
  - Updated `PanchangService.getPanchang` to use `panchanga.sunrise`, `panchanga.sunset`, `panchanga.moonrise`, and `panchanga.moonset` directly, removing the LMT (`longitude / 15 * 60`) offset bug, and enabled `hinduRising: true` on `getSunriseSunset` calls.
- **CustomChartService Double-Ayanamsa & Node Fix**:
  - Fixed `CustomChartService.calculateChart` so `overrideAyanamsa` recovers tropical longitude (`+ lahiriAyanamsa`) before subtracting `overrideAyanamsa`, and respected `useTrueNode` for Rahu.
- **Synced `packages/jyotish` Core**:
  - Updated `packages/jyotish/lib` with Hindu-rising defaults, 1/15th-daytime Durmuhurtam alignment, Ashtottari group-span balance, Narayana 4-tier Jaimini strength, Shadbala MC/IC Dig Bala, and all new `jyotish` exports in `core.dart`.

## [Unreleased] - 2026-12-02

### 🔭 Newly Wired Jyotish Features & Full-App Celestial Polish
- **Career & Vocation (D-10)** (`CareerAnalysisScreen`): Added Dashamsha career strength assessment, 10th sign/lord badges, primary career domains, strong D-10 planets, and career themes.
- **Graha Avastha (Planetary States)** (`GrahaAvasthaScreen`): Added per-planet effect strength bars and Baladi, Jagratadi, and Deeptadi state badges.
- **Event Timing Predictor** (`EventTimingScreen`): Wired `findEventTimingWindows` with category selection, 3/6/12-month horizons, and scored Dasha + Transit windows.
- **Sade Sati & Dhaiya Tracker** (`SadeSatiScreen`): Wired `calculateSpecialTransits` with date selection, Sade Sati phase & progress bar, Dhaiya (Panoti), and Panchak status.
- **Bhava Chalit & Strength Overview**: Added a live `Rashi (D-1)` ↔ `Bhava Chalit` toggle + shifts summary in `D1Tab`, and a ranked **Strength Overview** summary card in `StrengthTab`.
- **Udaya Lagna, Sarvatobhadra & SVG Share**: Added the `Udaya Lagna` schedule tab in `PanchangScreen`, linked `SarvatobhadraScreen` into `ChartScreen` / `ProLabHubTab`, and added `SVG Vector` export to the share dialog.
- **East Indian & Western Chart Painters**: Implemented `EastIndianChartPainter` and `WesternChartPainter` and wired all 4 `ChartStyle` modes in `ChartWidget`.
- **Full-App Celestial Polish & Tests**: Updated `PanchangScreen`, `RashiphalScreen`, `LifePredictionsScreen`, `ChartComparisonScreen`, and `SettingsScreen` headers/cards; added `jyotish_wired_features_test.dart` and `batch2_features_test.dart` (23/23 UI tests passing, 0 `flutter analyze` issues).

### ✨ Celestial Manuscript UI Redesign (Phases 1–4)
- **Design System & Typography (`AppStyles`, `CelestialWidgets`)**:
  - Introduced the **Celestial Manuscript** palette (Midnight Indigo dark, Warm Ivory Manuscript light, True Black OLED, Champagne Gold `#E6C27A`, Burnished Bronze `#9A6B16` for WCAG AA light-mode contrast), 7-shade HSL `AccentColor` swatches, `Cormorant Garamond` display headings paired with `Outfit` UI copy and tabular numerals, and reusable `CelestialCard`, `CelestialBadge`, `CelestialSectionHeader`, and `CelestialShimmer` primitives.
  - Wired `useOledDark` through `ChartCustomization`, `main.dart`, and `SettingsScreen` (`True Black (OLED) Dark Mode` toggle).
- **Branded Splash & Personalized Home (`LoadingScreen`, `PanchangDailyWidget`, `HomeScreen`)**:
  - Added a radial midnight-indigo splash screen with a rotating 12-division gold mandala ring and bundled `Astronaksh.png` crest.
  - Upgraded `Today's Sky` with a custom-painted lunar phase disc (`_MoonPhasePainter`), Paksha badge, sunrise/sunset strip, and shimmer loading placeholders.
  - Redesigned `HomeScreen` with a responsive `Today's Sky` + `My Chart` hero, primary chart pinning (`SharedPreferences`), 2-tier **Daily Essentials** & collapsible **Pro Jyotish Lab** launcher, and a famous sample charts showcase.
- **Chart Studio & 4-Pillar Navigation (`ChartScreen`, `D1Tab`, `HouseDetailsPanel`, `ProLabHubTab`)**:
  - Consolidated `ChartScreen` into 4 pillars (**Chart**, **Timing**, **Insights**, **Pro Lab**), personalized the header with the chart owner's name, added `ProLabHubTab` surfacing all 18 analysis modules, and added a docked 5-tab mobile bottom navigation bar.
  - Upgraded `D1Tab` with a Big-3 summary strip, double-framed manuscript chart container, and a desktop (`>= 960px`) split-pane live `HouseDetailsPanel` inspector with `H1`–`H12` quick pills (while keeping `PlanetaryTimeline` mobile-safe and preserving all chart painter goldens).
  - Fixed two live `ChartScreen` Analysis navigation bugs (`_showAnalysisDialog` passing `destination.key` instead of `destination.title`, and `'bhava-bala'`/`'bhava_bala'` key matching).
- **Guided Birth Input & Shareable Cosmic Identity Card (`InputScreen`, `CelestialShareCard`)**:
  - Streamlined `InputScreen` into a centered 3-step guided flow (`1. Identity`, `2. Birth Moment`, `3. Birth Place`) with live step-completion badges, optional Profile Type pills, and mobile-safe pickers.
  - Added `CelestialShareCard` and `showCelestialShareCardDialog` for 1-tap PNG sharing of a branded 4:5 Big-3 & Mahadasha Cosmic Identity Card from `ChartScreen`.
- **UI & Golden Verification**: Added `styles_and_celestial_widgets_test.dart`, `phase2_home_and_splash_test.dart`, `phase3_chart_studio_test.dart`, and `phase4_input_and_share_card_test.dart` (20/20 UI & golden tests passing, 0 `flutter analyze` issues).

### 🌟 Advanced Jyotish Engine Upgrade (v2.20.8 Integration)
- **Synchronized Jyotish Core**: Force-copied and integrated 153 calculation engine files from `jyotish-flutter-library-fork` v2.20.8, including modular calculation components (`widgets.dart`, `chart_svg_renderer.dart`, `ephemeris_models.dart`, and `ephemeris_cache.dart`).
- **Complete Re-Export Compatibility**: Preserved pure-Dart and Flutter compatibility in `package:jyotish/core.dart`, `analysis.dart`, and `muhurta.dart` for core models (`VedicChart`, `VargaConfiguration`, `SpecialLagnas`, `PrastaraResult`, `GrahaYuddha`, `CompatibilityReport`, `chart_renderer.dart`, `vedic_clock.dart`).
- **Dependency & SDK Modernization**: Upgraded `freezed: ^4.0.1`, `riverpod_generator: ^4.0.10`, and associated build dependencies in `pubspec.yaml` to ensure clean compatibility with current Flutter SDK null-safety constraints.

### 📐 Chart & Mathematical Precision Enhancements
- **High-Precision Solar Return Alignment**: Updated `VarshaphalScreen` to calculate native annual charts using exact astronomical `solarReturnTime` from `calculateSolarReturn(...)` rather than approximate calendar-year timestamps.
- **Special Mathematical Lagnas on Charts**:
  - Added `showSpecialLagnas` preference to `ChartCustomization` and `SettingsScreen`.
  - Added real-time display of **Hora Lagna (HL)**, **Ghati Lagna (GL)**, and **Sree Lagna (SL)** in `ChartWidget` house inspection cards.
- **Zodiac Sign Label Mapping**: Standardized `AstrologyConstants.signNames` and `getSignName` to use `Rashi.label` ('Aries', 'Taurus', etc.) instead of lowercase enum identifiers, resolving model and test assertions.

### 🎨 Vector SVG Export & Sharing
- **Native Vector SVG Generation**: Integrated `SvgChartExporter.fromVedicChart` and `saveVedicChartSvg` powered by `VedicChartRenderer` for lossless, high-DPI SVG chart exports.
- **Vector Chart Sharing**: Added `ChartShareService.shareChartSvg` for direct sharing of vector chart files across mobile and desktop platforms.
- **Ephemeris Cache Control**: Added `EphemerisManager.clearCache()` to allow explicit runtime clearing of Swiss Ephemeris FFI caches.

### 🛠️ Verification & Quality Assurance
- **GitHub Actions Linux CI Test Suite Fix**:
  - Enhanced `.github/workflows/nightly.yml` to install `libswe-dev` and `build-essential` on `ubuntu-latest`.
  - Added Linux C compilation of `libswisseph.so` directly from official Swiss Ephemeris sources in `scripts/setup_swisseph.ps1`.
  - Expanded `SwissEphBindings._loadLibrary` to automatically probe local project paths (`.`, `packages/jyotish`, `assets/ephe`, executable dir) and system library locations (`/usr/local/lib`, `/usr/lib/x86_64-linux-gnu`) before dynamic name fallback.
  - Hardened `AppEnvironment` and `EphemerisManager` against headless test runner missing plugin exceptions by adding Linux XDG/Home directory fallbacks and local disk ephemeris discovery.
- **100% Test Suite Verification**: All 164 unit, widget, and logic tests passing cleanly (`flutter test`).
- **Zero Static Analysis Errors**: `flutter analyze` passing across both root workspace and `packages/jyotish` with 0 errors and 0 warnings.
- **Consistent Code Formatting**: All files formatted according to Dart style guidelines with `dart format`.

## [1.0.0] - 2026-08-24

### 🚀 Dependency & Architecture Consolidation
- **Consolidated SQLite Stack**: Migrated `CityDatabase` from `sqflite` to `package:sqlite3/sqlite3.dart`, allowing complete removal of `sqflite` and `sqflite_common_ffi` dependencies and boilerplate FFI initializations.
- **Removed Unused / EOL Dependencies**:
  - Removed deprecated `sqlite3_flutter_libs` (functionality now provided directly by modern `sqlite3`).
  - Removed unused dependencies: `showcaseview`, `math_expressions`, `cupertino_icons`, `dartx`.
  - Removed brittle `dependency_overrides` from `pubspec.yaml`.
- **Added Testing & Security Tools**:
  - Added `flutter_secure_storage` for OS-level credential vault protection.
  - Added `mocktail` to `dev_dependencies` for clean mock testing.

### 🔒 Security & Persistence
- **Secure WebDAV Credential Storage**: WebDAV credentials are now secured via `FlutterSecureStorage` with XOR/base64 encoded fallback for resilient multi-platform support.
- **Non-Destructive Database Restore**: Upgraded `BackupService.restoreLocal` to transactional SQLite `ATTACH DATABASE` and schema-safe table data copying, preventing connection invalidation for active screens.
- **Fault-Tolerant Settings Deserialization**: Implemented field-by-field safe JSON decoding in `SettingsNotifier` so corrupted individual settings fields never wipe the entire settings payload.

### ⚡ Performance & Caching
- **Shadbala Calculation Caching**: Added upfront `ShadbalaResult` caching across `BhavaBala` and `LifePredictionService`, eliminating ~20× redundant ephemeris and planetary strength recalculations.
- **Immediate Chart Rendering**: Updated `ChartWidget` to instantly render using default theme fallbacks during initial asynchronous settings loading, preventing layout flicker and progress ring blocking.

### 🎯 Astrological Calculation Fixes & Enhancements
- **Ketu & Rahu Attribution**: Fixed `_parsePlanetName` so Ketu is accurately mapped to `Planet.southNode` (Mean Node) rather than Rahu, ensuring correct KP star/sub-lord prediction weights.
- **Tara Kuta Alignment**: Corrected off-by-one difference logic for Vipat, Pratyak, and Naidhana tara classifications in compatibility scoring.
- **Unified Compatibility Scoring**: Standardized single-source 36-point Ashta-Kuta engine and 100-point normalized compatibility scoring to eliminate score saturation and dual conflicting matching engines.
- **Exact Solar Return Age**: Fixed `calculateExactAge` in `VarshaphalSystem` to measure precise fractional elapsed years at solar return rather than simple calendar-year subtraction.
- **Dynamic Transit Tithi & Nodes**: Implemented dynamic tithi calculations and explicit Rahu/Ketu transit conjunction checks in `TransitAnalysis`.
- **Yoga & Dosha Model Completeness**: Added missing cancellation and manifestation fields to `BhangaResult.==` and `hashCode`.

### 🛠️ Code Health & Maintenance
- **Repository Hygiene**: Removed tracked build artifacts (`problems-report.html` and Gradle cache locks) and updated `.gitignore`.
- **Ephemeris Network Resiliency**: Added error handling and logging for non-200 HTTP responses during Swiss Ephemeris asset synchronization.
- **UI Responsiveness**: Added layout constraints and text ellipsis in `ChartWidget` house inspection cards to prevent `RenderFlex` overflows on small viewports.
- **100% Test Suite Verification**: All 152 unit, widget, and golden tests passing cleanly with 0 static analysis errors.
