import 'package:fluent_ui/fluent_ui.dart';
import 'package:jyotish/muhurta.dart';
import 'package:jyotish/panchanga.dart';

import '../../../core/utils/formatters.dart';
import '../../../logic/panchang_service.dart';
import '../../../ui/utils/responsive_helper.dart';
import 'panchang_helpers.dart';

/// Tab 0: Panchang Elements (Tithi, Nakshatra, Yoga, Karana, Vara)
class PanchangElementsTab extends StatelessWidget {
  const PanchangElementsTab({
    super.key,
    this.result,
    this.tithiJunction,
    this.extras,
    this.isLoading = false,
  });
  final PanchangResult? result;
  final DateTime? tithiJunction;
  final DrikPanchangExtras? extras;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    if (isLoading || result == null) {
      return const Center(child: ProgressRing());
    }

    final useMobile = ResponsiveHelper.useMobileLayout(context);
    final tithiEnd = tithiJunction != null
        ? AppFormatters.formatTime(tithiJunction!)
        : 'N/A';

    final nakEnd = extras?.nakshatraEnd != null
        ? 'Ends: ${AppFormatters.formatTime(extras!.nakshatraEnd!)}'
        : '';
    final yogaEnd = extras?.yogaEnd != null
        ? 'Ends: ${AppFormatters.formatTime(extras!.yogaEnd!)}'
        : '';
    final karanaEnd = extras?.karanaEnd != null
        ? 'Ends: ${AppFormatters.formatTime(extras!.karanaEnd!)}'
        : '';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GridView.count(
          crossAxisCount: useMobile ? 1 : 3,
          crossAxisSpacing: 8,
          mainAxisSpacing: 8,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          childAspectRatio: useMobile ? 2.5 : 1.5,
          children: [
            buildPanchangCard(
              title: 'Tithi',
              value: result!.tithi,
              subtitle: 'Ends: $tithiEnd',
              icon: FluentIcons.calendar_day,
              color: Colors.blue,
              description: 'Lunar day in the Hindu calendar',
            ),
            buildPanchangCard(
              title: 'Nakshatra',
              value: result!.nakshatra,
              subtitle: nakEnd,
              icon: FluentIcons.starburst,
              color: Colors.purple,
              description: 'Lunar mansion governing the day',
            ),
            buildPanchangCard(
              title: 'Yoga',
              value: result!.yoga,
              subtitle: yogaEnd,
              icon: FluentIcons.sync,
              color: Colors.green,
              description: 'Auspicious combination of Sun and Moon',
            ),
            buildPanchangCard(
              title: 'Karana',
              value: result!.karana,
              subtitle: karanaEnd,
              icon: FluentIcons.half_alpha,
              color: Colors.orange,
              description: 'Half of a Tithi, used for Muhurta',
            ),
            buildPanchangCard(
              title: 'Vara',
              value: result!.vara,
              subtitle: '',
              icon: FluentIcons.calendar,
              color: Colors.red,
              description: 'Day of the week ruled by a planet',
            ),
            if (result!.lunarMonth != null)
              buildPanchangCard(
                title: 'Lunar Month',
                value: result!.lunarMonth!,
                subtitle: 'Samvatsara: ${result!.samvatsara ?? 'N/A'}',
                icon: FluentIcons.calendar_day,
                color: Colors.purple,
                description: 'Hindu lunar month name',
              ),
            if (result!.ritu != null)
              buildPanchangCard(
                title: 'Ritu (Season)',
                value: result!.ritu!,
                subtitle: 'Ayana: ${result!.ayana ?? 'N/A'}',
                icon: FluentIcons.calendar_day,
                color: Colors.teal,
                description: 'Hindu season and solar half-year',
              ),
            if (result!.chandrabalam != null)
              buildPanchangCard(
                title: 'Chandrabalam',
                value: _getChandrabalamOverall(result!.chandrabalam!),
                subtitle:
                    'Moon Rashi index: ${result!.chandrabalam!.moonRashiIndex}',
                icon: FluentIcons.brightness,
                color: Colors.orange,
                description: 'Moon strength across all 12 rashis',
              ),
            if (result!.tarabalam != null)
              buildPanchangCard(
                title: 'Tarabalam',
                value: result!.tarabalam!.taraType.name,
                subtitle: result!.tarabalam!.isAuspicious
                    ? 'Auspicious - ${result!.tarabalam!.taraType.meaning}'
                    : 'Inauspicious - ${result!.tarabalam!.taraType.meaning}',
                icon: FluentIcons.starburst,
                color: Colors.blue,
                description: 'Star strength relative to birth nakshatra',
              ),
            if (result!.rituals != null)
              buildPanchangCard(
                title: 'Ritual Readiness',
                value: 'Homa: ${result!.rituals!.homahuti.description}',
                subtitle:
                    'Agni: ${result!.rituals!.agnivasa} • Shiva: ${result!.rituals!.shivavasa}',
                icon: FluentIcons.brightness,
                color: Colors.magenta,
                description:
                    'Kumbha Chakra: ${result!.rituals!.kumbhaChakra.description}',
              ),
          ],
        ),
        if (extras != null) ...[
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Epochs, Day Metrics & Nivas / Shool',
                    style: FluentTheme.of(context).typography.subtitle,
                  ),
                  const SizedBox(height: 10),
                  if (extras!.epochs != null)
                    _infoRow(
                      'Kaliyuga / Ahargana',
                      'Year ${extras!.epochs!.kaliyugaYear} • Ahargana ${extras!.epochs!.kaliAhargana} • JD ${extras!.epochs!.julianDay.toStringAsFixed(2)}',
                    ),
                  if (extras!.dayNightMetrics != null)
                    _infoRow(
                      'Dinamana / Ratrimana',
                      '${_fmtDur(extras!.dayNightMetrics!.dinamana)} / ${_fmtDur(extras!.dayNightMetrics!.ratrimana)} • Madhyahna ${AppFormatters.formatTime(extras!.dayNightMetrics!.madhyahna)}',
                    ),
                  if (extras!.anandadiYoga != null && extras!.tamilYoga != null)
                    _infoRow(
                      'Anandadi & Tamil Yoga',
                      '${extras!.anandadiYoga!.name} • Tamil: ${extras!.tamilYoga!.name}',
                    ),
                  if (extras!.jeevanama != null && extras!.netrama != null)
                    _infoRow(
                      'Jeevanama & Netrama',
                      '${extras!.jeevanama!.name} • ${extras!.netrama!.name}',
                    ),
                  if (extras!.dishashool != null)
                    _infoRow(
                      'Dishashool / Nakshatra Shool',
                      'Disha: ${extras!.dishashool!.direction} • Nakshatra: ${extras!.nakshatraShool?.direction ?? 'None'}',
                    ),
                  if (extras!.rahuVasa != null && extras!.chandraVasa != null)
                    _infoRow(
                      'Rahu & Chandra Vasa',
                      'Rahu: ${extras!.rahuVasa!.location} • Chandra: ${extras!.chandraVasa!.location} • Bhadra: ${extras!.bhadravasa?.name ?? 'none'}',
                    ),
                  if (extras!.baana != null)
                    _infoRow(
                      'Baana & Flags',
                      '${extras!.baana!.type.name}${extras!.suryaBaana != null ? ' • Surya Baana: ${extras!.suryaBaana!.type.name}' : ''} • Panchaka: ${extras!.monthlyPanchaka?.isActive == true ? (extras!.monthlyPanchaka!.type?.name ?? 'Active') : 'None'} • Vinchhudo: ${extras!.isVinchhudo ? 'Yes' : 'No'} • Ganda Moola: ${extras!.isGandaMoola ? 'Yes' : 'No'}',
                    ),
                  if (extras!.samvatsaraTransition != null)
                    _infoRow(
                      'Barhaspatya Samvatsara',
                      '${extras!.samvatsaraTransition!.currentSamvatsara} → ${extras!.samvatsaraTransition!.nextSamvatsara} (${AppFormatters.formatDateTime(extras!.samvatsaraTransition!.transitionTime.toLocal())})',
                    ),
                  if (extras!.homahutiDeity != null)
                    _infoRow(
                      'Homahuti Deity',
                      '${extras!.homahutiDeity!.displayName} (${extras!.homahutiDeity!.sanskritName})',
                    ),
                  if (extras!.suryaPadaTransitions.isNotEmpty)
                    _infoRow(
                      'Surya Nakshatra Pada',
                      extras!.suryaPadaTransitions
                          .map(
                            (t) =>
                                '${t.value.name} Pada ${t.value.pada} (${AppFormatters.formatTime(t.start)} - ${AppFormatters.formatTime(t.end)})',
                          )
                          .join(', '),
                    ),
                  if (extras!.goodTarabalamNakshatras.isNotEmpty)
                    _infoRow(
                      'Good Tarabalam Stars',
                      extras!.goodTarabalamNakshatras
                          .map((n) => NakshatraInfo.nakshatraNames[n - 1])
                          .join(', '),
                    ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }

  String _fmtDur(Duration d) {
    final h = d.inHours;
    final m = d.inMinutes.remainder(60);
    return '${h}h ${m.toString().padLeft(2, '0')}m';
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 190,
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12),
            ),
          ),
          Expanded(child: Text(value, style: const TextStyle(fontSize: 12))),
        ],
      ),
    );
  }

  String _getChandrabalamOverall(ChandrabalamInfo info) {
    final strong = info.entries.where((e) => e.level.name == 'strong').length;
    final moderate = info.entries
        .where((e) => e.level.name == 'moderate')
        .length;
    return '$strong Strong / $moderate Moderate / ${12 - strong - moderate} Weak';
  }
}
