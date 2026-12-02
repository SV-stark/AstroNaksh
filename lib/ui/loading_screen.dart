// ignore_for_file: avoid_slow_async_io, unawaited_futures, deprecated_member_use, sort_constructors_first, implementation_imports
import 'dart:io';
import 'dart:math' as math;

import 'package:fluent_ui/fluent_ui.dart';
import 'package:go_router/go_router.dart';

import '../core/ephemeris_manager.dart';
import '../data/city_database.dart';
import 'styles.dart';

class LoadingScreen extends StatefulWidget {
  const LoadingScreen({super.key});

  @override
  State<LoadingScreen> createState() => _LoadingScreenState();
}

class _LoadingScreenState extends State<LoadingScreen>
    with SingleTickerProviderStateMixin {
  String _status = 'Initializing...';
  late final AnimationController _mandalaController;

  @override
  void initState() {
    super.initState();
    _mandalaController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 28),
    )..repeat();
    _initApp();
  }

  @override
  void dispose() {
    _mandalaController.dispose();
    super.dispose();
  }

  Future<void> _initApp() async {
    try {
      setState(() => _status = 'Loading City Database...');
      await CityDatabase.initialize();

      setState(() => _status = 'Loading Ephemeris Data...');
      await EphemerisManager.ensureEphemerisData();

      if (mounted) {
        context.go('/');
      }
    } catch (e) {
      if (mounted) {
        setState(() => _status = 'Error: $e');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isError = _status.startsWith('Error:');
    final accent = AppStyles.accentOf(context);
    final isDark = AppStyles.isDark(context);

    return ScaffoldPage(
      content: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: const Alignment(0, -0.18),
            radius: 0.95,
            colors: isDark
                ? [
                    AppStyles.accentColor.withValues(alpha: 0.42),
                    FluentTheme.of(context).scaffoldBackgroundColor,
                  ]
                : [
                    AppStyles.lightPrimaryColor.withValues(alpha: 0.12),
                    FluentTheme.of(context).scaffoldBackgroundColor,
                  ],
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(
                  width: 148,
                  height: 148,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      AnimatedBuilder(
                        animation: _mandalaController,
                        builder: (context, _) {
                          return Transform.rotate(
                            angle: _mandalaController.value * 2 * math.pi,
                            child: CustomPaint(
                              size: const Size(148, 148),
                              painter: _MandalaRingPainter(color: accent),
                            ),
                          );
                        },
                      ),
                      Container(
                        width: 96,
                        height: 96,
                        padding: const EdgeInsets.all(3),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: accent.withValues(alpha: 0.75),
                            width: 1.5,
                          ),
                          color: AppStyles.surfaceOf(context),
                        ),
                        child: ClipOval(
                          child: Image.asset(
                            'Astronaksh.png',
                            width: 88,
                            height: 88,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return Icon(
                                FluentIcons.favorite_star,
                                size: 40,
                                color: accent,
                              );
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  'AstroNaksh',
                  style: AppStyles.displayStyle(
                    context,
                    fontSize: 38,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'VEDIC ASTROLOGY • JYOTISH PRECISION',
                  style: TextStyle(
                    fontSize: 11,
                    letterSpacing: 2.2,
                    fontWeight: FontWeight.w600,
                    color: AppStyles.mutedTextOf(context),
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 32),
                if (!isError) ...[
                  const SizedBox(width: 220, child: ProgressBar()),
                  const SizedBox(height: 14),
                ] else ...[
                  const Icon(
                    FluentIcons.error,
                    color: AppStyles.maleficColor,
                    size: 44,
                  ),
                  const SizedBox(height: 14),
                ],
                Text(
                  _status,
                  style: TextStyle(
                    fontSize: 13,
                    color: isError
                        ? AppStyles.maleficColor
                        : AppStyles.mutedTextOf(context),
                  ),
                  textAlign: TextAlign.center,
                ),
                if (isError) ...[
                  const SizedBox(height: 28),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Button(
                        onPressed: _initApp,
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(FluentIcons.refresh),
                            SizedBox(width: 8),
                            Text('Retry'),
                          ],
                        ),
                      ),
                      const SizedBox(width: 16),
                      Button(
                        onPressed: () => exit(1),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(FluentIcons.cancel),
                            SizedBox(width: 8),
                            Text('Exit'),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Delicate rotating celestial compass ring for the splash crest.
class _MandalaRingPainter extends CustomPainter {
  const _MandalaRingPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final outerRadius = size.width / 2 - 4;
    final innerRadius = outerRadius - 10;

    final ringPaint = Paint()
      ..color = color.withValues(alpha: 0.35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    canvas.drawCircle(center, outerRadius, ringPaint);
    canvas.drawCircle(
      center,
      innerRadius,
      ringPaint..color = color.withValues(alpha: 0.18),
    );

    final tickPaint = Paint()
      ..color = color.withValues(alpha: 0.55)
      ..strokeWidth = 1.2
      ..strokeCap = StrokeCap.round;

    // 12 zodiacal division ticks
    for (var i = 0; i < 12; i++) {
      final angle = (i * 30) * math.pi / 180;
      final p1 = Offset(
        center.dx + (innerRadius + 2) * math.cos(angle),
        center.dy + (innerRadius + 2) * math.sin(angle),
      );
      final p2 = Offset(
        center.dx + outerRadius * math.cos(angle),
        center.dy + outerRadius * math.sin(angle),
      );
      canvas.drawLine(p1, p2, tickPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _MandalaRingPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}
