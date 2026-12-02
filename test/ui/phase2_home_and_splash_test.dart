import 'package:astronaksh/ui/home_screen.dart';
import 'package:astronaksh/ui/loading_screen.dart';
import 'package:astronaksh/ui/styles.dart';
import 'package:astronaksh/ui/widgets/celestial_widgets.dart';
import 'package:astronaksh/ui/widgets/panchang_daily_widget.dart';
import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUpAll(() {
    SharedPreferences.setMockInitialValues({});
    const channel = MethodChannel('plugins.flutter.io/path_provider');
    TestWidgetsFlutterBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (MethodCall methodCall) async {
          return '.';
        });
  });

  group('Phase 2 Splash & Hero Widgets', () {
    testWidgets('LoadingScreen renders Celestial splash branding', (
      tester,
    ) async {
      await tester.pumpWidget(
        FluentApp(
          theme: AppStyles.darkTheme,
          home: const LoadingScreen(),
        ),
      );
      await tester.pump();

      expect(find.text('AstroNaksh'), findsOneWidget);
      expect(
        find.text('VEDIC ASTROLOGY • JYOTISH PRECISION'),
        findsOneWidget,
      );
      expect(find.byType(ProgressBar), findsOneWidget);
    });

    testWidgets('PanchangDailyWidget renders cleanly in light & dark themes', (
      tester,
    ) async {
      for (final theme in [AppStyles.darkTheme, AppStyles.lightTheme]) {
        await tester.pumpWidget(
          FluentApp(
            theme: theme,
            home: const ScaffoldPage(
              content: Padding(
                padding: EdgeInsets.all(16),
                child: PanchangDailyWidget(),
              ),
            ),
          ),
        );
        await tester.pump();

        expect(find.byType(PanchangDailyWidget), findsOneWidget);
        expect(
          find.byType(CelestialShimmer).evaluate().isNotEmpty ||
              find.text("Today's Sky").evaluate().isNotEmpty,
          isTrue,
        );
        expect(tester.takeException(), isNull);
      }
    });

    testWidgets('HomeScreen renders without overflow on desktop and mobile', (
      tester,
    ) async {
      for (final size in [const Size(1280, 800), const Size(390, 844)]) {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await tester.pumpWidget(
          ProviderScope(
            child: FluentApp(
              theme: AppStyles.darkTheme,
              home: const HomeScreen(),
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 50));

        expect(find.text('AstroNaksh'), findsOneWidget);
        await tester.scrollUntilVisible(
          find.text('Daily Essentials'),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        expect(find.text('Daily Essentials'), findsOneWidget);
        await tester.scrollUntilVisible(
          find.text('Pro Jyotish Lab'),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        expect(find.text('Pro Jyotish Lab'), findsOneWidget);
        await tester.scrollUntilVisible(
          find.text('Saved Charts'),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        expect(find.text('Saved Charts'), findsOneWidget);
        expect(tester.takeException(), isNull);
      }
    });
  });
}
