import 'package:fluent_ui/fluent_ui.dart';
import 'package:jyotish/muhurta.dart';

import '../../core/utils/formatters.dart';

class PanchangPanchaPakshiTab extends StatelessWidget {
  const PanchangPanchaPakshiTab({
    super.key,
    required this.schedule,
    required this.selectedBird,
    required this.onBirdChanged,
  });

  final PanchaPakshiSchedule? schedule;
  final PakshiBird selectedBird;
  final ValueChanged<PakshiBird> onBirdChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14.0),
            child: Row(
              children: [
                const Text(
                  'Birth Bird:',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(width: 12),
                ComboBox<PakshiBird>(
                  value: selectedBird,
                  items: PakshiBird.values
                      .map(
                        (b) => ComboBoxItem<PakshiBird>(
                          value: b,
                          child: Text('${b.englishName} (${b.tamilName})'),
                        ),
                      )
                      .toList(),
                  onChanged: (b) {
                    if (b != null) onBirdChanged(b);
                  },
                ),
                const Spacer(),
                if (schedule?.currentYama != null)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: _activityColor(
                        schedule!.currentYama!.activity,
                      ).withAlpha(35),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      'Now: ${schedule!.currentYama!.activity.englishName}',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: _activityColor(schedule!.currentYama!.activity),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        if (schedule == null)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Text('Pancha Pakshi schedule unavailable for this date.'),
            ),
          )
        else ...[
          _buildYamaSection(
            context,
            'Day Yamas (Sunrise to Sunset)',
            schedule!.dayYamas,
            schedule!.currentYama,
          ),
          const SizedBox(height: 12),
          _buildYamaSection(
            context,
            'Night Yamas (Sunset to Next Sunrise)',
            schedule!.nightYamas,
            schedule!.currentYama,
          ),
        ],
      ],
    );
  }

  Widget _buildYamaSection(
    BuildContext context,
    String title,
    List<PakshiYama> yamas,
    PakshiYama? current,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: FluentTheme.of(context).typography.subtitle),
            const SizedBox(height: 10),
            for (final y in yamas)
              Container(
                margin: const EdgeInsets.only(bottom: 6),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color:
                      current != null &&
                          current.yamaNumber == y.yamaNumber &&
                          current.isDaytime == y.isDaytime
                      ? FluentTheme.of(context).accentColor.withAlpha(25)
                      : Colors.grey.withAlpha(15),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Row(
                  children: [
                    SizedBox(
                      width: 68,
                      child: Text(
                        'Yama ${y.yamaNumber}',
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        '${AppFormatters.formatTime(y.startTime)} – ${AppFormatters.formatTime(y.endTime)}',
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: _activityColor(y.activity).withAlpha(30),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        '${y.activity.englishName} (${y.activity.tamilName})',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                          color: _activityColor(y.activity),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Color _activityColor(PakshiActivity activity) => switch (activity) {
    PakshiActivity.ruling => Colors.green,
    PakshiActivity.eating => Colors.teal,
    PakshiActivity.walking => Colors.blue,
    PakshiActivity.sleeping => Colors.orange,
    PakshiActivity.dying => Colors.red,
  };
}
