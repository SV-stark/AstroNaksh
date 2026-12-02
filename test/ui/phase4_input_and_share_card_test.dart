import 'package:astronaksh/core/database.dart';
import 'package:astronaksh/ui/input_screen.dart';
import 'package:astronaksh/ui/styles.dart';
import 'package:astronaksh/ui/widgets/celestial_share_card.dart';
import 'package:drift/native.dart';
import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jyotish/jyotish.dart' hide ChartStyle;

import '../utils/test_chart_builder.dart';

void main() {
  final sampleChartData = TestChartBuilder()
      .withAscendantSign(5) // Leo
      .withPlanetInSign(Planet.sun, 1, 15.0)
      .withPlanetInSign(Planet.moon, 2, 18.0) // Taurus -> Rohini
      .build();

  group('Phase 4 Guided Input & Cosmic Share Card', () {
    testWidgets('CelestialShareCard renders Big-3 identity without overflow', (
      tester,
    ) async {
      await tester.pumpWidget(
        FluentApp(
          theme: AppStyles.darkTheme,
          home: ScaffoldPage(
            content: SingleChildScrollView(
              child: Center(
                child: CelestialShareCard(
                  data: sampleChartData,
                  cardKey: GlobalKey(),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.text('ASTRONAKSH • CELESTIAL IDENTITY'), findsOneWidget);
      expect(find.text('LAGNA (ASCENDANT)'), findsOneWidget);
      expect(find.text('MOON RASHI'), findsOneWidget);
      expect(find.text('JANMA NAKSHATRA'), findsOneWidget);
      expect(find.text('Leo'), findsOneWidget);
      expect(find.text('Taurus'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
      'InputScreen renders 3-step progress and cards cleanly on desktop & mobile',
      (tester) async {
        final mockDb = AppDatabase.connect(NativeDatabase.memory());
        addTearDown(() async => mockDb.close());

        for (final size in [const Size(1280, 800), const Size(390, 844)]) {
          tester.view.physicalSize = size;
          tester.view.devicePixelRatio = 1.0;
          addTearDown(() {
            tester.view.resetPhysicalSize();
            tester.view.resetDevicePixelRatio();
          });

          await tester.pumpWidget(
            ProviderScope(
              overrides: [databaseProvider.overrideWithValue(mockDb)],
              child: FluentApp(
                theme: AppStyles.darkTheme,
                home: const InputScreen(onSelectionMode: true),
              ),
            ),
          );
          await tester.pump();

          expect(find.text('1. Identity'), findsOneWidget);
          expect(find.text('2. Birth Moment'), findsOneWidget);
          expect(find.text('3. Birth Place'), findsOneWidget);
          expect(find.text('Personal Details'), findsOneWidget);
          expect(tester.takeException(), isNull);
        }
      },
    );
  });
}
