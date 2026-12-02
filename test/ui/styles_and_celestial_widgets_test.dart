import 'package:astronaksh/core/chart_customization.dart';
import 'package:astronaksh/ui/styles.dart';
import 'package:astronaksh/ui/widgets/celestial_widgets.dart';
import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {

  group('AppStyles Celestial Manuscript tokens', () {
    test('dark, light, and oled themes have multi-shade accent swatches', () {
      for (final theme in [
        AppStyles.darkTheme,
        AppStyles.lightTheme,
        AppStyles.oledTheme,
      ]) {
        final accent = theme.accentColor;
        expect(accent.darkest, isNot(equals(accent.lightest)));
        expect(accent.dark, isNot(equals(accent.light)));
      }
      expect(
        AppStyles.oledTheme.scaffoldBackgroundColor,
        equals(AppStyles.oledBackground),
      );
      expect(
        AppStyles.darkTheme.scaffoldBackgroundColor,
        equals(AppStyles.darkBackground),
      );
      expect(
        AppStyles.lightTheme.scaffoldBackgroundColor,
        equals(AppStyles.lightBackground),
      );
    });
  });

  group('ChartCustomization OLED setting', () {
    test('round-trips useOledDark through toJson, fromJson, and copyWith', () {
      final initial = ChartCustomization();
      expect(initial.useOledDark, isFalse);

      final updated = initial.copyWith(useOledDark: true);
      expect(updated.useOledDark, isTrue);

      final json = updated.toJson();
      expect(json['useOledDark'], isTrue);

      final restored = ChartCustomization.fromJson(json);
      expect(restored.useOledDark, isTrue);

      restored.resetToDefaults();
      expect(restored.useOledDark, isFalse);
    });
  });

  group('Celestial widgets', () {
    testWidgets('render cleanly in dark and light FluentApp themes', (
      tester,
    ) async {
      for (final theme in [AppStyles.darkTheme, AppStyles.lightTheme]) {
        var tapped = false;
        await tester.pumpWidget(
          FluentApp(
            theme: theme,
            home: ScaffoldPage(
              content: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const CelestialSectionHeader(
                    title: 'Cosmic Today',
                    subtitle: 'Daily celestial overview',
                    trailing: CelestialBadge(
                      label: 'Shukla Paksha',
                      icon: FluentIcons.sunny,
                    ),
                  ),
                  const SizedBox(height: 12),
                  CelestialCard(
                    accentBorder: true,
                    onPressed: () => tapped = true,
                    child: const Text('Birth Chart'),
                  ),
                  const SizedBox(height: 12),
                  const CelestialShimmer(width: 180, height: 16),
                ],
              ),
            ),
          ),
        );

        await tester.pump();
        expect(find.text('Cosmic Today'), findsOneWidget);
        expect(find.text('Shukla Paksha'), findsOneWidget);
        expect(find.text('Birth Chart'), findsOneWidget);

        await tester.tap(find.text('Birth Chart'));
        await tester.pump(const Duration(milliseconds: 200));
        expect(tapped, isTrue);
      }
    });
  });
}
