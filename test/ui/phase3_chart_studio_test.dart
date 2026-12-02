import 'package:astronaksh/core/chart_customization.dart';
import 'package:astronaksh/ui/chart/tabs/d1_tab.dart';
import 'package:astronaksh/ui/chart/tabs/pro_lab_hub_tab.dart';
import 'package:astronaksh/ui/chart/widgets/house_details_panel.dart';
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
      .withPlanetInSign(Planet.sun, 1, 12.0)
      .withPlanetInSign(Planet.moon, 4, 18.0)
      .withPlanetInSign(Planet.jupiter, 9, 20.0)
      .build();

  group('Phase 3 Chart Studio', () {
    testWidgets('HouseDetailsPanel renders in embedded and modal modes', (
      tester,
    ) async {
      for (final embedded in [true, false]) {
        await tester.pumpWidget(
          FluentApp(
            theme: AppStyles.darkTheme,
            home: ScaffoldPage(
              content: embedded
                  ? SingleChildScrollView(
                      child: HouseDetailsPanel(
                        houseIndex: 1,
                        data: sampleChartData,
                        embedded: true,
                      ),
                    )
                  : SizedBox(
                      height: 600,
                      child: HouseDetailsPanel(
                        houseIndex: 1,
                        data: sampleChartData,
                        embedded: false,
                      ),
                    ),
            ),
          ),
        );
        await tester.pump();

        expect(find.textContaining('House 1'), findsOneWidget);
        expect(find.text('Significations & Karakatwas'), findsOneWidget);
        expect(tester.takeException(), isNull);
      }
    });

    testWidgets(
      'D1Tab renders desktop split-pane inspector and mobile layout cleanly',
      (tester) async {
        // Desktop split-pane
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

        expect(find.byType(ChartWidget), findsOneWidget);
        expect(find.byType(HouseDetailsPanel), findsOneWidget);
        expect(find.text('H1'), findsOneWidget);
        expect(tester.takeException(), isNull);

        // Mobile vertical layout
        tester.view.physicalSize = const Size(390, 844);
        await tester.pump();

        expect(find.byType(ChartWidget), findsOneWidget);
        expect(find.byType(HouseDetailsPanel), findsNothing);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets('ProLabHubTab renders groups and fires onSelectDestination', (
      tester,
    ) async {
      String? selectedKey;
      final groups = [
        const ProLabCategoryGroup(
          title: 'Strength',
          subtitle: 'Quantitative strength tables',
          destinations: [
            ProLabDestinationItem(
              key: 'shadbala',
              title: 'Shadbala',
              subtitle: 'Six-fold planetary strength',
              icon: FluentIcons.favorite_star,
              color: AppStyles.primaryColor,
            ),
            ProLabDestinationItem(
              key: 'bhava-bala',
              title: 'Bhava Bala',
              subtitle: 'House strength & dignity',
              icon: FluentIcons.home,
              color: AppStyles.primaryColor,
            ),
          ],
        ),
      ];

      await tester.pumpWidget(
        FluentApp(
          theme: AppStyles.darkTheme,
          home: ScaffoldPage(
            content: ProLabHubTab(
              groups: groups,
              onSelectDestination: (key) => selectedKey = key,
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.text('Pro Jyotish Lab'), findsOneWidget);
      expect(find.text('Shadbala'), findsOneWidget);
      await tester.tap(find.text('Bhava Bala'));
      await tester.pump(const Duration(milliseconds: 200));

      expect(selectedKey, equals('bhava-bala'));
    });
  });
}
