import 'package:astronaksh/core/chart_customization.dart';
import 'package:astronaksh/ui/panchang/panchang_udaya_lagna_tab.dart';
import 'package:astronaksh/ui/predictions/life_predictions_screen.dart';
import 'package:astronaksh/ui/predictions/sade_sati_screen.dart';
import 'package:astronaksh/ui/styles.dart';
import 'package:astronaksh/ui/widgets/chart_widget.dart';
import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jyotish/jyotish.dart' hide ChartStyle;

import '../utils/test_chart_builder.dart';

void main() {
  final sampleChartData = TestChartBuilder()
      .withAscendantSign(1)
      .withPlanetInSign(Planet.sun, 1, 14.0)
      .withPlanetInSign(Planet.moon, 4, 18.0)
      .withPlanetInSign(Planet.jupiter, 9, 10.0)
      .build();

  group('Batch 2 Jyotish Features & Celestial Polish', () {
    testWidgets('SadeSatiScreen renders date selector and status cleanly', (
      tester,
    ) async {
      await tester.pumpWidget(
        FluentApp(
          theme: AppStyles.darkTheme,
          home: SadeSatiScreen(chartData: sampleChartData),
        ),
      );
      await tester.pump();

      expect(find.text('Sade Sati & Dhaiya Tracker'), findsOneWidget);
      expect(find.text('Check Status'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
      'PanchangUdayaLagnaTab renders periods and highlights active window',
      (tester) async {
        final now = DateTime.now();
        final periods = [
          UdayaLagnaPeriod(
            rashiIndex: 0,
            rashiName: 'Mesha',
            startTime: now.subtract(const Duration(minutes: 30)),
            endTime: now.add(const Duration(minutes: 90)),
          ),
          UdayaLagnaPeriod(
            rashiIndex: 1,
            rashiName: 'Vrishabha',
            startTime: now.add(const Duration(minutes: 90)),
            endTime: now.add(const Duration(minutes: 210)),
          ),
        ];

        await tester.pumpWidget(
          FluentApp(
            theme: AppStyles.darkTheme,
            home: ScaffoldPage(
              content: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: PanchangUdayaLagnaTab(periods: periods),
              ),
            ),
          ),
        );
        await tester.pump();

        expect(find.text('Udaya Lagna Schedule'), findsOneWidget);
        expect(find.text('Mesha'), findsOneWidget);
        expect(find.text('Vrishabha'), findsOneWidget);
        expect(find.text('Active Now'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets('ChartWidget renders all 4 ChartStyles without errors', (
      tester,
    ) async {
      for (final style in ChartStyle.values) {
        await tester.pumpWidget(
          ProviderScope(
            child: FluentApp(
              theme: AppStyles.darkTheme,
              home: ScaffoldPage(
                content: Center(
                  child: ChartWidget(
                    planetsBySign: const {
                      1: ['Su', 'Asc'],
                      4: ['Mo'],
                      9: ['Ju'],
                    },
                    ascendantSign: 1,
                    style: style,
                    size: 300,
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pump();

        expect(find.byType(ChartWidget), findsOneWidget);
        expect(tester.takeException(), isNull);
      }
    });

    testWidgets('LifePredictionsScreen renders Celestial header cleanly', (
      tester,
    ) async {
      await tester.pumpWidget(
        FluentApp(
          theme: AppStyles.darkTheme,
          home: LifePredictionsScreen(chartData: sampleChartData),
        ),
      );
      await tester.pump();

      expect(find.text('Life Predictions'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
