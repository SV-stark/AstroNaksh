# ✨ AstroNaksh

<p align="center">
  <img src="Astronaksh.png" alt="AstroNaksh Logo" width="200">
</p>

**A Comprehensive Vedic Astrology & KP System Desktop & Web Application**

Built with Flutter, powered by precision astronomical calculations, and designed for both beginners and professional astrologers.

<p align="center">
  <img src="https://img.shields.io/badge/Dart-3.10+-blue.svg" alt="Dart Version">
  <img src="https://img.shields.io/badge/Flutter-Desktop%20%26%20Web-02569B.svg" alt="Flutter Platforms">
  <img src="https://img.shields.io/badge/License-GPL--3.0-green.svg" alt="License">
  <img src="https://img.shields.io/badge/Vedic-Astrology-orange.svg" alt="Vedic Astrology">
  <img src="https://img.shields.io/badge/KP-System-purple.svg" alt="KP System">
</p>

---

## 🎯 What is AstroNaksh?

**AstroNaksh** is a modern, open-source application that brings the profound wisdom of Vedic astrology and the precision of the KP System to your desktop and browser.

### Mission
Our goal is to democratize access to authentic Vedic astrological knowledge by preserving tradition while embracing modern precision technology.

### Vision
To become the world's most trusted, accurate, and comprehensive Vedic astrology platform—bridging ancient wisdom with contemporary life.

---

## 🕉️ About Vedic Astrology

### The Science of Light
Vedic Astrology, known as **Jyotish**, is one of the oldest astrological systems, with roots tracing back over 5,000 years to ancient India. Unlike Western astrology, it employs the **Sidereal Zodiac**, aligned with fixed star positions.

### Key Foundational Concepts
- **Nakshatras**: 27 lunar mansions providing nuanced life insights.
- **Dasha Systems**: Predictive timing based on planetary periods.
- **KP System**: A scientific refinement by Prof. K.S. Krishnamurti for high-precision predictions.

---

## 📚 Table of Contents
- [Features & Statistics](#-features--statistics)
- [Accuracy & Performance](#-accuracy--performance)
- [Why AstroNaksh?](#-why-astronaksh)
- [System Requirements](#-system-requirements)
- [Installation](#-installation)
- [Usage Guide](#-usage-guide)
- [Architecture & Structure](#-architecture--structure)
- [Roadmap](#-roadmap)
- [Documentation & Resources](#-documentation--resources)
- [Troubleshooting & FAQ](#-troubleshooting--faq)
- [Contributing](#-contributing)
- [Special Thanks](#-special-thanks)
- [Privacy & Security](#-privacy--security)
- [Contact & License](#-contact--license)

---

## ⭐ Features & Statistics

### Core Functionality
- ✨ **Accurate Chart Calculation**: Generate precise Vedic birth charts (Kundali) using Swiss Ephemeris data with **North Indian, South Indian, East Indian, and Western** chart styles, plus togglable **Upagrahas** (Gulika, Mandi, Aprakasha) and **Special Points** (Bhrigu Bindu, Yogi/Avayogi/Sahayogi, Beeja/Kshetra Sphuta).
- ⚡ **KP System**: Complete implementation of Krishnamurti Paddhati (249 sub-divisions, ABCD significators, cuspal interlinks).
- 🔮 **Interactive KP 1–249 Prashna Assistant**: Instant KP Horary query solver for 8 life categories (Job, Marriage, Health, Property, Finance, Education, Travel, Litigation) with verdict & timing guidance.
- 📕 **Lal Kitab**: Integrated into the Horoscope left-side navigation — Teva classifications (`Dharmi`, `Ratandh`, `Andhi`, `Nabalig`), planetary `Nek`/`Manda`/`Soya`/`Kismat Jaganewala` status, 9 Karmic Debts (Rinas), 35-year Lal Kitab Dasha cycle, and age-based Varshaphal with 12 monthly charts.
- 🧭 **Brihat Horoscope Insights**: Avakahada Chakra & astronomical birth data, Ghaat Chakra & Anukool Bindu, Ank Jyotish (Vedic/Chaldean Numerology), Classical Remedies (Life/Punya/Bhagya stones, Jadi, Rudraksha, Yantra), Shubh Ghadi Dasha windows, and Western & Cusp Aspects.
- 📊 **6 Dasha Systems**: Vimshottari, Yogini, Chara, Narayana, Ashtottari, and Kalachakra Dasha calculations.
- 🕉️ **Jaimini Astrology**: Chara Karakas, Karakamsa, **Ishta Devata**, 12 Arudha Padas, and Argala analysis.
- 🗓️ **Extended Panchang & Muhurta**: Daily Panchang elements, Hora, Choghadiya, Gowri Panchangam, Udaya Lagna, Special Yogas (including Maitreya & Gajachchhaya), Pancha Pakshi Shastra, Monthly Vrathas & Sankranti, Panchaka Rahita Muhurta schedule, Durmuhurtam, and Vedic Clock.
- 🔬 **Pro Lab & Special Modules**: Shadbala, Ashtakavarga, Bhava Bala, Graha Avastha, Sudarshan Chakra, Sarvatobhadra Chakra, 100-year Sade Sati & Dhaiya/Panoti tracker, Graha Yuddha, Gochara Vedha, Planetary Maitri, Nadi, Career (D-10), Progeny (D-7), Birth Time Rectifier, Ayanamsa Sandbox, Ayurveda, and multi-page PDF Reports.
- 🔮 **Horary & Compatibility**: Professional matchmaking with Ashtakoota, Manglik cancellation, and Dosha Samyam, plus Synastry chart comparison.
- 📅 **Enhanced Varshaphal**: Advanced Tajik system with Panchavargiya Bala, Varshesh selection, **Panchadhikari**, **Mudda Yogini Dasha**, and **27 Tajika Sahams**.

### App Statistics
- 🏙️ **Cities**: 208,000+ global and Indian cities supported (fully offline-first via indexed SQLite search).
- 📁 **Codebase**: ~57,900+ lines of Flutter/Dart across 160 files in `lib/` (plus bundled `packages/jyotish` engine).
- 📊 **Charts**: 16+ divisional charts (D1–D60 Shodashvarga & variations).


---

## 🛡️ Accuracy & Performance

### Calculation Precision
- ✅ **Swiss Ephemeris**: Sub-arcsecond accuracy (University of Bern engine).
- ✅ **Ayanamsa**: Support for Lahiri, Raman, Krishnamurti, and more.
- ✅ **Location**: 4 decimal places (±11 meters) with automatic DST handling.

### Performance Metrics
- ⚡ **Chart Generation**: < 500ms
- ⚡ **City Search**: < 100ms
- ⚡ **App Startup**: < 2 seconds

---

## 🚀 Why AstroNaksh?

| Feature | AstroNaksh | Other Apps |
|---------|-----------|------------|
| **Price** | ✅ Free & Open Source | ❌ Often subscription-based |
| **Privacy** | ✅ 100% Local / On-device | ❌ Cloud-based data sharing |
| **KP System** | ✅ Full implementation | ❌ Limited or missing |
| **Accuracy** | ✅ Swiss Ephemeris Grade | ❌ Lower precision algorithms |
| **Ads** | ✅ Zero advertisements | ❌ Often ad-supported |

### Unique Advantages
1. **Privacy First**: Your birth data never leaves your device.
2. **Professional Grade**: Used by practicing astrologers for precise client consultations.
3. **Open Source**: Transparent and community-auditable code.

---

## 💻 System Requirements

| Requirement | Minimum | Recommended |
|-------------|---------|-------------|
| **OS** | Windows 10 / Ubuntu 20.04 | Windows 11 / Ubuntu 22.04 |
| **RAM** | 4 GB | 8 GB+ |
| **Storage** | 500 MB free | 1 GB free |
| **Display** | 1280x720 | 1920x1080 |

---

## 📥 Installation

### Prerequisites
- Dart SDK `^3.10.7` / Flutter SDK
- Windows / Linux OS or a modern Web Browser

### Steps
1. **Clone the repository**
   ```bash
   git clone https://github.com/SV-stark/AstroNaksh.git
   cd AstroNaksh
   ```
2. **Install dependencies**
   ```bash
   flutter pub get
   ```
3. **Run the app**
   ```bash
   flutter run
   ```

**Build Release:**
```bash
flutter build windows --release  # For Windows
flutter build web --release      # For Web
```

---

## 🎮 Usage Guide

### Creating a Birth Chart
1. Tap **"New Chart"** on the home screen.
2. Enter Name, Date, Time, and Location (Latitude/Longitude).
3. Select preferred **ayanamsa** (Lahiri or Krishnamurti).
4. Tap **"Generate Chart"**.

### Advanced Analysis
- **KP System**: Navigate to the "KP Analysis" tab for sub-lords and significators.
- **Library**: Charts are automatically saved to the local SQLite database for future access.
- **Export**: Export any chart as an image or PDF report.

---

## 🏗️ Architecture & Structure

### Project Structure
- `lib/core/`: Core utilities and managers.
- `lib/data/`: Data models and offline-first SQLite global cities database interface.
- `lib/logic/`: Business logic (Vedic engines, KP logic).
- `lib/ui/`: User interface and reusable widgets.

### Tech Stack
- **Framework**: Flutter (Cross-platform)
- **Database**: SQLite (App state and 208k+ global and Indian cities database)
- **Engine**: Swiss Ephemeris (Astronomical accuracy)

### City Database Pre-population
The offline cities database is compiled by merging GeoNames global data and the legacy 50k Indian cities list to guarantee 100% backward compatibility. To rebuild or update the database:
1. Run `python scripts/prepare_city_db.py` to download the latest GeoNames datasets, extract and merge the legacy `cities2.json` from git history (`b3d2b6d`), and build the merged SQLite `cities.db`.
2. Copy the generated database to the assets directory: `Copy-Item cities.db assets/data/cities.db`.
3. The app automatically copies this database to the local on-device storage on startup, optimizing lookups with prefix matching and bounding box coordinates searches.

---

## 🗺️ Roadmap

### Current Status

- ✅ Basic chart generation
- ✅ Planet position calculation
- ✅ 27 Nakshatra identification
- ✅ KP Sub-lord framework
- ✅ Local database storage

### Phase 1: Core Completeness (In Progress)

- [x] Complete ABCD significator calculations
- [x] Implement all 249 KP subdivisions
- [x] Add Dasha (Vimshottari) calculations
- [x] Transit analysis (Gochara)
- [x] House division options (Placidus, Koch, etc.)
- [x] Divisional charts (Varga) - Navamsa, Dasamsa, etc.

### Phase 2: Predictions & Analysis

- [x] Daily prediction engine
- [x] Transit predictions
- [x] Yearly forecast (Varshaphal) - **Enhanced with Tajik Neelakantha rules**
- [x] Marriage compatibility (Kuta matching) - **Enhanced with Manglik Cancellation & Dosha Samyam**
- [x] Horary (Prashna) module
- [x] Muhurta (Electional) timing

### Phase 3: Advanced Features

- [x] PDF report generation
- [x] Chart comparison (Synastry)
- [x] Ashtakavarga system
- [x] Shadbala (Planetary strength)
- [x] Panchang (Daily almanac)
- [x] Eclipse calculations
- [x] Retrograde analysis

### Phase 4: Community & Polish

- [ ] Multi-language support (Hindi, Sanskrit, Tamil, etc.)
- [x] Chart sharing
- [x] Tutorial mode for beginners


### Phase 5: Research & Innovation

- [ ] AI-assisted pattern recognition
- [ ] Statistical validation studies
- [ ] Historical chart database
- [x] Integration with Ayurvedic recommendations

---

## 📚 Documentation & Resources

- [Changelog](CHANGELOG.md) — Release history and recent additions
- [Jyotish Engine API Reference](packages/jyotish/API_REFERENCE.md) — Complete calculation API documentation
- [Jyotish Engine Changelog](packages/jyotish/CHANGELOG.md) — Core library updates and parity milestones

---

## 🔧 Troubleshooting & FAQ

### Troubleshooting
- **App won't start**: Ensure Swiss Ephemeris files are in `assets/ephe/`.
- **Blank charts**: Verify the birth date is within 1800-2100 CE.
- **Location Issues**: Use the built-in search for 208,000+ global and Indian cities (fully offline-first).

### FAQ
**Q: Is this app free forever?**
A: Yes! AstroNaksh is open-source under the GPL-3.0 license.

**Q: Does it work offline?**
A: Yes! All calculations are performed on-device without requiring internet.

**Q: How do I backup my charts?**
A: Backup the SQLite file at `[app_directory]/data/astronaksh.db`.

---

## 🤝 Contributing

We welcome contributions from developers, astrologers, and designers!

1. Fork the repository.
2. Create a feature branch (`git checkout -b feature/AmazingFeature`).
3. Commit your changes (`git commit -m 'Add AmazingFeature'`).
4. Push to the branch (`git push origin feature/AmazingFeature`).
5. Open a Pull Request.

**Areas of need**: Astrological verification, UI/UX polish, and regional language translations.

---

## 🙏 Special Thanks

### Core Dependency: [**jyotish-flutter-library-fork**](https://github.com/SV-stark/jyotish-flutter-library-fork) ⭐
Built upon [**jyotish-flutter-library**](https://github.com/rajsanjib/jyotish-flutter-library) and extended in the bundled `packages/jyotish` engine for high-precision Swiss Ephemeris computations, KP, Jaimini, Lal Kitab, Tajika, and DrikPanchang/Brihat Horoscope parity algorithms.

### Acknowledgments
- **Swiss Ephemeris**: For the world-class astronomical engine.
- **Flutter Team**: For the beautiful cross-platform framework.
- **Vedic Sages**: For preserving this ancient wisdom through the ages.

---

## 🔒 Privacy & Security

### 100% Local. 0% Tracking.
AstroNaksh is designed with extreme privacy in mind.
- ✅ **No Cloud Uploads**: Your birth data never leaves your device.
- ✅ **No Analytics**: We do not collect usage statistics or telemetry.
- ✅ **No Personal Info**: No accounts or emails required to use the app.

---

## 📬 Contact & License

- **Issues**: [GitHub Issues](https://github.com/SV-Stark/AstroNaksh/issues)
- **License**: Distributed under the **GPL-3.0 License**. See `LICENSE` for more information.

---

**"The stars incline, they do not compel."**
*Explore the cosmos with AstroNaksh.*

<p align="center">
  <strong>Made with ❤️ in 🇮🇳 by SV-Stark</strong><br>
  If you find this project helpful, please consider giving it a ⭐ on GitHub!
</p>
