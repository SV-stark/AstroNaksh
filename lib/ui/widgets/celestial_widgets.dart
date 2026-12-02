import 'package:fluent_ui/fluent_ui.dart';

import '../styles.dart';

/// Framed Celestial Manuscript card with optional hover interaction, gradient,
/// and subtle gold/bronze hairline accent border.
class CelestialCard extends StatelessWidget {
  const CelestialCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.borderRadius = 12,
    this.elevated = false,
    this.accentBorder = false,
    this.gradient,
    this.onPressed,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double borderRadius;
  final bool elevated;
  final bool accentBorder;
  final Gradient? gradient;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    Widget buildContainer({bool hovered = false}) {
      final baseBorder = accentBorder
          ? AppStyles.accentOf(context).withValues(alpha: hovered ? 0.75 : 0.45)
          : hovered
          ? AppStyles.accentOf(context).withValues(alpha: 0.45)
          : AppStyles.borderOf(context);

      final baseColor = elevated || hovered
          ? AppStyles.elevatedSurfaceOf(context)
          : AppStyles.surfaceOf(context);

      return AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        curve: Curves.easeOut,
        padding: padding,
        decoration: BoxDecoration(
          color: gradient == null ? baseColor : null,
          gradient: gradient,
          borderRadius: BorderRadius.circular(borderRadius),
          border: Border.all(color: baseBorder, width: 1),
        ),
        child: child,
      );
    }

    if (onPressed == null) {
      return buildContainer();
    }

    return HoverButton(
      onPressed: onPressed,
      builder: (context, states) {
        return buildContainer(hovered: states.isHovered);
      },
    );
  }
}

/// Compact tonal pill badge for astrological tags, status, and indicators.
class CelestialBadge extends StatelessWidget {
  const CelestialBadge({
    super.key,
    required this.label,
    this.icon,
    this.color,
    this.padding = const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
  });

  final String label;
  final IconData? icon;
  final Color? color;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final tone = color ?? AppStyles.accentOf(context);
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: tone.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: tone.withValues(alpha: 0.38), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 12, color: tone),
            const SizedBox(width: 5),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: tone,
                letterSpacing: 0.2,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Editorial serif section header with optional subtitle and trailing action.
class CelestialSectionHeader extends StatelessWidget {
  const CelestialSectionHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.trailing,
  });

  final String title;
  final String? subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppStyles.displayStyle(
                  context,
                  fontSize: 23,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (subtitle != null) ...[
                const SizedBox(height: 2),
                Text(
                  subtitle!,
                  style: FluentTheme.of(context).typography.caption,
                ),
              ],
            ],
          ),
        ),
        ?trailing,
      ],
    );
  }
}

/// Lightweight shimmer skeleton bar for loading states.
class CelestialShimmer extends StatefulWidget {
  const CelestialShimmer({
    super.key,
    this.width = double.infinity,
    this.height = 18,
    this.borderRadius = 8,
  });

  final double width;
  final double height;
  final double borderRadius;

  @override
  State<CelestialShimmer> createState() => _CelestialShimmerState();
}

class _CelestialShimmerState extends State<CelestialShimmer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final base = AppStyles.surfaceOf(context);
    final highlight = AppStyles.elevatedSurfaceOf(context);

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final slide = _controller.value * 2 - 1;
        return Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(widget.borderRadius),
            border: Border.all(color: AppStyles.borderOf(context), width: 0.75),
            gradient: LinearGradient(
              begin: Alignment(slide - 1, -0.2),
              end: Alignment(slide + 1, 0.2),
              colors: [base, highlight, base],
            ),
          ),
        );
      },
    );
  }
}
