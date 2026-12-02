import 'package:fluent_ui/fluent_ui.dart';

import '../../styles.dart';
import '../../utils/responsive_helper.dart';
import '../../widgets/celestial_widgets.dart';

class ProLabDestinationItem {
  const ProLabDestinationItem({
    required this.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
  });

  final String key;
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
}

class ProLabCategoryGroup {
  const ProLabCategoryGroup({
    required this.title,
    required this.subtitle,
    required this.destinations,
  });

  final String title;
  final String subtitle;
  final List<ProLabDestinationItem> destinations;
}

/// Categorized hub surfacing all advanced Vedic analysis screens in one place.
class ProLabHubTab extends StatelessWidget {
  const ProLabHubTab({
    super.key,
    required this.groups,
    required this.onSelectDestination,
  });

  final List<ProLabCategoryGroup> groups;
  final ValueChanged<String> onSelectDestination;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: ResponsiveHelper.getResponsivePadding(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const CelestialSectionHeader(
            title: 'Pro Jyotish Lab',
            subtitle:
                'Classical strength tables, predictive chakras, and exportable reports',
          ),
          const SizedBox(height: 20),
          for (final group in groups) ...[
            Text(
              group.title,
              style: AppStyles.displayStyle(
                context,
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              group.subtitle,
              style: FluentTheme.of(context).typography.caption,
            ),
            const SizedBox(height: 12),
            LayoutBuilder(
              builder: (context, constraints) {
                final width = constraints.maxWidth;
                final columns = width >= 960
                    ? 3
                    : width >= 540
                    ? 2
                    : 1;
                const spacing = 12.0;
                final tileWidth = (width - spacing * (columns - 1)) / columns;

                return Wrap(
                  spacing: spacing,
                  runSpacing: spacing,
                  children: group.destinations.map((dest) {
                    return SizedBox(
                      width: tileWidth,
                      child: CelestialCard(
                        onPressed: () => onSelectDestination(dest.key),
                        padding: const EdgeInsets.all(14),
                        child: Row(
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: dest.color.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: dest.color.withValues(alpha: 0.3),
                                ),
                              ),
                              child: Icon(
                                dest.icon,
                                color: dest.color,
                                size: 19,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    dest.title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 14,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    dest.subtitle,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: AppStyles.mutedTextOf(context),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Icon(
                              FluentIcons.chevron_right,
                              size: 14,
                              color: AppStyles.mutedTextOf(context),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                );
              },
            ),
            const SizedBox(height: 24),
          ],
        ],
      ),
    );
  }
}
