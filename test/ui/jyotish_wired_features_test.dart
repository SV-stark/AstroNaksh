import 'package:astronaksh/core/chart_customization.dart';
import 'package:astronaksh/ui/analysis/career_analysis_screen.dart';
import 'package:astronaksh/ui/analysis/graha_avastha_screen.dart';
import 'package:astronaksh/ui/chart/tabs/d1_tab.dart';
import 'package:astronaksh/ui/predictions/event_timing_screen.dart';
import 'package:astronaksh/ui/styles.dart';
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
      .withPlanetInSign(Planet.mars, 10, 22.0)
      .withPlanetInSign(Planet.jupiter, 9, 10.0)
      .build();

  group('Newly wired Jyotish features', () {
    testWidgets('CareerAnalysisScreen renders D-10 career analysis cleanly', (
      tester,
    ) async {
      await tester.pumpWidget(
        FluentApp(
          theme: AppStyles.darkTheme,
          home: CareerAnalysisScreen(chartData: sampleChartData),
        ),
      );
      await tester.pump();

      expect(find.text('Career & Vocation (D-10)'), findsOneWidget);
      expect(find.text('Primary Career Domains'), findsOneWidget);
      await tester.scrollUntilVisible(find.text('Career Themes'), 200);
      expect(find.text('Career Themes'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('GrahaAvasthaScreen renders planetary state cards cleanly', (
      tester,
    ) async {
      await tester.pumpWidget(
        FluentApp(
          theme: AppStyles.darkTheme,
          home: GrahaAvasthaScreen(chartData: sampleChartData),
        ),
      );
      await tester.pump();

      expect(find.text('Graha Avastha (Planetary States)'), findsOneWidget);
      expect(find.textContaining('Baladi:'), findsWidgets);
      expect(find.textContaining('Jagratadi:'), findsWidgets);
      expect(find.textContaining('Deeptadi:'), findsWidgets);
      expect(tester.takeException(), isNull);
    });

    testWidgets('EventTimingScreen renders categories and timeframe controls', (
      tester,
    ) async {
      await tester.pumpWidget(
        FluentApp(
          theme: AppStyles.darkTheme,
          home: EventTimingScreen(chartData: sampleChartData),
        ),
      );
      await tester.pump();

      expect(find.text('Event Timing Predictor'), findsOneWidget);
      expect(find.text('Event Category'), findsOneWidget);
      expect(find.text('Analyze Windows'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('D1Tab toggles between Rashi (D-1) and Bhava Chalit', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        ProviderScope(
          child: FluentApp(
            theme: AppStyles.darkTheme,
            home: ScaffoldPage(
              content: D1Tab(
                data: sampleChartData,
                style: ChartStyle.northIndian,
                showAspects: false,
                timelineCurrentDate: DateTime(2026, 1, 1),
                isTimelinePlaying: false,
                timelineSpeed: 1.0,
                d1ChartKey: GlobalKey(),
                onTimelineDateChanged: (_) {},
                onTimelinePlay: () {},
                onTimelinePause: () {},
                onTimelineSpeedChanged: (_) {},
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.text('Rashi Chart (D-1)'), findsOneWidget);
      await tester.tap(find.text('Bhava Chalit'));
      await tester.pump();

      expect(find.text('Bhava Chalit (Cuspal)'), findsOneWidget);
      expect(find.text('Bhava Chalit Shifts'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
