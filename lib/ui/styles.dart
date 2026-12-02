import 'package:fluent_ui/fluent_ui.dart';
import 'package:google_fonts/google_fonts.dart';

/// App theme types
enum AppThemeMode {
  light,
  dark,
  oled, // True black OLED optimized
}

/// Celestial Manuscript Design System for AstroNaksh.
class AppStyles {
  // Primary & Secondary Accents
  static const Color primaryColor = Color(0xFFE6C27A); // Warm Champagne Gold
  static const Color lightPrimaryColor = Color(0xFF9A6B16); // Burnished Bronze
  static const Color accentColor = Color(0xFF1E2952); // Deep Royal Indigo
  static const Color secondaryAccent = Color(0xFFA5B4FC); // Soft Lavender

  // Dark Mode Palette (Midnight Indigo)
  static const Color darkBackground = Color(0xFF0B0F1E);
  static const Color darkSurface = Color(0xFF141A2E);
  static const Color darkSurfaceElevated = Color(0xFF1C243D);
  static const Color darkBorder = Color(0xFF28314D);

  // OLED Mode Palette - True black for AMOLED displays
  static const Color oledBackground = Color(0xFF000000);
  static const Color oledSurface = Color(0xFF0C0F1A);
  static const Color oledSurfaceElevated = Color(0xFF14192B);
  static const Color oledBorder = Color(0xFF232B42);

  // Light Mode Palette (Warm Ivory Manuscript)
  static const Color lightBackground = Color(0xFFFAF7F2);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceElevated = Color(0xFFF3EEE6);
  static const Color lightBorder = Color(0xFFE5DCCE);

  // Text Ink Tokens
  static const Color darkTextPrimary = Color(0xFFF5F1E8);
  static const Color darkTextMuted = Color(0xFFA6B0C9);
  static const Color lightTextPrimary = Color(0xFF181D2F);
  static const Color lightTextMuted = Color(0xFF5D667E);

  static const Color white = Colors.white;
  static const Color grey = Colors.grey;

  // Astrological & Semantic Colors
  static const Color beneficColor = Color(0xFF2E9E6B); // Emerald Sage
  static const Color maleficColor = Color(0xFFD9534F); // Terracotta Rose
  static const Color neutralColor = Color(0xFF5B8DEF); // Celestial Cobalt
  static const Color warningColor = Color(0xFFD99B26); // Saffron Amber
  static const Color lavenderTone = Color(0xFF8B7CF6); // Soft Violet

  // Spacing
  static const double cardPadding = 16.0;
  static const double sectionSpacing = 24.0;
  static const double elementSpacing = 12.0;

  // Current theme mode (legacy fallback for non-context callers)
  static AppThemeMode currentThemeMode = AppThemeMode.dark;

  /// Builds an editorial serif + clean UI typography scale for [brightness].
  static Typography _buildTypography(Brightness brightness) {
    final base = Typography.fromBrightness(brightness: brightness);
    final ink = brightness == Brightness.dark
        ? darkTextPrimary
        : lightTextPrimary;

    TextStyle? serifHeading(TextStyle? style, double size, FontWeight weight) {
      return GoogleFonts.cormorantGaramond(
        textStyle: style,
        fontSize: size,
        fontWeight: weight,
        letterSpacing: 0.2,
        color: ink,
      );
    }

    return base.merge(
      Typography.raw(
        display: serifHeading(base.display, 38, FontWeight.w700),
        titleLarge: serifHeading(base.titleLarge, 28, FontWeight.w700),
        title: serifHeading(base.title, 22, FontWeight.w600),
        subtitle: serifHeading(base.subtitle, 19, FontWeight.w600),
        bodyLarge: base.bodyLarge?.copyWith(color: ink, height: 1.45),
        body: base.body?.copyWith(color: ink, height: 1.4),
        bodyStrong: base.bodyStrong?.copyWith(
          color: ink,
          fontWeight: FontWeight.w600,
        ),
        caption: base.caption?.copyWith(
          color: brightness == Brightness.dark
              ? darkTextMuted
              : lightTextMuted,
        ),
      ),
    );
  }

  // Fluent Dark Theme (Midnight Indigo)
  static FluentThemeData get darkTheme {
    return FluentThemeData(
      brightness: Brightness.dark,
      fontFamily: GoogleFonts.outfit().fontFamily,
      accentColor: _createAccentColor(primaryColor),
      scaffoldBackgroundColor: darkBackground,
      cardColor: darkSurface,
      typography: _buildTypography(Brightness.dark),
      iconTheme: const IconThemeData(color: darkTextPrimary),
      navigationPaneTheme: const NavigationPaneThemeData(
        backgroundColor: darkSurface,
        highlightColor: primaryColor,
      ),
    );
  }

  // Fluent OLED Theme - True black optimized
  static FluentThemeData get oledTheme {
    return FluentThemeData(
      brightness: Brightness.dark,
      fontFamily: GoogleFonts.outfit().fontFamily,
      accentColor: _createAccentColor(primaryColor),
      scaffoldBackgroundColor: oledBackground,
      cardColor: oledSurface,
      typography: _buildTypography(Brightness.dark),
      iconTheme: const IconThemeData(color: darkTextPrimary),
      navigationPaneTheme: const NavigationPaneThemeData(
        backgroundColor: oledSurface,
        highlightColor: primaryColor,
      ),
    );
  }

  // Fluent Light Theme (Warm Ivory Manuscript)
  static FluentThemeData get lightTheme {
    return FluentThemeData(
      brightness: Brightness.light,
      fontFamily: GoogleFonts.outfit().fontFamily,
      accentColor: _createAccentColor(lightPrimaryColor),
      scaffoldBackgroundColor: lightBackground,
      cardColor: lightSurface,
      typography: _buildTypography(Brightness.light),
      iconTheme: const IconThemeData(color: accentColor),
      navigationPaneTheme: const NavigationPaneThemeData(
        backgroundColor: lightSurfaceElevated,
        highlightColor: lightPrimaryColor,
      ),
    );
  }

  /// Get theme based on current mode
  static FluentThemeData get theme {
    switch (currentThemeMode) {
      case AppThemeMode.light:
        return lightTheme;
      case AppThemeMode.dark:
        return darkTheme;
      case AppThemeMode.oled:
        return oledTheme;
    }
  }

  /// Builds a true 7-shade Fluent [AccentColor] swatch from [base] so hover,
  /// pressed, and disabled states remain visually distinct.
  static AccentColor _createAccentColor(Color base) {
    final hsl = HSLColor.fromColor(base);
    Color shade(double delta) {
      final lightness = (hsl.lightness + delta).clamp(0.08, 0.92);
      return hsl.withLightness(lightness).toColor();
    }

    return AccentColor.swatch({
      'darkest': shade(-0.22),
      'darker': shade(-0.15),
      'dark': shade(-0.08),
      'normal': base,
      'light': shade(0.08),
      'lighter': shade(0.15),
      'lightest': shade(0.22),
    });
  }

  /// Whether the active [FluentTheme] is dark or OLED.
  static bool isDark(BuildContext context) {
    return FluentTheme.of(context).brightness == Brightness.dark;
  }

  /// Context-aware primary gold/bronze accent for high-contrast UI elements.
  static Color accentOf(BuildContext context) {
    return isDark(context) ? primaryColor : lightPrimaryColor;
  }

  /// Context-aware card surface color (respects OLED vs Midnight vs Ivory).
  static Color surfaceOf(BuildContext context) {
    return FluentTheme.of(context).cardColor;
  }

  /// Context-aware elevated surface color.
  static Color elevatedSurfaceOf(BuildContext context) {
    final theme = FluentTheme.of(context);
    if (theme.brightness == Brightness.light) {
      return lightSurfaceElevated;
    }
    return theme.scaffoldBackgroundColor == oledBackground
        ? oledSurfaceElevated
        : darkSurfaceElevated;
  }

  /// Context-aware hairline border color.
  static Color borderOf(BuildContext context) {
    final theme = FluentTheme.of(context);
    if (theme.brightness == Brightness.light) {
      return lightBorder;
    }
    return theme.scaffoldBackgroundColor == oledBackground
        ? oledBorder
        : darkBorder;
  }

  /// Context-aware muted ink color.
  static Color mutedTextOf(BuildContext context) {
    return isDark(context) ? darkTextMuted : lightTextMuted;
  }

  /// Editorial serif display style for section titles and hero headers.
  static TextStyle displayStyle(
    BuildContext context, {
    double fontSize = 26,
    FontWeight fontWeight = FontWeight.w600,
    Color? color,
  }) {
    final ink = color ?? (isDark(context) ? darkTextPrimary : lightTextPrimary);
    return GoogleFonts.cormorantGaramond(
      fontSize: fontSize,
      fontWeight: fontWeight,
      letterSpacing: 0.3,
      color: ink,
    );
  }

  /// Tabular-numeral style for astrological degrees, coordinates, and timings.
  static TextStyle tabularStyle(
    BuildContext context, {
    double? fontSize,
    FontWeight? fontWeight,
    Color? color,
  }) {
    final base = FluentTheme.of(context).typography.body ?? const TextStyle();
    return base.copyWith(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
  }

  /// Standard Celestial Manuscript card decoration with 1px hairline border.
  static BoxDecoration manuscriptCardDecoration(
    BuildContext context, {
    bool elevated = false,
    bool accentBorder = false,
    double radius = 12,
  }) {
    return BoxDecoration(
      color: elevated ? elevatedSurfaceOf(context) : surfaceOf(context),
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(
        color: accentBorder
            ? accentOf(context).withValues(alpha: 0.45)
            : borderOf(context),
        width: 1,
      ),
    );
  }

  /// Get background color for current theme
  static Color get backgroundColor {
    switch (currentThemeMode) {
      case AppThemeMode.light:
        return lightBackground;
      case AppThemeMode.dark:
        return darkBackground;
      case AppThemeMode.oled:
        return oledBackground;
    }
  }

  /// Get surface color for current theme
  static Color get surfaceColor {
    switch (currentThemeMode) {
      case AppThemeMode.light:
        return lightSurface;
      case AppThemeMode.dark:
        return darkSurface;
      case AppThemeMode.oled:
        return oledSurface;
    }
  }

  /// Get border color for current theme
  static Color get borderColor {
    switch (currentThemeMode) {
      case AppThemeMode.light:
        return lightBorder;
      case AppThemeMode.dark:
        return darkBorder;
      case AppThemeMode.oled:
        return oledBorder;
    }
  }
}
