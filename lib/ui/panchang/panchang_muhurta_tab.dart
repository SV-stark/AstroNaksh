import 'package:fluent_ui/fluent_ui.dart';
import 'package:jyotish/panchanga.dart';

import '../../../core/utils/formatters.dart';
import '../../../logic/panchang_service.dart';
import 'panchang_helpers.dart';

/// Tab 3: Muhurta
///
/// Surfaces the day's named muhurtas plus a consolidated list of the auspicious
/// windows already computed by the panchang (Shubha Choghadiya, Abhijit and
/// Brahma). This replaces a "coming soon" placeholder with data the surrounding
/// screens had already loaded.
class PanchangMuhurtaTab extends StatelessWidget {
  const PanchangMuhurtaTab({
    super.key,
    this.abhijit,
    this.brahma,
    this.extras,
    this.choghadiya = const [],
  });

  final AbhijitMuhurta? abhijit;
  final BrahmaMuhurta? brahma;
  final DrikPanchangExtras? extras;
  final List<PanchangChoghadiya> choghadiya;

  /// Choghadiya periods the tradition treats as universally auspicious.
  static const _shubhaChoghadiya = {
    'Amrit',
    'Shubh',
    'Chakshush',
    'Labh',
    'Chamath',
  };

  @override
  Widget build(BuildContext context) {
    final auspicious =
        choghadiya
            .where((c) => _shubhaChoghadiya.contains(c.name.trim()))
            .toList()
          ..sort((a, b) => a.startTime.compareTo(b.startTime));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        buildSectionHeading('Auspicious Windows Today'),
        if (abhijit != null)
          buildMuhurtaCard(
            'Abhijit Muhurta',
            abhijit!.startTime,
            abhijit!.endTime,
            FluentIcons.starburst,
            Colors.orange,
            abhijit!.description,
          ),
        if (brahma != null) ...[
          const SizedBox(height: 8),
          buildMuhurtaCard(
            'Brahma Muhurta',
            brahma!.startTime,
            brahma!.endTime,
            FluentIcons.clear_night,
            Colors.purple,
            brahma!.description,
          ),
        ],
        if (extras?.vijayaMuhurta != null) ...[
          const SizedBox(height: 8),
          buildTimeCard(
            title: 'Vijaya Muhurta',
            time:
                '${AppFormatters.formatTime(extras!.vijayaMuhurta!.start)} - ${AppFormatters.formatTime(extras!.vijayaMuhurta!.end)}',
            icon: FluentIcons.trophy,
            color: Colors.teal,
            description: 'Auspicious daytime window for victory and ventures.',
          ),
        ],
        if (extras?.godhuliMuhurta != null) ...[
          const SizedBox(height: 8),
          buildTimeCard(
            title: 'Godhuli Muhurta',
            time:
                '${AppFormatters.formatTime(extras!.godhuliMuhurta!.start)} - ${AppFormatters.formatTime(extras!.godhuliMuhurta!.end)}',
            icon: FluentIcons.sunny,
            color: Colors.orange,
            description: 'Evening twilight auspicious window around sunset.',
          ),
        ],
        if (extras?.pratahSandhya != null) ...[
          const SizedBox(height: 8),
          buildTimeCard(
            title: 'Pratah Sandhya',
            time:
                '${AppFormatters.formatTime(extras!.pratahSandhya!.start)} - ${AppFormatters.formatTime(extras!.pratahSandhya!.end)}',
            icon: FluentIcons.sunny,
            color: Colors.blue,
            description: 'Morning Sandhya twilight window before sunrise.',
          ),
        ],
        if (extras?.sayahnaSandhya != null) ...[
          const SizedBox(height: 8),
          buildTimeCard(
            title: 'Sayahna Sandhya',
            time:
                '${AppFormatters.formatTime(extras!.sayahnaSandhya!.start)} - ${AppFormatters.formatTime(extras!.sayahnaSandhya!.end)}',
            icon: FluentIcons.partly_cloudy_day,
            color: Colors.blue,
            description: 'Evening Sandhya twilight window after sunset.',
          ),
        ],
        if (extras?.nishitaMuhurta != null) ...[
          const SizedBox(height: 8),
          buildTimeCard(
            title: 'Nishita Muhurta',
            time:
                '${AppFormatters.formatTime(extras!.nishitaMuhurta!.start)} - ${AppFormatters.formatTime(extras!.nishitaMuhurta!.end)}',
            icon: FluentIcons.clear_night,
            color: Colors.purple,
            description: 'Midnight spiritual Muhurta window.',
          ),
        ],
        if (auspicious.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Text(
              'No Shubha Choghadiya windows for this date.',
              style: TextStyle(
                color: FluentTheme.of(context).brightness == Brightness.dark
                    ? const Color(0xFFB3B3B3)
                    : const Color(0xFF5A5A5A),
              ),
            ),
          )
        else
          ...auspicious.map(
            (c) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: buildTimeCard(
                title: '${c.name} (${c.isDay ? 'Day' : 'Night'})',
                time: '${c.startTime} - ${c.endTime}',
                icon: FluentIcons.accept,
                color: const Color(0xFF2E7D32),
                description:
                    'Shubha Choghadiya - favourable for auspicious '
                    'undertakings.',
              ),
            ),
          ),
        if (extras != null && extras!.panchakaRahitaSchedule.isNotEmpty) ...[
          const SizedBox(height: 16),
          buildSectionHeading('Panchaka Rahita Muhurta Schedule'),
          ...extras!.panchakaRahitaSchedule.map(
            (p) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: buildTimeCard(
                title: p.type.displayName,
                time:
                    '${AppFormatters.formatTime(p.startTime)} - ${AppFormatters.formatTime(p.endTime)}',
                icon: p.isAuspicious ? FluentIcons.accept : FluentIcons.warning,
                color: p.isAuspicious ? const Color(0xFF2E7D32) : Colors.orange,
                description:
                    '${p.isAuspicious ? 'Auspicious' : 'Avoid major auspicious works'} • Tithi ${p.tithiNumber}, Nakshatra ${p.nakshatraNumber}',
              ),
            ),
          ),
        ],
      ],
    );
  }
}
