import 'package:fluent_ui/fluent_ui.dart';
import 'package:jyotish/panchanga.dart';

import '../../core/utils/formatters.dart';

class PanchangVrathasTab extends StatelessWidget {
  const PanchangVrathasTab({
    super.key,
    required this.nextSankranti,
    required this.vrathas,
  });

  final SankrantiInfo? nextSankranti;
  final List<VrathaOccurrence> vrathas;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (nextSankranti != null)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14.0),
              child: Row(
                children: [
                  Icon(
                    FluentIcons.sunny,
                    size: 20,
                    color: FluentTheme.of(context).accentColor,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Next Solar Ingress: ${nextSankranti!.name}',
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${AppFormatters.formatDate(nextSankranti!.ingressTime)} at ${AppFormatters.formatTime(nextSankranti!.ingressTime)}',
                          style: FluentTheme.of(context).typography.caption,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Monthly Vrathas & Festivals',
                  style: FluentTheme.of(context).typography.subtitle,
                ),
                const SizedBox(height: 10),
                if (vrathas.isEmpty)
                  const Text('No Vratha occurrences found for this month.')
                else
                  for (final v in vrathas)
                    Container(
                      margin: const EdgeInsets.only(bottom: 6),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.grey.withAlpha(15),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 110,
                            child: Text(
                              AppFormatters.formatDate(v.date),
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          Expanded(
                            child: Text(
                              v.name,
                              style: const TextStyle(
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          if (v.exactTime != null)
                            Text(
                              AppFormatters.formatTime(v.exactTime!),
                              style: FluentTheme.of(context).typography.caption,
                            ),
                        ],
                      ),
                    ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
